+++
title = "Go: net/http y chi"
summary = "Servidores web con la biblioteca estándar de Go: handlers, el enrutador con métodos y comodines, middleware, JSON, apagado ordenado y el enrutador chi."
branch = "Frameworks de Go"
order = 1
level = "Intermedio"
tags = ["Go", "net/http", "chi", "API REST", "middleware"]
+++

## La biblioteca estándar alcanza

A diferencia de otros lenguajes, en Go el servidor HTTP de producción viene incluido: el paquete `net/http` trae servidor, cliente, enrutador, TLS y HTTP/2. Muchos servicios reales no usan ningún *framework*.

Todo gira en torno a una interfaz de un solo método:

```go
type Handler interface {
    ServeHTTP(w http.ResponseWriter, r *http.Request)
}
```

`http.HandlerFunc` convierte una función común con esa firma en un `Handler`.

## Un servidor mínimo

```go
package main

import (
    "encoding/json"
    "log"
    "net/http"
)

type Tarea struct {
    ID     int    `json:"id"`
    Titulo string `json:"titulo"`
}

func main() {
    mux := http.NewServeMux()

    mux.HandleFunc("GET /tareas/{id}", func(w http.ResponseWriter, r *http.Request) {
        id := r.PathValue("id")
        w.Header().Set("Content-Type", "application/json")
        json.NewEncoder(w).Encode(map[string]string{"id": id})
    })

    mux.HandleFunc("POST /tareas", func(w http.ResponseWriter, r *http.Request) {
        var t Tarea
        if err := json.NewDecoder(r.Body).Decode(&t); err != nil {
            http.Error(w, "JSON inválido", http.StatusBadRequest)
            return
        }
        w.WriteHeader(http.StatusCreated)
        json.NewEncoder(w).Encode(t)
    })

    log.Fatal(http.ListenAndServe(":8080", mux))
}
```

Desde Go 1.22 el `ServeMux` estándar entiende **métodos** y **comodines** en el patrón:

| Patrón | Coincide con |
|---|---|
| `GET /tareas` | solo GET a esa ruta exacta |
| `/tareas/{id}` | un segmento; se lee con `r.PathValue("id")` |
| `/archivos/{ruta...}` | el resto de la ruta |
| `/static/` | todo lo que empiece con ese prefijo |
| `GET ejemplo.com/` | además filtra por *host* |

Cada pedido se atiende en su **propia goroutine**: el código del *handler* es secuencial y simple, pero cualquier estado compartido debe protegerse.

## Pedido y respuesta

| Necesidad | Cómo |
|---|---|
| Parámetro de ruta | `r.PathValue("id")` |
| Parámetro de consulta | `r.URL.Query().Get("pagina")` |
| Cabecera | `r.Header.Get("Authorization")` |
| Cuerpo JSON | `json.NewDecoder(r.Body).Decode(&v)` |
| Formulario | `r.FormValue("email")` |
| Contexto del pedido | `r.Context()` (se cancela si el cliente se desconecta) |
| Código de estado | `w.WriteHeader(http.StatusNotFound)` |
| Limitar el cuerpo | `r.Body = http.MaxBytesReader(w, r.Body, 1<<20)` |

> [!WARNING]
> El orden importa: primero las cabeceras, después `WriteHeader`, después el cuerpo. Una vez escrito el cuerpo, el estado ya salió como 200 y no se puede cambiar.

## Middleware

Un **middleware** es una función que recibe un `Handler` y devuelve otro que lo envuelve. No hace falta ninguna biblioteca.

```go
func registro(siguiente http.Handler) http.Handler {
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
        inicio := time.Now()
        siguiente.ServeHTTP(w, r)
        slog.Info("pedido", "metodo", r.Method, "ruta", r.URL.Path, "duracion", time.Since(inicio))
    })
}

func autenticar(siguiente http.Handler) http.Handler {
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
        usuario, err := validarToken(r.Header.Get("Authorization"))
        if err != nil {
            http.Error(w, "no autorizado", http.StatusUnauthorized)
            return                      // corta la cadena
        }
        ctx := context.WithValue(r.Context(), claveUsuario, usuario)
        siguiente.ServeHTTP(w, r.WithContext(ctx))
    })
}

servidor := registro(autenticar(mux))
```

