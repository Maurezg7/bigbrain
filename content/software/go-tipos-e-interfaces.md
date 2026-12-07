+++
title = "Go: structs, métodos, interfaces y genéricos"
summary = "Cómo modela datos Go sin clases: structs, métodos con receptor, composición por embebido, interfaces implícitas y tipos genéricos."
branch = "Go"
order = 2
level = "Intermedio"
tags = ["Go", "structs", "interfaces", "genéricos", "composición"]
+++

## Structs

Go no tiene clases. Los datos se agrupan en **structs**.

```go
type Punto struct {
    X, Y float64
}

type Alumno struct {
    Nombre string
    Edad   int
    Notas  []float64
}

p := Punto{X: 1, Y: 2}
a := Alumno{Nombre: "Ana"}     // los demás campos toman su valor cero
pp := &Punto{3, 4}             // puntero a struct
fmt.Println(pp.X)              // se accede igual, sin ->
```

Las etiquetas (*tags*) agregan metadatos que leen las bibliotecas, por ejemplo para JSON:

```go
type Usuario struct {
    ID     int    `json:"id"`
    Nombre string `json:"nombre"`
    Clave  string `json:"-"`                  // nunca se serializa
    Email  string `json:"email,omitempty"`    // se omite si está vacío
}
```

## Métodos

Un método es una función con un **receptor**. Se puede definir sobre cualquier tipo declarado en el mismo paquete.

```go
func (p Punto) Norma() float64 {          // receptor por valor: trabaja sobre una copia
    return math.Hypot(p.X, p.Y)
}

func (p *Punto) Escalar(k float64) {      // receptor puntero: modifica el original
    p.X *= k
    p.Y *= k
}
```

| Receptor | Cuándo usarlo |
|---|---|
| Por valor `(p Punto)` | el tipo es chico e inmutable y el método solo lee |
| Puntero `(p *Punto)` | el método modifica el receptor, el struct es grande o contiene un `sync.Mutex` |

> [!TIP]
> Si algún método del tipo necesita receptor puntero, usá receptor puntero en **todos**, por coherencia.

## Composición por embebido

En lugar de herencia, Go **embebe** un tipo dentro de otro. Los campos y métodos del tipo embebido se promueven al exterior.

```go
type Persona struct {
    Nombre string
}

func (p Persona) Saludar() string { return "Hola, soy " + p.Nombre }

type Docente struct {
    Persona            // embebido, sin nombre de campo
    Materia string
}

d := Docente{Persona{"Luis"}, "Física"}
fmt.Println(d.Nombre, d.Saludar())   // promovidos
```

No es herencia: un `Docente` **no es** una `Persona` para el sistema de tipos. Es composición con azúcar sintáctico.

## Interfaces

Una **interfaz** es un conjunto de firmas de métodos. Un tipo la satisface **de forma implícita**, con solo tener esos métodos: no hay palabra `implements`.

```go
type Figura interface {
    Area() float64
    Perimetro() float64
}

type Circulo struct{ R float64 }

func (c Circulo) Area() float64      { return math.Pi * c.R * c.R }
func (c Circulo) Perimetro() float64 { return 2 * math.Pi * c.R }

func describir(f Figura) {
    fmt.Printf("área %.2f, perímetro %.2f\n", f.Area(), f.Perimetro())
}

describir(Circulo{2})
```

Interfaces clave de la biblioteca estándar:

| Interfaz | Método | Uso |
|---|---|---|
| `fmt.Stringer` | `String() string` | cómo se imprime un valor |
| `error` | `Error() string` | errores |
| `io.Reader` | `Read(p []byte) (n int, err error)` | cualquier fuente de bytes |
| `io.Writer` | `Write(p []byte) (n int, err error)` | cualquier destino de bytes |
| `sort.Interface` | `Len`, `Less`, `Swap` | ordenar |
| `http.Handler` | `ServeHTTP(w, r)` | atender pedidos HTTP |

> [!IMPORTANT]
> Proverbio de Go: «cuanto más grande la interfaz, más débil la abstracción». Las mejores interfaces tienen uno o dos métodos y se definen **donde se usan**, no donde se implementan. «Aceptá interfaces, devolvé structs.»

### Interfaz vacía y aserciones de tipo

`any` (alias de `interface{}`) acepta cualquier valor. Para recuperar el tipo concreto se usa una **aserción** o un **type switch**:

```go
var v any = 42

n, ok := v.(int)          // ok es false si no es int; sin ok, produce panic

switch x := v.(type) {
case int:
    fmt.Println("entero", x)
case string:
    fmt.Println("texto", x)
default:
    fmt.Println("otro")
}
```

> [!WARNING]
> Una interfaz que contiene un **puntero nil** no es igual a `nil`. Una función que devuelve `error` debe retornar literalmente `nil`, no una variable `*MiError` nula, o la comparación `err != nil` dará verdadero.

## Tipos propios y enumeraciones

```go
type Celsius float64
type Estado int

const (
    Pendiente Estado = iota
    Activo
    Cerrado
)

func (e Estado) String() string {
    return [...]string{"pendiente", "activo", "cerrado"}[e]
}
```

`Celsius` es un tipo distinto de `float64`: no se mezclan sin conversión explícita, lo que evita confundir unidades.

## Genéricos

Desde Go 1.18 las funciones y los tipos pueden tener **parámetros de tipo**, restringidos por una interfaz.

```go
type Numero interface {
    ~int | ~int64 | ~float64      // ~ incluye los tipos derivados
}

func Sumar[T Numero](xs []T) T {
    var total T
    for _, x := range xs {
        total += x
    }
    return total
}

func Mapear[T, U any](xs []T, f func(T) U) []U {
    out := make([]U, 0, len(xs))
    for _, x := range xs {
        out = append(out, f(x))
    }
    return out
}

type Pila[T any] struct{ items []T }

func (p *Pila[T]) Apilar(x T) { p.items = append(p.items, x) }
```

| Restricción | Significado |
|---|---|
| `any` | cualquier tipo |
| `comparable` | admite `==` y `!=` (sirve como clave de mapa) |
| `cmp.Ordered` | admite `<`, `>` |
| interfaz con unión de tipos | solo esos tipos |

Los paquetes `slices` y `maps` de la biblioteca estándar usan genéricos: `slices.Sort`, `slices.Contains`, `slices.Index`, `maps.Keys`.

> [!NOTE]
> Se quiere que `fmt.Println(t)` muestre una temperatura como `21.5 °C`. ¿Qué hace falta?
>
> `fmt` busca la interfaz `fmt.Stringer`. Alcanza con agregarle el método al tipo:
>
> ```go
> func (c Celsius) String() string {
>     return fmt.Sprintf("%.1f °C", float64(c))
> }
> ```
>
> No hay que declarar que `Celsius` implementa `Stringer`: tener el método es suficiente. La conversión a `float64` dentro del método evita una recursión infinita.
