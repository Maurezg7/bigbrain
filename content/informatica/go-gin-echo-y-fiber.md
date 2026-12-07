+++
title = "Go: Gin, Echo y Fiber"
summary = "Los tres frameworks web más usados de Go: rutas, binding y validación, middleware, manejo de errores, y cómo elegir entre ellos y la biblioteca estándar."
branch = "Frameworks de Go"
order = 2
level = "Intermedio"
tags = ["Go", "Gin", "Echo", "Fiber", "framework web"]
+++

## Qué agregan sobre net/http

Los *frameworks* web de Go son delgados. No traen ORM ni inyección de dependencias: agregan un **contexto** por pedido con atajos para leer datos y responder, *binding* y validación de la entrada, grupos de rutas y *middlewares* listos.

| | Gin | Echo | Fiber |
|---|---|---|---|
| Base | `net/http` | `net/http` | `fasthttp` |
| Firma del *handler* | `func(c *gin.Context)` | `func(c echo.Context) error` | `func(c fiber.Ctx) error` |
| Errores | se responden en el *handler* | se **devuelven**; manejador central | se devuelven; manejador central |
| Estilo | el más difundido | API prolija, tipada | inspirado en Express de Node.js |
| Compatible con *middlewares* estándar | sí, con adaptador | sí, con adaptador | no directamente |

## Gin

Es el *framework* de Go con mayor adopción. Usa un enrutador basado en árbol de prefijos (*radix tree*).

```go
package main

import (
    "net/http"

    "github.com/gin-gonic/gin"
)

type NuevoAlumno struct {
    Nombre string `json:"nombre" binding:"required,min=2"`
    Email  string `json:"email"  binding:"required,email"`
    Edad   int    `json:"edad"   binding:"gte=16,lte=120"`
}

func main() {
    r := gin.Default()                       // incluye registro y recuperación de panics

    r.GET("/alumnos/:id", func(c *gin.Context) {
        id := c.Param("id")
        orden := c.DefaultQuery("orden", "nombre")
        c.JSON(http.StatusOK, gin.H{"id": id, "orden": orden})
    })

    r.POST("/alumnos", func(c *gin.Context) {
        var entrada NuevoAlumno
        if err := c.ShouldBindJSON(&entrada); err != nil {
            c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
            return
        }
        c.JSON(http.StatusCreated, entrada)
    })

    api := r.Group("/api/v1", autenticar())  // grupo con middleware
    {
        api.GET("/perfil", verPerfil)
    }

    r.Run(":8080")
}
```

La validación usa etiquetas del paquete `go-playground/validator`.

Un *middleware* de Gin llama a `c.Next()` para seguir o a `c.Abort…` para cortar:

```go
func autenticar() gin.HandlerFunc {
    return func(c *gin.Context) {
        usuario, err := validarToken(c.GetHeader("Authorization"))
        if err != nil {
            c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "no autorizado"})
            return
        }
        c.Set("usuario", usuario)
        c.Next()
    }
}
```

> [!WARNING]
> `c.JSON` no termina la función. Después de responder un error hay que hacer `return`, o el código sigue y escribe una segunda respuesta.

En producción se define `GIN_MODE=release` para desactivar la salida de depuración.

## Echo

Su rasgo distintivo es que los *handlers* **devuelven un error**, y un manejador central lo convierte en respuesta. El código queda más parecido al Go idiomático.

```go
e := echo.New()
e.Use(middleware.Logger())
e.Use(middleware.Recover())

e.GET("/alumnos/:id", func(c echo.Context) error {
    id := c.Param("id")
    alumno, err := repo.Buscar(c.Request().Context(), id)
    if errors.Is(err, ErrNoEncontrado) {
        return echo.NewHTTPError(http.StatusNotFound, "alumno no encontrado")
    }
    if err != nil {
        return err                           // el manejador central responde 500
    }
    return c.JSON(http.StatusOK, alumno)
})

e.POST("/alumnos", func(c echo.Context) error {
    var entrada NuevoAlumno
    if err := c.Bind(&entrada); err != nil {
        return echo.NewHTTPError(http.StatusBadRequest, "cuerpo inválido")
    }
    if err := c.Validate(&entrada); err != nil {
        return err
    }
    return c.JSON(http.StatusCreated, entrada)
})

e.HTTPErrorHandler = func(err error, c echo.Context) {
    // un único lugar para traducir errores a respuestas
}

e.Logger.Fatal(e.Start(":8080"))
```

