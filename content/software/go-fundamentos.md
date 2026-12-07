+++
title = "Go: fundamentos"
summary = "El lenguaje Go desde cero: herramientas, paquetes, variables, tipos básicos, control de flujo, funciones con múltiples retornos, slices y mapas."
branch = "Go"
order = 1
level = "Básico"
tags = ["Go", "Golang", "sintaxis", "slices", "mapas"]
+++

## Qué es Go

**Go** (también llamado Golang) es un lenguaje compilado, de tipado estático y con recolector de basura, creado en Google en 2009 por Robert Griesemer, Rob Pike y Ken Thompson. Se diseñó para escribir servidores y herramientas: compila rápido, produce un único ejecutable sin dependencias y trae la concurrencia integrada en el lenguaje.

| Rasgo | Go |
|---|---|
| Tipado | estático, con inferencia local |
| Memoria | recolector de basura concurrente |
| Paradigma | imperativo, con interfaces y composición; sin herencia |
| Concurrencia | *goroutines* y canales |
| Distribución | binario estático, compilación cruzada con dos variables de entorno |
| Usos típicos | servicios web, redes, nube (Docker, Kubernetes y Terraform están escritos en Go) |

Su filosofía es la **simplicidad**: pocas palabras clave (25), una sola forma de bucle y un formato de código único impuesto por `gofmt`.

## Primer programa

```go
package main

import "fmt"

func main() {
    fmt.Println("Hola, BigBrain")
}
```

Todo archivo pertenece a un **paquete**. El paquete `main` con la función `main` produce un ejecutable.

```bash
go mod init ejemplo.com/hola   # crea go.mod: define el módulo
go run .                       # compila y ejecuta
go build                       # genera el ejecutable
go fmt ./...                   # formatea
go vet ./...                   # busca errores comunes
go test ./...                  # corre las pruebas
```

## Variables y constantes

```go
var nombre string = "Ana"
var edad = 20            // tipo inferido: int
promedio := 8.5          // declaración corta, solo dentro de funciones
var activo bool          // valor cero: false

const Pi = 3.14159
const (
    Lunes = iota         // 0
    Martes               // 1
    Miercoles            // 2
)
```

> [!IMPORTANT]
> Toda variable tiene un **valor cero** si no se la inicializa: `0` para números, `""` para cadenas, `false` para booleanos y `nil` para punteros, slices, mapas, canales, funciones e interfaces. No existen variables sin inicializar.

Una variable local o un paquete importado que no se usa es un **error de compilación**.

## Tipos básicos

| Grupo | Tipos |
|---|---|
| Enteros | `int`, `int8`, `int16`, `int32`, `int64`, `uint`, `uint8` (`byte`), `uint16`, `uint32`, `uint64`, `uintptr` |
| Flotantes | `float32`, `float64` |
| Complejos | `complex64`, `complex128` |
| Texto | `string` (inmutable, bytes en UTF-8), `rune` (alias de `int32`, un punto de código Unicode) |
| Lógico | `bool` |

No hay conversiones implícitas entre tipos numéricos:

```go
var i int = 42
var f float64 = float64(i)
var u uint8 = uint8(i)
```

## Control de flujo

```go
if x := calcular(); x > 10 {      // sentencia inicial opcional
    fmt.Println("grande")
} else {
    fmt.Println("chico")
}

for i := 0; i < 5; i++ { }        // clásico
for n < 100 { n *= 2 }            // como un while
for { break }                     // infinito
for i, v := range []int{4, 5} { } // índice y valor
for i := range 3 { }              // 0, 1, 2

switch dia {
case "sábado", "domingo":
    fmt.Println("fin de semana")
default:
    fmt.Println("día hábil")
}
```

`for` es el único bucle. `switch` no necesita `break`: cada caso termina solo (para continuar al siguiente se usa `fallthrough`).

### defer

`defer` posterga una llamada hasta que la función que la contiene retorna. Se usa para liberar recursos, y las llamadas diferidas se ejecutan en orden inverso.

