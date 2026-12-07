+++
title = "Go: gRPC, CLI con Cobra y el ecosistema"
summary = "Servicios gRPC con Protocol Buffers, herramientas de línea de comandos con Cobra y Viper, registro con slog, observabilidad y las bibliotecas más usadas de Go."
branch = "Frameworks de Go"
order = 4
level = "Avanzado"
tags = ["Go", "gRPC", "Protocol Buffers", "Cobra", "microservicios"]
+++

## gRPC

**gRPC** es un marco de llamadas a procedimiento remoto sobre HTTP/2. El contrato se escribe en **Protocol Buffers** y de él se genera el código del cliente y del servidor. Go es uno de sus lenguajes de referencia.

| | REST con JSON | gRPC |
|---|---|---|
| Contrato | opcional (OpenAPI) | obligatorio (`.proto`) |
| Formato | texto | binario, compacto |
| Transporte | HTTP/1.1 o HTTP/2 | HTTP/2 |
| *Streaming* | limitado | en ambos sentidos |
| Uso desde el navegador | directo | necesita un intermediario (gRPC-Web, Connect) |
| Uso típico | API públicas | comunicación entre servicios internos |

### El contrato

```protobuf
syntax = "proto3";

package cursos.v1;

option go_package = "ejemplo.com/gen/cursos/v1;cursosv1";

service Cursos {
  rpc Buscar(BuscarRequest) returns (Curso);
  rpc Listar(ListarRequest) returns (stream Curso);     // streaming del servidor
}

message BuscarRequest { int64 id = 1; }
message ListarRequest { string carrera = 1; }

message Curso {
  int64 id = 1;
  string nombre = 2;
  int32 creditos = 3;
}
```

Los números (`= 1`, `= 2`) identifican cada campo en el formato binario. **No se reutilizan ni se cambian**: de eso depende la compatibilidad entre versiones.

```bash
protoc --go_out=. --go-grpc_out=. cursos.proto
```

En la práctica se usa **Buf** (`buf generate`), que además verifica estilo y cambios incompatibles.

### Servidor y cliente

```go
type servidor struct {
    cursosv1.UnimplementedCursosServer
    repo Repositorio
}

func (s *servidor) Buscar(ctx context.Context, req *cursosv1.BuscarRequest) (*cursosv1.Curso, error) {
    c, err := s.repo.Buscar(ctx, req.GetId())
    if errors.Is(err, ErrNoEncontrado) {
        return nil, status.Error(codes.NotFound, "curso no encontrado")
    }
    if err != nil {
        return nil, status.Error(codes.Internal, "error interno")
    }
    return &cursosv1.Curso{Id: c.ID, Nombre: c.Nombre}, nil
}

func main() {
    lis, _ := net.Listen("tcp", ":50051")
    s := grpc.NewServer(grpc.UnaryInterceptor(registrar))
    cursosv1.RegisterCursosServer(s, &servidor{})
    log.Fatal(s.Serve(lis))
}
```

```go
conn, err := grpc.NewClient("localhost:50051",
    grpc.WithTransportCredentials(insecure.NewCredentials()))   // solo para desarrollo
defer conn.Close()

cliente := cursosv1.NewCursosClient(conn)
curso, err := cliente.Buscar(ctx, &cursosv1.BuscarRequest{Id: 7})
if status.Code(err) == codes.NotFound { /* … */ }
```

| Tipo de llamada | Firma en `.proto` |
|---|---|
| Unaria | `rpc F(Req) returns (Res)` |
| *Streaming* del servidor | `returns (stream Res)` |
| *Streaming* del cliente | `rpc F(stream Req)` |
| Bidireccional | `rpc F(stream Req) returns (stream Res)` |

Los **interceptores** son el equivalente a los *middlewares*: autenticación, registro, métricas y reintentos. Los plazos viajan en el `context` y se propagan de servicio en servicio.

Alternativas: **ConnectRPC** genera *handlers* compatibles con `net/http` que hablan gRPC, gRPC-Web y JSON a la vez; **grpc-gateway** expone un servicio gRPC como API REST.

## Herramientas de línea de comandos

Go es muy usado para CLI porque genera un único binario. Para programas simples alcanza el paquete estándar `flag`:

```go
puerto := flag.Int("puerto", 8080, "puerto de escucha")
verboso := flag.Bool("v", false, "salida detallada")
flag.Parse()
```

### Cobra

**Cobra** es la biblioteca estándar de facto para CLI con subcomandos; la usan `kubectl`, `docker`, `gh` y `hugo`.

```go
var raiz = &cobra.Command{
    Use:   "notas",
    Short: "Administra notas de alumnos",
}

var formato string

var listar = &cobra.Command{
    Use:   "listar [materia]",
    Short: "Lista las notas de una materia",
    Args:  cobra.ExactArgs(1),
    RunE: func(cmd *cobra.Command, args []string) error {
        return listarNotas(cmd.Context(), args[0], formato)
    },
}

func main() {
    listar.Flags().StringVarP(&formato, "formato", "f", "tabla", "tabla, json o csv")
    raiz.AddCommand(listar)

    if err := raiz.Execute(); err != nil {
        os.Exit(1)
    }
}
```

Genera sola la ayuda (`--help`) y el autocompletado para bash, zsh, fish y PowerShell.

| Biblioteca | Función |
|---|---|
| **Viper** | configuración desde archivos, variables de entorno y *flags* |
| **koanf**, **envconfig** | alternativas más livianas |
| **Bubble Tea**, **Lip Gloss** | interfaces de terminal interactivas (modelo Elm) y estilos |
| **urfave/cli** | alternativa a Cobra |

## Registro y observabilidad

```go
logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
logger.Info("pedido atendido", "ruta", "/cursos", "estado", 200, "ms", 12)
```

`log/slog` es el registro **estructurado** de la biblioteca estándar: pares clave-valor en lugar de texto libre, fáciles de filtrar.

| Necesidad | Herramienta |
|---|---|
| Registro estructurado | `log/slog`; `zap` y `zerolog` cuando importa el rendimiento |
| Métricas | `prometheus/client_golang` |
| Trazas distribuidas | OpenTelemetry (`go.opentelemetry.io/otel`) |
| Perfiles | `net/http/pprof` |

## El ecosistema

| Área | Bibliotecas |
|---|---|
| Web | `net/http`, chi, Gin, Echo, Fiber |
| Datos | pgx, sqlc, GORM, ent, `go-redis` |
| Mensajería | `segmentio/kafka-go`, `nats.go`, `amqp091-go` (RabbitMQ) |
| Validación | `go-playground/validator` |
| Pruebas | `testify`, `go-cmp`, `testcontainers-go`, `gomock` |
| Inyección de dependencias | manual por constructores; `wire` (generación), `fx` (en ejecución) |
| Concurrencia | `golang.org/x/sync/errgroup`, `singleflight` |
| Nube | SDK de AWS, GCP y Azure; `client-go` para Kubernetes |
| Tareas en segundo plano | `asynq`, `river` |
| WebAssembly y embebidos | **TinyGo**, compilador alternativo para microcontroladores y WASM |
| Aplicaciones de escritorio | **Wails** (interfaz web + Go), **Fyne** (nativo) |

## Desplegar

Un binario estático permite imágenes de contenedor mínimas:

```dockerfile
FROM golang:1.24 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /api ./cmd/api

FROM gcr.io/distroless/static-debian12
COPY --from=build /api /api
USER nonroot
ENTRYPOINT ["/api"]
```

Con `CGO_ENABLED=0` el ejecutable no depende de la biblioteca de C y corre en una imagen sin sistema operativo.

> [!NOTE]
> En un `.proto` en producción se quiere quitar el campo `string telefono = 4;` y agregar `string email`. ¿Qué número lleva el campo nuevo?
>
> No puede ser 4. Un cliente viejo todavía envía el teléfono con el número 4, y el servidor nuevo lo interpretaría como email. Se usa un número libre y se **reserva** el anterior:
>
> ```protobuf
> reserved 4;
> reserved "telefono";
> string email = 5;
> ```

> [!TIP]
> Regla del ecosistema Go: primero la biblioteca estándar, después una biblioteca chica y enfocada, y un *framework* solo cuando resuelve un problema que ya tenés.
