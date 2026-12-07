+++
title = "Goose: fundamentos"
summary = "Qué es Goose, el lenguaje de sistemas sin heap ni recolector de basura: cómo se compila, variables, funciones, control de flujo y reglas de aritmética."
branch = "Goose"
order = 1
level = "Intermedio"
tags = ["Goose", "lenguajes de sistemas", "sintaxis", "guard", "defer"]
+++

## Qué es Goose

**Goose** es un lenguaje de sistemas con seguridad de memoria creado por Wouter van Oortmerssen (autor también de FlatBuffers y Lobster). Su sintaxis recuerda a C y a Rust, pero cambia una pieza central: **no existe el heap**. No hay `malloc`, ni recolector de basura, ni conteo de referencias, ni destructores, ni anotaciones de tiempo de vida. Todo valor dinámico vive en unas pocas *pilas de datos* que el compilador administra solo.

| Característica | C++ | Rust | Goose |
|---|---|---|---|
| Memoria dinámica | heap manual / RAII | heap con ownership | pilas de datos, sin heap |
| Seguridad de memoria | no garantizada | sí, con lifetimes y `unsafe` | sí, sin anotaciones ni `unsafe` |
| Liberar una estructura | recorre y destruye | recorre y destruye | mueve un puntero |
| Polimorfismo dinámico | herencia, `virtual` | traits, `dyn` | solo enums (ADT) |
| Compilación | por unidades | por crates | programa completo |

> [!WARNING]
> Goose es un lenguaje nuevo y en evolución: la sintaxis y la biblioteca pueden cambiar. Tomá esta lección como una introducción a sus ideas y verificá los detalles en la documentación oficial (`aardappel.github.io/goose`).

## Compilar y ejecutar

Goose traduce el programa completo a C y lo compila con el compilador de C disponible. También trae TinyCC incorporado, así que puede ejecutar un archivo directamente sin instalar nada más.

```bash
goose hola.goose                  # compila en memoria y ejecuta
goose build hola.goose && ./hola  # genera un ejecutable
goose -o hola.c hola.goose        # solo emite el C
```

```goose
fn main() {
    print("hola, goose");
    print("respuesta=", 42, " razon=", 0.75, " si=", 3 > 2);
}
```

`print` acepta cualquier cantidad de argumentos de cualquier tipo y los escribe en una sola línea; no hay cadenas de formato. Los arreglos se imprimen como `[1, 2, 3]` y las estructuras como `Point { 1, 2 }`.

## Variables y estructuras

`let` crea un enlace que no se puede reasignar; `var` permite reasignar. Para que el contenido sea de solo lectura se usa `const`. El tipo va después del nombre y casi siempre se infiere.

```goose
let respuesta = 42;
var cuenta: i32 = 0;
cuenta += 1;
cuenta++;                 // es una sentencia, no una expresión

struct Unidad { tipo: i32, vida: i32 = 100, x: f32, y: f32, nombre: u8[] }

let explorador = Unidad { tipo: 2, x: 1.5, .. };   // vida 100, y 0, nombre ""
var seleccionada: Unidad;                          // todos los valores por defecto
```

Un literal que termina en `..` puede omitir campos: los que no declaran valor por defecto toman el de su tipo (cero, arreglo vacío o nulo).

## Funciones

Las funciones son libres: no hay métodos ni bloques `impl`. Sin embargo, `x.f(a)` es otra forma de escribir `f(x, a)`, así que la sintaxis de método está disponible cuando se lee mejor.

```goose
fn total(xs: i64[:]) -> i64 {
    var t = 0;
    for x in xs { t += x; }
    return t;
}

fn limitar(x: i64, min: i64 = 0, max: i64 = 100) -> i64 {
    if x < min { min } else if x > max { max } else { x }
}

print(limitar(250), " ", limitar(-5, -10));   // 100 -5
```

No existe el tipo tupla. Devolver varios valores es una convención de llamada, y por costumbre un `bool` final indica si los demás valores son válidos:

```goose
fn dividir(a: i64, b: i64) -> i64, bool {
    if b == 0 { return 0, false; }
    return a / b, true;
}

let q, ok = dividir(7, 2);
```

## Control de flujo

`if`, `match`, `block` y `{ }` son **expresiones**: el valor de un bloque es su última expresión. Por eso no hay operador ternario.

```goose
let estado = if vida > 50 { "sano" } else { "herido" };
let nivel  = match vida { 0 => "muerto", 1..50 => "bajo", _ => "bien" };
```

Los bucles son `for`, `while` y `loop`:

```goose
for i in 3 { }              // 0, 1, 2
for i in 10..13 { }         // 10, 11, 12
for x in xs { }             // copia cada elemento
for &x in xs { x *= 2; }    // por referencia: permite modificar
for x, i in xs { }          // con el índice
```

### `guard`, `block` y `defer`

`guard c;` ejecuta el resto del bloque solo si `c` se cumple; `guard c else { … }` ejecuta el `else` en caso contrario. `block` le da un destino a `break` sin necesidad de un bucle.

```goose
let veredicto = block {
    guard p.vivo else { break "ausente"; }
    guard p.vida > 0 else { break "muerto"; }
    "en pie"
};
```

`defer` ejecuta una sentencia cuando termina el bloque que la contiene, sea cual sea la salida (fin del bloque, `break`, `continue` o `return`). Así la limpieza queda escrita junto a lo que limpia.

```goose
guard gfx::open("demo", 640, 480, 0) else { return; }
defer gfx::close();     // corre en todas las salidas a partir de acá
```

## Reglas de aritmética

Goose es estricto con los anchos de los enteros. Tres reglas lo distinguen de C:

| Regla | Consecuencia |
|---|---|
| La operación se hace al ancho de los operandos | `u8 + u8` es una suma de 8 bits |
| Solo se ensancha de forma implícita | Para achicar hace falta `as` (verificado en depuración) o `as!` (sin verificar) |
| Mezclar signos es error | `u32 + i32` no compila: hay que decir cuál se quiere |
| `%` es euclídeo | El resultado está en $[0, \lvert b \rvert)$ y nunca es negativo |
| `/` trunca hacia cero | `-7 / 3` vale `-2` |
| Sin signo desborda dando la vuelta | Con signo aborta en depuración y da la vuelta en *release* |

> [!NOTE]
> ¿Qué imprime `print(-7 % 3, " ", 7 % -3);`?
>
> Con resto euclídeo se busca $r$ con $0 \le r < \lvert b \rvert$ tal que $a = q\,b + r$.
>
> - $-7 = (-3)\cdot 3 + 2$, así que `-7 % 3` vale `2`.
> - $7 = (-2)\cdot(-3) + 1$, así que `7 % -3` vale `1`.
>
> Imprime `2 1`. En C el primer resultado sería `-1`.

> [!TIP]
> Como `x % n` nunca es negativo, siempre es un índice válido en un arreglo de longitud `n`, y el compilador puede eliminar la verificación de límites.

## Qué sigue

La sintaxis es lo de menos: lo distintivo de Goose es **dónde viven los valores**. El tema siguiente explica las pilas de datos y la familia de arreglos, que reemplazan al heap.
