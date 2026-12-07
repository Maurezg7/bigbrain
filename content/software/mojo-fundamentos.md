+++
title = "Mojo: fundamentos"
summary = "El lenguaje Mojo: sintaxis de Python con tipado estático y rendimiento de sistemas. Variables, funciones, structs, errores, colecciones e interoperabilidad con Python."
branch = "Mojo"
order = 1
level = "Intermedio"
tags = ["Mojo", "Python", "tipado estático", "alto rendimiento", "IA"]
+++

## Qué es Mojo

**Mojo** es un lenguaje creado por la empresa Modular, fundada por Chris Lattner (creador de LLVM, Clang y Swift). Busca unir dos mundos: la **sintaxis de Python** y el **rendimiento de C++ o Rust**, con foco en inteligencia artificial y cómputo en CPU y GPU. Usa archivos `.mojo` (o `.🔥`) y se compila sobre la infraestructura MLIR.

| | Python | Mojo |
|---|---|---|
| Ejecución | interpretado | compilado a código nativo |
| Tipos | dinámicos | estáticos, verificados al compilar |
| Memoria | recolector de basura | *ownership*, sin recolector |
| Paralelismo | limitado por el GIL | hilos reales, SIMD y GPU |
| Metaprogramación | en ejecución | en compilación |
| Bibliotecas de Python | nativas | se importan mediante interoperabilidad |

> [!WARNING]
> Mojo es un lenguaje joven y **su sintaxis cambió varias veces**. Tutoriales viejos usan `fn`, `let`, `inout`, `borrowed` y `owned`, que ya no existen. Esta lección sigue la versión 1.x; ante la duda, mandan el manual oficial y el registro de cambios.

## Primer programa

```mojo
def main():
    print("Hola, BigBrain")
```

Todo programa necesita una función `main()`: Mojo no admite código suelto en el nivel superior del archivo.

```bash
mojo run hola.mojo        # compila y ejecuta
mojo build hola.mojo      # genera un ejecutable
mojo format hola.mojo     # formatea
```

Los proyectos se gestionan con un administrador de entornos (como Pixi o uv), que instala el compilador como una dependencia más.

## Variables

```mojo
def main():
    var x = 10                 # tipo inferido: Int
    var nombre: String = "Ana"
    var total: Float64
    total = 8.5

    x = 20                     # se puede reasignar
    # x = "texto"              # error: el tipo no cambia
```

Las variables se declaran con `var` y tienen **tipo estático**: se fija al compilar con el primer valor asignado y no cambia.

## Tipos básicos

| Grupo | Tipos |
|---|---|
| Enteros | `Int`, `UInt`, `Int8` a `Int64`, `UInt8` a `UInt64` |
| Flotantes | `Float16`, `Float32`, `Float64` |
| Otros | `Bool`, `String` |
| Colecciones | `List[T]`, `Dict[K, V]`, `Set[T]`, `Optional[T]` |
| Vectoriales | `SIMD[tipo, tamaño]` |

```mojo
def main():
    var notas: List[Float64] = [7.5, 8.0, 9.25]
    notas.append(6.0)

    var edades = Dict[String, Int]()
    edades["Ana"] = 20

    for n in notas:
        print(n)
```

Los enteros son de ancho fijo, como en C: `Int` tiene el tamaño de palabra de la máquina. No son enteros de precisión arbitraria como en Python.

## Funciones

```mojo
def saludar(nombre: String) -> String:
    return "Hola, " + nombre + "!"

def potencia(base: Int, exp: Int = 2) -> Int:
    return base**exp

def sumar(*valores: Int) -> Int:
    var total: Int = 0
    for v in valores:
        total = total + v
    return total

def main():
    print(saludar("Ana"))
    print(potencia(3))             # 9
    print(potencia(exp=3, base=2)) # 8
    print(sumar(1, 2, 3))          # 6
```

Los argumentos y el retorno llevan tipo. Se admiten valores por defecto, argumentos por nombre y variádicos, igual que en Python.

Por defecto, un argumento es una **referencia inmutable**: la función puede leerlo pero no modificarlo, y no se copia. Para modificarlo se declara `mut`. El tema siguiente lo desarrolla.

