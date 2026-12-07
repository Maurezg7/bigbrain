+++
title = "Zig: fundamentos"
summary = "El lenguaje Zig desde cero: herramientas, variables, tipos, opcionales, uniones de error con try y catch, defer, structs, enums, uniones y pruebas."
branch = "Zig"
order = 1
level = "Intermedio"
tags = ["Zig", "lenguajes de sistemas", "errores", "opcionales", "sintaxis"]
+++

## Qué es Zig

**Zig** es un lenguaje de sistemas creado por Andrew Kelley en 2016, pensado como sucesor moderno de C. Su lema resume el diseño: *sin flujo de control oculto, sin asignaciones de memoria ocultas, sin preprocesador ni macros*.

| Rasgo | C | Rust | Zig |
|---|---|---|---|
| Memoria | manual | ownership verificado al compilar | manual, con *allocators* explícitos |
| Seguridad | ninguna | garantizada por el compilador | verificaciones en ejecución en modos seguros |
| Errores | códigos de retorno | `Result<T, E>` | uniones de error `!T` |
| Metaprogramación | preprocesador | macros y genéricos | `comptime`: el mismo lenguaje, en compilación |
| Interoperabilidad con C | — | mediante FFI | directa: compila y enlaza C |

> [!WARNING]
> Zig todavía no llegó a la versión 1.0 y **cambia entre versiones**, sobre todo la biblioteca estándar. Los ejemplos siguen la serie 0.17; si usás otra versión, consultá su referencia en `ziglang.org/documentation`.

## Herramientas

Zig se distribuye como un único ejecutable que incluye compilador, sistema de construcción, gestor de paquetes, formateador y un compilador de C y C++.

```bash
zig init                  # crea un proyecto con build.zig
zig build run             # construye y ejecuta
zig build test            # corre las pruebas
zig run hola.zig          # compila y ejecuta un archivo suelto
zig test hola.zig         # corre los bloques test de un archivo
zig fmt src/              # formatea
```

```zig
const std = @import("std");

pub fn main() void {
    std.debug.print("Hola, {s}!\n", .{"BigBrain"});
}
```

`@import` es una función incorporada (*builtin*): todas empiezan con `@`. El segundo argumento de `print` es una tupla anónima `.{ … }` con los valores a insertar.

## Variables

```zig
const pi: f64 = 3.14159;     // inmutable
var contador: u32 = 0;       // mutable
contador += 1;

const x = 42;                // tipo inferido: comptime_int
var y: i32 = undefined;      // sin inicializar, de forma explícita
```

- Se prefiere `const`; una `var` que nunca se modifica es **error de compilación**.
- Una variable local sin usar también es error. Para descartar un valor: `_ = valor;`.
- No hay conversiones implícitas que pierdan información.

## Tipos

| Grupo | Tipos |
|---|---|
| Enteros | `i8`, `u8`, `i16`, `u16`, `i32`, `u32`, `i64`, `u64`, `i128`, `u128`, `isize`, `usize`, y de **cualquier ancho**: `u3`, `i7`, `u24` |
| Flotantes | `f16`, `f32`, `f64`, `f80`, `f128` |
| Otros | `bool`, `void`, `noreturn`, `type`, `anyerror` |
| Compatibles con C | `c_int`, `c_long`, `c_char` |

El desbordamiento de enteros es **comportamiento ilegal detectado** en los modos seguros (el programa aborta con un mensaje). Para aritmética que da la vuelta o satura hay operadores explícitos:

| Operador | Comportamiento |
|---|---|
| `+` | aborta si desborda (en modos seguros) |
| `+%` | da la vuelta (*wrapping*) |
| `+\|` | satura en el máximo o el mínimo |

Las conversiones se hacen con *builtins*: `@intCast`, `@floatFromInt`, `@intFromFloat`, `@truncate`, `@as(T, valor)`.

## Arreglos, slices y cadenas

```zig
const a = [5]u8{ 1, 2, 3, 4, 5 };       // arreglo: tamaño en el tipo
const b = [_]u8{ 1, 2, 3 };             // tamaño inferido
const s: []const u8 = a[1..4];          // slice: puntero + longitud
const texto = "hola";                   // *const [4:0]u8, se convierte a []const u8

for (a, 0..) |valor, i| {
    std.debug.print("{d}: {d}\n", .{ i, valor });
}
```

No existe un tipo cadena: un texto es un `[]const u8` con bytes en UTF-8. Acceder fuera de rango aborta en los modos seguros.

| Tipo | Significado |
|---|---|
| `*T` | puntero a un solo elemento |
| `[*]T` | puntero a muchos, sin longitud (como en C) |
| `[]T` | *slice*: puntero y longitud |
| `[N:0]T`, `[:0]T` | terminado en un centinela (acá, cero) |
| `?*T` | puntero opcional; los punteros comunes nunca son nulos |

## Control de flujo

