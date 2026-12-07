+++
title = "Mojo: ownership, traits y metaprogramación"
summary = "El modelo de propiedad de Mojo y sus convenciones de argumento, ciclo de vida de los valores, traits, funciones parametrizadas y código evaluado al compilar."
branch = "Mojo"
order = 2
level = "Avanzado"
tags = ["Mojo", "ownership", "traits", "genéricos", "comptime"]
+++

## El modelo de propiedad

Mojo no tiene recolector de basura. Administra la memoria con **propiedad** (*ownership*), una idea emparentada con la de Rust:

1. Cada valor tiene **un solo dueño** a la vez.
2. Cuando termina la vida del dueño, Mojo **destruye** el valor.
3. Si hay referencias vivas a un valor, la vida del dueño se extiende.

Una variable es dueña de su valor; un struct es dueño de sus campos. Una **referencia** permite acceder a un valor que pertenece a otro, con acceso mutable o inmutable.

> [!IMPORTANT]
> Mojo destruye un valor **apenas deja de usarse**, no al final del bloque. Los recursos se liberan lo antes posible.

## Convenciones de argumento

Cómo recibe sus argumentos una función se declara con una palabra antes del nombre:

| Convención | La función recibe | Quien llama |
|---|---|---|
| (ninguna) | una referencia **inmutable** | conserva el valor; no se copia |
| `mut` | una referencia **mutable** | ve los cambios |
| `var` | la **propiedad** del valor | lo transfiere con `^` o se le pasa una copia |
| `ref` | una referencia cuya mutabilidad sigue a la del valor | uso avanzado |
| `out` | un valor sin inicializar que la función debe inicializar | inicializadores y resultados con nombre |
| `deinit` | un valor que queda destruido al terminar | destructores y funciones que consumen |

```mojo
def mostrar(lista: List[Int]):          # solo lectura, sin copia
    print(len(lista))

def agregar(mut lista: List[Int]):      # modifica el original
    lista.append(5)

def consumir(var lista: List[Int]):     # la función es dueña
    lista.append(99)

def main():
    var datos: List[Int] = [1, 2, 3, 4]
    mostrar(datos)
    agregar(datos)
    consumir(datos^)                    # transfiere la propiedad
    # print(len(datos))                 # error: datos ya no es válido
```

El sufijo **`^`** es el operador de transferencia: termina la vida de la variable y entrega el valor sin copiarlo.

### Comparación con Rust y C++

| | C++ | Rust | Mojo |
|---|---|---|---|
| Pasar sin copiar, solo lectura | `const T&` | `&T`, con `&` al llamar | por defecto, sin marca al llamar |
| Pasar para modificar | `T&` | `&mut T` | `mut` |
| Entregar la propiedad | `std::move` | por defecto | `var` con `^` |
| Verificación de vidas | no | sí | sí |

En Rust mover es lo predeterminado y prestar se marca; en Mojo es al revés: prestar de solo lectura es lo predeterminado y transferir se marca con `^`.

### Exclusividad

Si una función recibe una referencia mutable a un valor, no puede recibir a la vez otra referencia al mismo valor. El compilador lo rechaza:

```mojo
def sumar_en(mut destino: List[Int], origen: List[Int]):
    for x in origen:
        destino.append(x)

def main():
    var a: List[Int] = [1, 2]
    # sumar_en(a, a)     # error: a se pasaría como mutable e inmutable a la vez
```

## Ciclo de vida

Un struct controla cómo se crea, copia, mueve y destruye mediante métodos especiales. Para tipos simples no hace falta escribirlos: se generan a partir de los *traits* declarados.

| Capacidad | Cómo se obtiene |
|---|---|
| Crear | `__init__(out self, …)` o `@fieldwise_init` |
| Copiar de forma explícita | *trait* `Copyable` |
| Copiar de forma implícita | *trait* `ImplicitlyCopyable` (tipos chicos y baratos) |
| Mover | *trait* `Movable` |
| Destruir | `__del__(deinit self)` |

```mojo
struct Bufer(Movable):
    var datos: List[UInt8]

    def __init__(out self, n: Int):
        self.datos = List[UInt8](capacity=n)

    def __del__(deinit self):
        print("búfer liberado")
```