```mojo
def incrementar(mut x: Int):
    x += 1

def main():
    var a = 1
    incrementar(a)
    print(a)        # 2
```

## Control de flujo

Es el de Python: bloques por indentación, `if`/`elif`/`else`, `for … in`, `while`, `break` y `continue`.

```mojo
def clasificar(nota: Int) -> String:
    if nota >= 7:
        return "promocionado"
    elif nota >= 4:
        return "regular"
    else:
        return "libre"

def main():
    for i in range(1, 11):
        if i % 2 == 0:
            continue
        print(i, clasificar(i))
```

## Structs

El tipo de dato propio es el **struct**. Se parece a una clase de Python (campos, métodos, sobrecarga de operadores), pero es **estático**: sus campos se fijan al compilar y no hay despacho dinámico ni atributos agregados en ejecución.

```mojo
@fieldwise_init
struct Punto(Copyable):
    var x: Float64
    var y: Float64

    def norma(self) -> Float64:
        return (self.x * self.x + self.y * self.y) ** 0.5

    def escalar(mut self, k: Float64):
        self.x *= k
        self.y *= k

    def __add__(self, otro: Self) -> Self:
        return Self(self.x + otro.x, self.y + otro.y)

def main():
    var p = Punto(3.0, 4.0)
    print(p.norma())          # 5.0
    p.escalar(2.0)
    var q = p + Punto(1.0, 1.0)
    print(q.x, q.y)
```

- `@fieldwise_init` genera el inicializador que recibe un argumento por campo.
- Entre paréntesis van los ***traits*** que el struct cumple; `Copyable` permite copiarlo.
- Un método que modifica el struct declara `mut self`.

Para escribir el inicializador a mano se usa `out self`:

```mojo
struct Contador:
    var valor: Int

    def __init__(out self, inicio: Int = 0):
        self.valor = inicio
```

## Errores

Una función que puede fallar lo declara con `raises`. Los errores se lanzan con `raise` y se tratan con `try`/`except`.

```mojo
def dividir(a: Float64, b: Float64) raises -> Float64:
    if b == 0:
        raise Error("división por cero")
    return a / b

def main():
    try:
        print(dividir(10, 0))
    except e:
        print("falló:", e)
    finally:
        print("fin")
```

A diferencia de las excepciones de C++ o Java, en Mojo un error es un **valor de retorno alternativo**: no hay desarmado costoso de la pila, y el compilador exige que una función que llama a otra con `raises` la trate o declare `raises` ella también.

## Usar bibliotecas de Python

Mojo puede importar módulos de Python y usarlos a través del intérprete CPython.

```mojo
from std.python import Python

def main() raises:
    var np = Python.import_module("numpy")
    var arreglo = np.array(Python.list(1, 2, 3))
    print(arreglo.mean())
```

Los valores que vienen de Python tienen tipo `PythonObject` y se comportan de forma dinámica: ese código corre a la velocidad de Python. La ganancia aparece al reescribir en Mojo los bucles críticos. También funciona al revés: se puede compilar un módulo Mojo y llamarlo desde Python.

## Diferencias con Python

| Python | Mojo |
|---|---|
| código en el nivel superior | todo dentro de `def main()` |
| `x = 1` crea la variable | `var x = 1` |
| `class` | `struct` (estático) |
| tipos opcionales, no verificados | tipos obligatorios en las firmas |
| enteros de precisión arbitraria | enteros de ancho fijo |
| excepciones con jerarquía de clases | `raises`, un solo `except` por `try` |
| objetos compartidos por referencia | semántica de valor, con *ownership* |

> [!NOTE]
> ¿Compila este código?
>
> ```mojo
> def duplicar(x: Int):
>     x = x * 2
> ```
>
> No. Sin convención declarada, `x` es una referencia **inmutable**, así que no se le puede asignar. Hay dos arreglos, con significados distintos: `mut x: Int` modifica la variable de quien llama; `var x: Int` le da a la función su propia copia, y el cambio no se ve afuera.

> [!TIP]
> Mojo no es «Python más rápido» sin cambios: es un lenguaje de sistemas con la apariencia de Python. La velocidad viene de los tipos estáticos, el control de la memoria y el paralelismo.
