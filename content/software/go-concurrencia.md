+++
title = "Go: concurrencia"
summary = "Goroutines, canales, select, el paquete sync, context para cancelación y los patrones concurrentes más usados, con sus errores típicos."
branch = "Go"
order = 3
level = "Avanzado"
tags = ["Go", "concurrencia", "goroutines", "canales", "context"]
+++

## Goroutines

Una **goroutine** es una función que se ejecuta de forma concurrente, administrada por el *runtime* de Go y no por el sistema operativo. Se lanza con la palabra `go`.

```go
go procesar(pedido)

go func() {
    fmt.Println("en segundo plano")
}()
```

| | Hilo del sistema | Goroutine |
|---|---|---|
| Pila inicial | del orden de 1 a 8 MB | unos pocos kB, crece sola |
| Quién la planifica | el sistema operativo | el *runtime* de Go |
| Cantidad razonable | miles | cientos de miles |

El planificador reparte muchas goroutines (G) sobre pocos hilos (M) usando procesadores lógicos (P): es el modelo **G-M-P**. `GOMAXPROCS` fija cuántos P hay, por defecto uno por núcleo disponible.

> [!IMPORTANT]
> **Concurrencia** es estructurar un programa como tareas independientes; **paralelismo** es ejecutarlas a la vez en varios núcleos. Las goroutines dan lo primero; lo segundo depende del hardware.

Cuando `main` retorna, el programa termina **sin esperar** a las demás goroutines. Hay que sincronizar.

## Canales

Un **canal** es un conducto tipado para pasar valores entre goroutines. Lema de Go: *no comuniques compartiendo memoria; compartí memoria comunicando*.

```go
ch := make(chan int)        // sin búfer: emisor y receptor se encuentran
go func() { ch <- 42 }()    // enviar
v := <-ch                   // recibir

buf := make(chan string, 3) // con búfer de 3: enviar no bloquea hasta llenarlo
close(buf)                  // no se envía más
v2, ok := <-buf             // ok es false si está cerrado y vacío

for x := range ch { }       // recibe hasta que se cierre
```

| Operación | Canal nil | Canal cerrado | Canal abierto |
|---|---|---|---|
| Enviar | bloquea para siempre | *panic* | bloquea hasta que haya lugar o receptor |
| Recibir | bloquea para siempre | valor cero, `ok = false` | bloquea hasta que haya un valor |
| Cerrar | *panic* | *panic* | cierra |

Regla práctica: **cierra quien envía**, nunca quien recibe.

Los canales pueden restringirse a un sentido en la firma: `chan<- int` solo para enviar, `<-chan int` solo para recibir.

## select

`select` espera sobre varias operaciones de canal y ejecuta la primera que esté lista.

```go
select {
case msg := <-entrada:
    fmt.Println("llegó", msg)
case salida <- dato:
    fmt.Println("enviado")
case <-time.After(2 * time.Second):
    fmt.Println("tiempo agotado")
case <-ctx.Done():
    return ctx.Err()
}
```

Con una rama `default`, el `select` no bloquea.

## El paquete sync

Cuando varias goroutines comparten un dato, hay que protegerlo.

```go
var wg sync.WaitGroup
for _, url := range urls {
    wg.Add(1)
    go func() {
        defer wg.Done()
        descargar(url)
    }()
}
wg.Wait()                    // espera a todas
```

```go
type Contador struct {
    mu sync.Mutex
    n  map[string]int
}

func (c *Contador) Sumar(clave string) {
    c.mu.Lock()
    defer c.mu.Unlock()
    c.n[clave]++
}
```

| Herramienta | Para qué |
|---|---|
| `sync.WaitGroup` | esperar a que termine un grupo de goroutines |
| `sync.Mutex` | exclusión mutua |
| `sync.RWMutex` | muchos lectores o un escritor |
| `sync.Once` | ejecutar algo una sola vez (inicialización perezosa) |
| `sync/atomic` | contadores y banderas sin candado |
| `errgroup.Group` (`golang.org/x/sync`) | grupo de goroutines que propaga el primer error y cancela el resto |