```go
f, err := os.Open("datos.txt")
if err != nil {
    return err
}
defer f.Close()
```

## Funciones

```go
func sumar(a, b int) int {
    return a + b
}

func dividir(a, b float64) (float64, error) {
    if b == 0 {
        return 0, errors.New("división por cero")
    }
    return a / b, nil
}

func promedio(nums ...float64) float64 {     // variádica
    total := 0.0
    for _, n := range nums {
        total += n
    }
    return total / float64(len(nums))
}
```

Las funciones son valores de primera clase y pueden ser **clausuras**:

```go
func contador() func() int {
    n := 0
    return func() int {
        n++
        return n
    }
}
```

## Arreglos y slices

Un **arreglo** tiene tamaño fijo, que forma parte del tipo: `[3]int` y `[4]int` son tipos distintos. Casi siempre se usan **slices**, que son una vista de tamaño variable sobre un arreglo.

```go
var a [3]int                 // arreglo: [0 0 0]
s := []int{1, 2, 3}          // slice
s = append(s, 4)             // puede realojar
t := s[1:3]                  // [2 3]: comparte memoria con s
m := make([]int, 0, 10)      // longitud 0, capacidad 10

fmt.Println(len(s), cap(s))
```

Un slice es una estructura de tres campos: puntero al arreglo, **longitud** y **capacidad**.

> [!WARNING]
> Un sub-slice **comparte** el arreglo subyacente: modificar `t[0]` modifica `s[1]`. Además, `append` puede o no realojar, así que siempre se asigna el resultado: `s = append(s, x)`. Para una copia independiente se usa `slices.Clone(s)` o `copy`.

## Mapas

```go
edades := map[string]int{"Ana": 20, "Luis": 22}
edades["Eva"] = 19

edad, ok := edades["Juan"]   // ok es false si la clave no existe
delete(edades, "Luis")

for nombre, edad := range edades {   // orden no determinista
    fmt.Println(nombre, edad)
}
```

Leer una clave inexistente devuelve el valor cero. Escribir en un mapa `nil` produce un *panic*: hay que crearlo con un literal o con `make`.

## Cadenas

Una `string` es una secuencia inmutable de bytes. `len(s)` cuenta **bytes**, no caracteres; `range` recorre **runas**.

```go
s := "año"
fmt.Println(len(s))                    // 4: la ñ ocupa 2 bytes
fmt.Println(utf8.RuneCountInString(s)) // 3

for i, r := range s {
    fmt.Printf("%d:%c ", i, r)         // 0:a 1:ñ 3:o
}
```

Para construir cadenas largas se usa `strings.Builder`; el paquete `strings` trae `Split`, `Join`, `Contains`, `TrimSpace`, `ToUpper` y demás.

## Punteros

Go tiene punteros, pero **sin aritmética**. Sirven para compartir y modificar un valor.

```go
func duplicar(n *int) {
    *n *= 2
}

x := 5
duplicar(&x)       // x vale 10
```

Los argumentos se pasan siempre **por valor** (se copian). Para modificar el original se pasa un puntero. Slices, mapas y canales ya contienen referencias internas, así que copiarlos es barato.

## Visibilidad

No hay `public` ni `private`: un identificador que empieza con **mayúscula** se exporta fuera del paquete; con minúscula es privado del paquete.

```go
func Calcular() {}   // exportada
func auxiliar() {}   // privada del paquete
```

> [!NOTE]
> ¿Qué imprime este programa?
>
> ```go
> a := []int{1, 2, 3, 4}
> b := a[:2]
> b = append(b, 99)
> fmt.Println(a)
> ```
>
> `b` tiene longitud 2 y capacidad 4, porque comparte el arreglo de `a`. Como hay capacidad, `append` no realoja y escribe en la posición 2 del arreglo compartido. Imprime `[1 2 99 4]`.

> [!TIP]
> En Go lo idiomático es lo simple: funciones cortas, errores como valores, nombres breves y el formato que decide `gofmt`.
