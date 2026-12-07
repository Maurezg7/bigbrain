+++
title = "Zig: comptime y genéricos"
summary = "Ejecución en tiempo de compilación: parámetros comptime, tipos como valores, funciones que devuelven tipos, reflexión con @typeInfo, anytype e inline for."
branch = "Zig"
order = 3
level = "Avanzado"
tags = ["Zig", "comptime", "genéricos", "metaprogramación", "reflexión"]
+++

## Una sola idea en lugar de varias

Otros lenguajes tienen mecanismos separados para genéricos, macros, constantes calculadas y compilación condicional. Zig los reemplaza por uno: **ejecutar código Zig común durante la compilación**, con la palabra `comptime`.

| Necesidad | C y C++ | Rust | Zig |
|---|---|---|---|
| Genéricos | plantillas | genéricos con *traits* | funciones con parámetros `comptime T: type` |
| Constantes calculadas | `constexpr` | `const fn` | cualquier función, evaluada en `comptime` |
| Generar código | preprocesador | macros | `comptime`, `inline for`, `@typeInfo` |
| Compilación condicional | `#ifdef` | `#[cfg]` | un `if` común sobre un valor conocido al compilar |

## Valores conocidos al compilar

Una expresión `comptime` se evalúa en la compilación y su resultado queda incrustado en el programa.

```zig
fn factorial(n: u64) u64 {
    return if (n <= 1) 1 else n * factorial(n - 1);
}

const f10 = comptime factorial(10);        // 3628800, calculado al compilar

const tabla = blk: {                       // tabla precalculada
    var t: [256]u8 = undefined;
    for (&t, 0..) |*celda, i| {
        celda.* = @popCount(@as(u8, @intCast(i)));
    }
    break :blk t;
};
```

La función `factorial` es una función normal: sirve en ejecución y en compilación. No hay un sublenguaje aparte.

En `comptime` no se puede hacer entrada y salida ni llamar a código externo: el resultado depende solo del código fuente, de modo que la compilación es reproducible.

## Los tipos son valores

En `comptime`, un tipo es un valor de tipo `type`: se puede guardar en una constante, pasar como argumento y devolver.

```zig
fn maximo(comptime T: type, a: T, b: T) T {
    return if (a > b) a else b;
}

const m = maximo(i32, 3, 9);
const x = maximo(f64, 2.5, 1.0);
```

Para cada `T` distinto el compilador genera una versión especializada (**monomorfización**), sin costo en ejecución.

## Estructuras genéricas

Un tipo genérico es una **función que devuelve un tipo**:

```zig
fn Pila(comptime T: type) type {
    return struct {
        items: std.ArrayList(T) = .empty,

        const Self = @This();

        pub fn apilar(self: *Self, gpa: std.mem.Allocator, valor: T) !void {
            try self.items.append(gpa, valor);
        }

        pub fn desapilar(self: *Self) ?T {
            return self.items.pop();
        }

        pub fn deinit(self: *Self, gpa: std.mem.Allocator) void {
            self.items.deinit(gpa);
        }
    };
}

var pila: Pila(i32) = .{};
```

Así están hechas `std.ArrayList(T)` y `std.AutoHashMap(K, V)`. Por convención, las funciones que devuelven tipos se nombran con mayúscula inicial. `@This()` devuelve el tipo que se está definiendo.

Los parámetros `comptime` no tienen que ser tipos:

```zig
fn Vector(comptime n: usize, comptime T: type) type {
    return struct {
        datos: [n]T,

        pub fn punto(a: @This(), b: @This()) T {
            var suma: T = 0;
            for (a.datos, b.datos) |x, y| suma += x * y;
            return suma;
        }
    };
}

const Vec3 = Vector(3, f32);
```

## anytype

`anytype` hace que el tipo del parámetro se deduzca en cada llamada. Es *duck typing* resuelto al compilar: si el valor no soporta lo que la función hace, el error aparece en la compilación.

```zig
fn imprimirDoble(x: anytype) void {
    std.debug.print("{any}\n", .{x * 2});
}

imprimirDoble(21);        // entero
imprimirDoble(1.5);       // flotante
```

Con `@TypeOf(x)` se obtiene el tipo deducido.

> [!WARNING]
> Zig no tiene *traits* ni interfaces declaradas: una función con `anytype` no dice en su firma qué exige del argumento. Hay que documentarlo o verificarlo a mano con `@typeInfo` y `@compileError`.