`c.Bind` llena el struct desde la ruta, la consulta y el cuerpo según las etiquetas `param`, `query` y `json`. Echo no trae validador: se registra uno en `e.Validator`.

## Fiber

Fiber imita la API de **Express** y está construido sobre `fasthttp`, una implementación HTTP alternativa que reutiliza objetos para reducir asignaciones de memoria.

```go
app := fiber.New()

app.Get("/alumnos/:id", func(c fiber.Ctx) error {
    return c.JSON(fiber.Map{"id": c.Params("id")})
})

app.Post("/alumnos", func(c fiber.Ctx) error {
    var entrada NuevoAlumno
    if err := c.Bind().Body(&entrada); err != nil {
        return fiber.NewError(fiber.StatusBadRequest, "cuerpo inválido")
    }
    return c.Status(fiber.StatusCreated).JSON(entrada)
})

log.Fatal(app.Listen(":8080"))
```

> [!WARNING]
> Como `fasthttp` **reutiliza** los búferes, los valores que devuelve el contexto (parámetros, cuerpo) solo son válidos dentro del *handler*. Para guardarlos o pasarlos a otra goroutine hay que copiarlos. Además, al no basarse en `net/http`, los *middlewares* y herramientas del ecosistema estándar no se pueden usar directamente.

La API cambió entre versiones mayores (en la v2 el contexto era `*fiber.Ctx` y el cuerpo se leía con `c.BodyParser`): conviene revisar la documentación de la versión instalada.

## Lo que comparten

| Función | Gin | Echo | Fiber |
|---|---|---|---|
| Parámetro de ruta | `c.Param("id")` | `c.Param("id")` | `c.Params("id")` |
| Consulta | `c.Query("q")` | `c.QueryParam("q")` | `c.Query("q")` |
| Leer JSON | `c.ShouldBindJSON(&v)` | `c.Bind(&v)` | `c.Bind().Body(&v)` |
| Responder JSON | `c.JSON(200, v)` | `c.JSON(200, v)` | `c.JSON(v)` |
| Grupos | `r.Group("/api")` | `e.Group("/api")` | `app.Group("/api")` |
| Archivos estáticos | `r.Static` | `e.Static` | *middleware* `static` |

Todos ofrecen *middlewares* de CORS, compresión, límite de pedidos, JWT, recuperación de *panics* y registro.

## Otros frameworks

| Proyecto | Enfoque |
|---|---|
| **chi** | enrutador mínimo sobre `net/http` |
| **Huma** | API con OpenAPI generado a partir de los tipos; se monta sobre cualquier enrutador |
| **Beego**, **Buffalo** | *frameworks* completos al estilo MVC, con ORM y generadores |
| **go-zero**, **Kratos** | microservicios, con generación de código y gobierno de servicios |
| **Templ**, **html/template** | plantillas HTML del lado del servidor, muy usadas junto a htmx |
| **gorilla/mux**, **gorilla/websocket** | enrutador clásico y WebSockets |

## Cómo elegir

| Situación | Opción |
|---|---|
| Servicio chico, mínimo de dependencias | `net/http` o chi |
| Equipo que quiere documentación abundante y convenciones conocidas | Gin |
| Preferencia por errores devueltos y API tipada | Echo |
| Equipo que viene de Node.js, o rendimiento bruto como prioridad | Fiber |
| API pública con contrato OpenAPI | Huma |

> [!NOTE]
> Un servicio en Gin responde 200 con cuerpo vacío cuando falla la base de datos. El *handler* es:
>
> ```go
> alumno, err := repo.Buscar(id)
> if err != nil {
>     c.Error(err)
> }
> c.JSON(http.StatusOK, alumno)
> ```
>
> `c.Error` solo **registra** el error en el contexto; no responde ni corta. La ejecución sigue y envía 200 con un alumno vacío. Lo correcto es responder y salir:
>
> ```go
> if err != nil {
>     c.JSON(http.StatusInternalServerError, gin.H{"error": "error interno"})
>     return
> }
> ```

> [!TIP]
> En la mayoría de los servicios el cuello de botella es la base de datos, no el enrutador. Elegí el *framework* por claridad y ecosistema antes que por *benchmarks*.
