+++
title = "Go: errores, módulos y pruebas"
summary = "Errores como valores, envoltura con %w, panic y recover, módulos y dependencias, organización de un proyecto, pruebas con tablas, benchmarks y buenas prácticas."
branch = "Go"
order = 4
level = "Intermedio"
tags = ["Go", "errores", "módulos", "pruebas", "buenas prácticas"]
+++

## Errores como valores

Go no tiene excepciones. Una función que puede fallar devuelve un `error` como último valor, y quien llama lo revisa **en el momento**.

```go
datos, err := os.ReadFile("config.json")
if err != nil {
    return fmt.Errorf("leer configuración: %w", err)
}
```

`error` es una interfaz con un solo método, `Error() string`.

### Crear, envolver e inspeccionar

```go
var ErrNoEncontrado = errors.New("no encontrado")      // error centinela

type ErrValidacion struct {                            // error con datos
    Campo string
}

func (e *ErrValidacion) Error() string { return "campo inválido: " + e.Campo }

func buscar(id int) (*Usuario, error) {
    u, err := repo.Leer(id)
    if err != nil {
        return nil, fmt.Errorf("buscar usuario %d: %w", id, err)   // %w envuelve
    }
    return u, nil
}

_, err := buscar(7)
if errors.Is(err, ErrNoEncontrado) { /* compara contra un centinela, a través de las envolturas */ }

var ev *ErrValidacion
if errors.As(err, &ev) { fmt.Println(ev.Campo) }       // extrae un tipo concreto
```

| Herramienta | Para qué |
|---|---|
| `errors.New`, `fmt.Errorf` | crear un error |
| `fmt.Errorf("…: %w", err)` | agregar contexto conservando el original |
| `errors.Is(err, objetivo)` | ¿es este error, en algún nivel? |
| `errors.As(err, &destino)` | ¿hay un error de este tipo, en algún nivel? |
| `errors.Join(e1, e2)` | combinar varios errores |

> [!TIP]
> Un buen mensaje de error dice **qué se intentaba hacer**, en minúscula y sin punto final, de modo que al encadenarse se lea de corrido: `guardar pedido: insertar fila: conexión rechazada`.

### panic y recover

`panic` detiene la función y desarma la pila ejecutando los `defer`. `recover`, llamado dentro de un `defer`, lo captura.

```go
defer func() {
    if r := recover(); r != nil {
        log.Printf("recuperado: %v", r)
    }
}()
```

> [!WARNING]
> `panic` no es el mecanismo normal de errores. Se reserva para fallas de programación (índice fuera de rango, puntero nulo) o estados imposibles. Los servidores HTTP usan `recover` para que un pedido roto no tire abajo el proceso.

## Módulos

Un **módulo** es un conjunto de paquetes versionado, definido por el archivo `go.mod`.

```text
module github.com/ana/tienda

go 1.24

require (
    github.com/go-chi/chi/v5 v5.2.1
    github.com/jackc/pgx/v5 v5.7.2
)
```

| Comando | Efecto |
|---|---|
| `go mod init ruta` | crea el módulo |
| `go get paquete@v1.2.3` | agrega o actualiza una dependencia |
| `go mod tidy` | agrega las que faltan y quita las que sobran |
| `go list -m all` | lista todas las dependencias |
| `go install paquete@latest` | instala un ejecutable |
| `go work init` | *workspace* para trabajar con varios módulos locales |

`go.sum` guarda las sumas de verificación de cada dependencia y se sube al repositorio. Las versiones siguen **versionado semántico**; a partir de la v2, el número mayor forma parte de la ruta de importación (`…/chi/v5`).

## Organización de un proyecto

```text
tienda/
├── go.mod
├── cmd/
│   └── api/
│       └── main.go        # punto de entrada: arma y arranca
├── internal/              # no importable desde otros módulos
│   ├── pedido/            # un paquete por dominio
│   │   ├── pedido.go
│   │   ├── repositorio.go
│   │   └── pedido_test.go
│   └── http/
└── migrations/
```

- El directorio `internal/` lo hace cumplir el compilador: solo lo importa el propio módulo.
- Los paquetes se nombran en minúscula, cortos y por **lo que proveen** (`pedido`, `auth`), no `utils` ni `common`.
- No se permiten importaciones circulares entre paquetes.

## Pruebas

Las pruebas viven en archivos `_test.go`, junto al código, y usan el paquete estándar `testing`.

```go
func Sumar(a, b int) int { return a + b }
```

```go
func TestSumar(t *testing.T) {
    casos := []struct {
        nombre string
        a, b   int
        quiero int
    }{
        {"positivos", 2, 3, 5},
        {"con cero", 0, 7, 7},
        {"negativos", -2, -3, -5},
    }

    for _, c := range casos {
        t.Run(c.nombre, func(t *testing.T) {
            if got := Sumar(c.a, c.b); got != c.quiero {
                t.Errorf("Sumar(%d, %d) = %d; quiero %d", c.a, c.b, got, c.quiero)
            }
        })
    }
}
```

Este estilo se llama **pruebas guiadas por tabla** y es el idiomático en Go.

| Comando | Efecto |
|---|---|
| `go test ./...` | corre todas las pruebas |
| `go test -run TestSumar -v` | una prueba, con detalle |
| `go test -race ./...` | con detector de carreras |
| `go test -cover ./...` | cobertura |
| `go test -bench=. -benchmem` | *benchmarks* |
| `go test -fuzz=FuzzParsear` | pruebas con entradas aleatorias (*fuzzing*) |

```go
func BenchmarkSumar(b *testing.B) {
    for b.Loop() {
        Sumar(2, 3)
    }
}
```

Para probar código HTTP sin abrir un puerto está `net/http/httptest`. Las dependencias se reemplazan pasando **interfaces** chicas, no con *frameworks* de simulación.

## Herramientas

| Herramienta | Función |
|---|---|
| `gofmt`, `goimports` | formato único y orden de importaciones |
| `go vet` | errores sospechosos |
| `staticcheck`, `golangci-lint` | análisis estático adicional |
| `govulncheck` | vulnerabilidades conocidas en las dependencias |
| `pprof` | perfiles de CPU y memoria |
| `dlv` (Delve) | depurador |

Compilación cruzada con dos variables de entorno:

```bash
GOOS=linux GOARCH=arm64 go build -o api ./cmd/api
```

## Buenas prácticas

- Revisar **cada** error; no descartarlo con `_` salvo que haya una razón clara.
- Devolver temprano en el caso de error y dejar el camino feliz sin indentar.
- Pasar `context.Context` como primer parámetro en todo lo que haga entrada y salida.
- Evitar el estado global; inyectar dependencias por constructor.
- Hacer que el **valor cero sea útil**: un `bytes.Buffer` o un `sync.Mutex` se usan sin inicializar.
- Preferir la biblioteca estándar antes de sumar una dependencia.
- Documentar lo exportado con un comentario que empiece por su nombre.

> [!NOTE]
> Una función devuelve `fmt.Errorf("guardar: %v", err)` y quien llama hace `errors.Is(err, sql.ErrNoRows)`. ¿Funciona?
>
> No. `%v` solo copia el **texto** del error original; la cadena de errores se corta y `errors.Is` da falso. Hay que envolver con `%w`: `fmt.Errorf("guardar: %w", err)`. Entonces `errors.Is` recorre la cadena y encuentra `sql.ErrNoRows`.