```zig
const nota: u8 = 7;
const estado = if (nota >= 4) "aprobado" else "desaprobado";   // if es expresión

var i: usize = 0;
while (i < 10) : (i += 1) {
    if (i == 3) continue;
}

for (0..5) |n| { _ = n; }               // rango

const tipo = switch (nota) {
    0...3 => "insuficiente",
    4, 5 => "regular",
    6...9 => "bueno",
    10 => "sobresaliente",
    else => unreachable,
};
```

`switch` debe ser **exhaustivo**: cubrir todos los casos o tener `else`.

## Opcionales

Un valor que puede faltar tiene tipo `?T`. No hay punteros nulos sueltos: el compilador obliga a tratar el caso `null`.

```zig
fn buscar(lista: []const i32, x: i32) ?usize {
    for (lista, 0..) |v, i| {
        if (v == x) return i;
    }
    return null;
}

const pos = buscar(&.{ 4, 8, 15 }, 8) orelse 0;      // valor por defecto

if (buscar(&.{ 4, 8, 15 }, 8)) |i| {                 // desempaqueta
    std.debug.print("en {d}\n", .{i});
} else {
    std.debug.print("no está\n", .{});
}
```

## Errores

Los errores son **valores**: un conjunto de errores es como un enum, y una función que puede fallar devuelve una **unión de error** `ConjuntoDeErrores!T`.

```zig
const ErrorDivision = error{DivisionPorCero};

fn dividir(a: f64, b: f64) ErrorDivision!f64 {
    if (b == 0) return error.DivisionPorCero;
    return a / b;
}

fn calcular() !f64 {                     // conjunto de errores inferido
    const q = try dividir(10, 2);        // try: si es error, lo devuelve
    return q * 2;
}

const r = dividir(1, 0) catch 0;         // valor por defecto

const r2 = dividir(1, 0) catch |err| switch (err) {
    error.DivisionPorCero => 0,
};
```

| Construcción | Efecto |
|---|---|
| `try x` | equivale a `x catch \|e\| return e` |
| `x catch valor` | valor de reemplazo |
| `x catch \|e\| { … }` | manejar el error |
| `if (x) \|v\| { … } else \|e\| { … }` | ambos caminos |
| `x catch unreachable` | afirmar que no puede fallar |

Un error no se puede ignorar por descuido: descartar una unión de error sin tratarla no compila.

### defer y errdefer

```zig
const archivo = try abrir("datos.txt");
defer archivo.close();                   // corre al salir del bloque

const buf = try allocator.alloc(u8, 1024);
errdefer allocator.free(buf);            // corre solo si la función sale con error
```

`errdefer` resuelve la limpieza parcial: libera lo ya reservado cuando un paso posterior falla.

## Structs, enums y uniones

```zig
const Punto = struct {
    x: f64,
    y: f64 = 0,                          // valor por defecto

    pub fn norma(self: Punto) f64 {
        return @sqrt(self.x * self.x + self.y * self.y);
    }

    pub fn escalar(self: *Punto, k: f64) void {
        self.x *= k;
        self.y *= k;
    }
};

var p: Punto = .{ .x = 3, .y = 4 };
p.escalar(2);

const Color = enum { rojo, verde, azul };

const Figura = union(enum) {             // unión etiquetada
    circulo: f64,
    rectangulo: struct { ancho: f64, alto: f64 },

    fn area(self: Figura) f64 {
        return switch (self) {
            .circulo => |r| std.math.pi * r * r,
            .rectangulo => |q| q.ancho * q.alto,
        };
    }
};
```

No hay clases ni herencia. Un método es una función dentro del struct cuyo primer parámetro es el propio tipo. Un archivo `.zig` es, en sí mismo, un struct.

## Pruebas

Las pruebas se escriben junto al código, en bloques `test`:

```zig
fn sumar(a: i32, b: i32) i32 {
    return a + b;
}

test "sumar dos enteros" {
    try std.testing.expectEqual(5, sumar(2, 3));
}
```

`zig test archivo.zig` las ejecuta. `std.testing.allocator` detecta **fugas de memoria** en las pruebas.

## Modos de compilación

| Modo | `-Doptimize=` | Optimización | Verificaciones de seguridad |
|---|---|---|---|
| Debug (por defecto) | `debug` | no | sí |
| Seguro | `safe` | sí | sí |
| Rápido | `fast` | sí | no |
| Chico | `small` | por tamaño | no |

En versiones anteriores estos modos se llamaban `Debug`, `ReleaseSafe`, `ReleaseFast` y `ReleaseSmall`, nombres que todavía aparecen en mucha documentación.

> [!NOTE]
> ¿Qué pasa con `var x: u8 = 255; x += 1;`?
>
> - En los modos **debug** y **seguro**: el programa aborta con `integer overflow`.
> - En el modo **rápido**: es comportamiento ilegal no detectado.
> - Si se quería dar la vuelta, se escribe `x +%= 1;` y el resultado es `0` en todos los modos.
>
> Zig hace explícita la intención en lugar de elegir un comportamiento silencioso.

> [!TIP]
> Al leer código Zig, lo que ves es lo que se ejecuta: no hay sobrecarga de operadores, ni excepciones, ni destructores implícitos. Si no parece una llamada a función, no lo es.