> [!WARNING]
> Una **carrera de datos** ocurre cuando dos goroutines acceden al mismo dato sin sincronización y al menos una escribe. El resultado es indefinido. Los mapas no son seguros para uso concurrente. El detector se activa con `go test -race` o `go run -race`.

## context

`context.Context` transporta **cancelación, plazos y valores** a lo largo de una cadena de llamadas. Por convención es el primer parámetro y se llama `ctx`.

```go
ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
defer cancel()                       // siempre liberar

req, _ := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
resp, err := http.DefaultClient.Do(req)
if errors.Is(err, context.DeadlineExceeded) {
    // se agotó el plazo
}
```

| Constructor | Efecto |
|---|---|
| `context.Background()` | raíz, nunca se cancela |
| `WithCancel(ctx)` | se cancela al llamar a `cancel()` |
| `WithTimeout(ctx, d)` | se cancela pasada la duración |
| `WithDeadline(ctx, t)` | se cancela en un instante dado |
| `WithValue(ctx, k, v)` | adjunta un valor (usar solo para datos del pedido, como un ID de traza) |

Una goroutine de larga duración debe escuchar `<-ctx.Done()` y terminar cuando se cierra.

## Patrones

### Grupo de trabajadores

Limita la concurrencia a `n` goroutines que consumen de un canal de tareas.

```go
func procesarTodo(tareas []Tarea, n int) []Resultado {
    entrada := make(chan Tarea)
    salida := make(chan Resultado)

    var wg sync.WaitGroup
    for range n {
        wg.Add(1)
        go func() {
            defer wg.Done()
            for t := range entrada {
                salida <- t.Ejecutar()
            }
        }()
    }

    go func() {
        for _, t := range tareas {
            entrada <- t
        }
        close(entrada)
    }()

    go func() {
        wg.Wait()
        close(salida)
    }()

    var resultados []Resultado
    for r := range salida {
        resultados = append(resultados, r)
    }
    return resultados
}
```

### Otros patrones

| Patrón | Idea |
|---|---|
| *Pipeline* | etapas conectadas por canales; cada una transforma y reenvía |
| *Fan-out / fan-in* | repartir el trabajo entre varias goroutines y juntar los resultados en un canal |
| Semáforo | un canal con búfer de tamaño `n` limita cuántas tareas corren a la vez |
| *Timeout* | `select` con `time.After` o un `context` con plazo |
| Generador | una función devuelve un canal del que se van leyendo valores |

## Errores típicos

| Error | Consecuencia | Solución |
|---|---|---|
| Goroutine que espera un canal que nadie atiende | **fuga**: nunca termina y retiene memoria | cancelación con `context`, cerrar canales |
| Todas las goroutines bloqueadas | `fatal error: all goroutines are asleep - deadlock!` | revisar quién envía y quién recibe |
| Cerrar un canal dos veces o enviar a uno cerrado | *panic* | que cierre solo el emisor, una vez |
| Olvidar `wg.Add` antes de lanzar la goroutine | `Wait` retorna antes de tiempo | `Add` antes del `go` |
| Copiar un struct que contiene un `Mutex` | candados distintos, sin protección | usar punteros; `go vet` lo detecta |

> [!NOTE]
> ¿Por qué este programa se cuelga?
>
> ```go
> ch := make(chan int)
> ch <- 1
> fmt.Println(<-ch)
> ```
>
> El canal no tiene búfer, así que `ch <- 1` bloquea hasta que otra goroutine reciba. Pero la única goroutine es `main`, que está bloqueada en el envío y nunca llega a la recepción: *deadlock*. Se arregla enviando desde otra goroutine (`go func() { ch <- 1 }()`) o dándole búfer al canal (`make(chan int, 1)`).

> [!TIP]
> Antes de lanzar una goroutine, preguntate: **¿cuándo termina y quién la espera?** Si no hay respuesta, hay una fuga en potencia.