## Un servidor de producción

`http.ListenAndServe` no tiene tiempos límite. En producción se configura un `http.Server` y se apaga con orden.

```go
srv := &http.Server{
    Addr:              ":8080",
    Handler:           servidor,
    ReadHeaderTimeout: 5 * time.Second,
    ReadTimeout:       10 * time.Second,
    WriteTimeout:      30 * time.Second,
    IdleTimeout:       120 * time.Second,
}

go func() {
    if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
        log.Fatal(err)
    }
}()

ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
defer stop()
<-ctx.Done()                                  // espera Ctrl+C o SIGTERM

apagado, cancel := context.WithTimeout(context.Background(), 15*time.Second)
defer cancel()
srv.Shutdown(apagado)                         // deja terminar los pedidos en curso
```

## El cliente HTTP

```go
cliente := &http.Client{Timeout: 10 * time.Second}

resp, err := cliente.Get("https://api.ejemplo.com/datos")
if err != nil {
    return err
}
defer resp.Body.Close()

if resp.StatusCode != http.StatusOK {
    return fmt.Errorf("estado inesperado: %s", resp.Status)
}
```

> [!WARNING]
> `http.DefaultClient` **no tiene tiempo límite**: un servidor que no responde deja la goroutine colgada para siempre. Siempre hay que crear un cliente con `Timeout` y cerrar `resp.Body`.

## chi

**chi** es un enrutador liviano, 100 % compatible con `net/http`: sus *handlers* y *middlewares* son los estándar. Agrega lo que al `ServeMux` le falta: grupos de rutas, subenrutadores y una colección de *middlewares* listos.

```go
r := chi.NewRouter()
r.Use(middleware.RequestID)
r.Use(middleware.Logger)
r.Use(middleware.Recoverer)
r.Use(middleware.Timeout(30 * time.Second))

r.Get("/salud", func(w http.ResponseWriter, r *http.Request) {
    w.Write([]byte("ok"))
})

r.Route("/tareas", func(r chi.Router) {
    r.Get("/", listarTareas)
    r.Post("/", crearTarea)

    r.Route("/{id}", func(r chi.Router) {
        r.Use(cargarTarea)              // middleware solo para este grupo
        r.Get("/", verTarea)
        r.Put("/", actualizarTarea)
        r.Delete("/", borrarTarea)
    })
})

r.Group(func(r chi.Router) {
    r.Use(autenticar)
    r.Mount("/admin", rutasAdmin())     // monta otro enrutador
})

http.ListenAndServe(":8080", r)
```

El parámetro se lee con `chi.URLParam(r, "id")`.

## Estructura recomendada

Un patrón extendido es que cada *handler* sea un método de un struct que contiene sus dependencias, en lugar de usar variables globales:

```go
type Servidor struct {
    tareas RepositorioTareas     // una interfaz
    log    *slog.Logger
}

func (s *Servidor) Rutas() http.Handler {
    mux := http.NewServeMux()
    mux.HandleFunc("GET /tareas", s.listar)
    return mux
}
```

Así las pruebas arman un `Servidor` con un repositorio en memoria y usan `httptest`:

```go
req := httptest.NewRequest(http.MethodGet, "/tareas", nil)
rec := httptest.NewRecorder()
srv.Rutas().ServeHTTP(rec, req)

if rec.Code != http.StatusOK { t.Fatalf("estado %d", rec.Code) }
```

## Qué elegir

| Opción | Cuándo |
|---|---|
| `net/http` solo | API chica o mediana; cero dependencias |
| chi | muchas rutas agrupadas y *middlewares* por grupo, sin salir del estándar |
| Gin, Echo, Fiber | se quiere validación, *binding* y utilidades integradas (ver el tema siguiente) |

> [!TIP]
> Cualquier biblioteca que acepte un `http.Handler` funciona con `net/http` y con chi. Mantenerse en esa interfaz es lo que evita quedar atado a un *framework*.