Un tipo que no declara `Copyable` **no se puede copiar**: solo prestar o transferir. Es la forma de modelar recursos únicos, como un archivo abierto.

## Traits

Un ***trait*** es un conjunto de requisitos (métodos, sobre todo) que un struct declara cumplir. Permite escribir funciones que aceptan cualquier tipo que los cumpla.

```mojo
trait Figura:
    def area(self) -> Float64: ...

@fieldwise_init
struct Circulo(Figura):
    var radio: Float64

    def area(self) -> Float64:
        return 3.14159 * self.radio * self.radio

@fieldwise_init
struct Rectangulo(Figura):
    var ancho: Float64
    var alto: Float64

    def area(self) -> Float64:
        return self.ancho * self.alto

def describir[T: Figura](f: T):
    print("área:", f.area())

def main():
    describir(Circulo(2.0))
    describir(Rectangulo(3.0, 4.0))
```

Los tres puntos (`...`) indican un método sin implementación. La conformidad es **explícita**: el struct nombra el *trait* entre paréntesis.

*Traits* frecuentes de la biblioteca estándar:

| *Trait* | Permite |
|---|---|
| `Copyable`, `Movable` | copiar y mover |
| `Writable` | convertir a texto e imprimir |
| `Equatable`, `Comparable` | `==` y `<` |
| `Hashable` | usar como clave de `Dict` |
| `Sized` | `len()` |
| `Intable`, `Floatable` | conversión con `Int()` y `Float64()` |

## Parámetros de compilación

En Mojo, un **parámetro** va entre corchetes y es un valor conocido **al compilar**; un **argumento** va entre paréntesis y es un valor de ejecución.

```mojo
def repetir[cantidad: Int](mensaje: String):
    comptime for i in range(cantidad):      # el bucle se desenrolla al compilar
        print(mensaje)

def mayor[T: Comparable & Copyable](a: T, b: T) -> T:
    return a.copy() if a > b else b.copy()

def main():
    repetir[3]("hola")
    print(mayor(3, 7))
```

`describir[T: Figura]` del ejemplo anterior es una función **parametrizada** por un tipo. Para cada tipo distinto, el compilador genera una versión especializada, sin costo en ejecución.

Los structs también se parametrizan:

```mojo
struct Matriz[filas: Int, columnas: Int]:
    var datos: List[Float64]

    def __init__(out self):
        self.datos = List[Float64](capacity=filas * columnas)

    def producto[k: Int](self, otra: Matriz[columnas, k]) -> Matriz[filas, k]:
        return Matriz[filas, k]()
```

Con las dimensiones en el tipo, multiplicar matrices de tamaños incompatibles es un **error de compilación**. Así están definidos `List[T]`, `Dict[K, V]` y `SIMD[tipo, tamaño]`.

`comptime` marca una sentencia o expresión que debe evaluarse al compilar: sirve para constantes calculadas, bucles desenrollados y ramas que dependen de la plataforma.

## Semántica de valor

Mojo apunta a que los tipos se comporten como **valores**: asignar o pasar algo no crea un alias sorpresivo.

```mojo
def main():
    var a: List[Int] = [1, 2, 3]
    var b = a.copy()        # copia explícita
    b.append(4)
    print(len(a), len(b))   # 3 4
```

En Python, `b = a` haría que ambos nombres apunten a la misma lista. En Mojo, los tipos costosos de copiar exigen `.copy()` explícito, y los baratos (como `Int`) se copian solos.

> [!NOTE]
> Una función debe guardar una lista dentro de un struct. ¿Qué convención usa para el argumento?
>
> ```mojo
> struct Curso:
>     var alumnos: List[String]
>
>     def __init__(out self, var alumnos: List[String]):
>         self.alumnos = alumnos^
> ```
>
> Usa `var`, porque el struct pasa a ser **dueño** de la lista. Quien llama elige: `Curso(lista^)` transfiere sin copiar y deja `lista` inutilizable; `Curso(lista.copy())` conserva la original. Con la convención por defecto no compilaría, porque no se puede guardar una referencia prestada como si fuera propia.

> [!TIP]
> Regla práctica: sin marca para leer, `mut` para modificar lo ajeno, `var` para quedarse con el valor. Y `^` al llamar cuando ya no vas a usar la variable.