## Reflexión

`@typeInfo(T)` devuelve una descripción del tipo como dato común, sobre la que se puede hacer `switch`.

```zig
fn esEntero(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .int, .comptime_int => true,
        else => false,
    };
}

fn imprimirCampos(valor: anytype) void {
    const T = @TypeOf(valor);
    inline for (std.meta.fields(T)) |campo| {
        std.debug.print("{s} = {any}\n", .{ campo.name, @field(valor, campo.name) });
    }
}

const Alumno = struct { legajo: u32, promedio: f32 };
imprimirCampos(Alumno{ .legajo = 1234, .promedio = 8.5 });
```

| *Builtin* | Función |
|---|---|
| `@TypeOf(x)` | tipo de una expresión |
| `@typeInfo(T)` | descripción del tipo |
| `@typeName(T)` | nombre como texto |
| `@field(v, "nombre")` | acceso a un campo por nombre |
| `@hasField(T, "n")`, `@hasDecl(T, "n")` | consulta de existencia |
| `@sizeOf(T)`, `@alignOf(T)` | tamaño y alineación |
| `@compileError("msg")` | detener la compilación con un mensaje |
| `@compileLog(x)` | imprimir un valor durante la compilación |

Así se implementan, sin macros, el serializador JSON de la biblioteca estándar y `std.debug.print`: recorren los campos del tipo en la compilación y generan código directo.

## inline for e inline while

Un `inline for` se **desenrolla** al compilar: cada iteración se convierte en código propio, y la variable del bucle es conocida en compilación. Es lo que permite recorrer una tupla con elementos de tipos distintos.

```zig
fn sumarTodo(args: anytype) f64 {
    var total: f64 = 0;
    inline for (args) |a| {
        total += switch (@typeInfo(@TypeOf(a))) {
            .int, .comptime_int => @floatFromInt(a),
            .float, .comptime_float => a,
            else => @compileError("tipo no numérico"),
        };
    }
    return total;
}

const s = sumarTodo(.{ 1, 2.5, @as(u8, 3) });     // 6.5
```

## Verificar en compilación

```zig
fn Matriz(comptime filas: usize, comptime cols: usize) type {
    if (filas == 0 or cols == 0) {
        @compileError("la matriz no puede tener dimensión cero");
    }
    return struct { datos: [filas][cols]f64 };
}

comptime {
    std.debug.assert(@sizeOf(Cabecera) == 16);     // falla la compilación si no se cumple
}
```

El formato de `print` también se revisa así: pasar menos argumentos que marcadores `{}` es un error de compilación, no una falla en ejecución.

## Compilación condicional

No hay preprocesador. Se usa un `if` sobre un valor conocido al compilar; la rama no tomada **no se compila**.

```zig
const builtin = @import("builtin");

const separador = if (builtin.os.tag == .windows) '\\' else '/';

fn registrar(msg: []const u8) void {
    if (builtin.mode == .debug) {
        std.debug.print("[debug] {s}\n", .{msg});
    }
}
```

## Límites

- El código `comptime` no hace entrada y salida.
- Hay un tope de pasos de evaluación para evitar bucles infinitos; se ajusta con `@setEvalBranchQuota`.
- Los mensajes de error de código genérico pueden ser largos, porque aparecen en la instanciación.
- Abusar de `comptime` alarga la compilación y dificulta la lectura.

> [!NOTE]
> Se quiere una función `cuadrado` que acepte cualquier tipo numérico y devuelva el mismo tipo. Dos formas:
>
> ```zig
> fn cuadrado(comptime T: type, x: T) T { return x * x; }
> fn cuadrado2(x: anytype) @TypeOf(x) { return x * x; }
> ```
>
> La primera se llama `cuadrado(f32, 1.5)` y declara el tipo de forma explícita. La segunda se llama `cuadrado2(1.5)` y lo deduce; su tipo de retorno se calcula con `@TypeOf(x)`. Ambas generan el mismo código. Se prefiere la primera cuando el tipo no se puede deducir del argumento, y la segunda cuando sí.

> [!TIP]
> Pensá `comptime` como un intérprete de Zig dentro del compilador. Lo que en otros lenguajes exige aprender plantillas o macros, acá es una función común que se ejecuta antes.
