+++
title = "Zig: memoria y allocators"
summary = "Gestión manual de memoria en Zig: la interfaz Allocator, los allocators de la biblioteca estándar, arenas, colecciones, detección de fugas y errores típicos."
branch = "Zig"
order = 2
level = "Avanzado"
tags = ["Zig", "memoria", "allocator", "arena", "punteros"]
+++

## Sin asignaciones ocultas

En Zig no hay recolector de basura ni un `malloc` global implícito. Toda función que necesita memoria dinámica recibe un **allocator** como parámetro. Mirando la firma se sabe si una función asigna memoria.

```zig
fn duplicar(gpa: std.mem.Allocator, texto: []const u8) ![]u8 {
    const copia = try gpa.alloc(u8, texto.len * 2);
    @memcpy(copia[0..texto.len], texto);
    @memcpy(copia[texto.len..], texto);
    return copia;                          // quien llama debe liberarla
}
```

Asignar puede fallar (`error.OutOfMemory`), y ese error se trata como cualquier otro, con `try`.

## Dónde viven los datos

| Lugar | Qué contiene | Vida |
|---|---|---|
| Datos estáticos | constantes, literales de cadena, variables globales | todo el programa |
| Pila | variables locales | hasta que retorna la función |
| *Heap* | lo que se pide a un allocator | hasta que se libera |

> [!WARNING]
> Devolver un puntero o un *slice* a una variable local es un error clásico: la memoria deja de ser válida cuando la función retorna.
>
> ```zig
> fn malo() []u8 {
>     var buf: [16]u8 = undefined;
>     return &buf;            // puntero colgante
> }
> ```

## La interfaz Allocator

`std.mem.Allocator` es una interfaz con cuatro operaciones básicas:

| Operación | Función | Se libera con |
|---|---|---|
| Un valor | `try gpa.create(T)` devuelve `*T` | `gpa.destroy(p)` |
| Un slice | `try gpa.alloc(T, n)` devuelve `[]T` | `gpa.free(s)` |
| Cambiar tamaño | `try gpa.realloc(s, n)` | `gpa.free` |
| Copiar | `try gpa.dupe(u8, texto)` | `gpa.free` |

El patrón habitual es poner el `defer` inmediatamente después de asignar:

```zig
const buf = try gpa.alloc(u8, 4096);
defer gpa.free(buf);
```

## Los allocators estándar

| Allocator | Característica | Uso |
|---|---|---|
| `std.heap.DebugAllocator` | detecta fugas, doble liberación y uso tras liberar | desarrollo y modo Debug |
| `std.heap.smp_allocator` | general, rápido, para varios hilos | modos Release |
| `std.heap.ArenaAllocator` | libera todo junto al final | trabajo por lotes, un pedido, un cuadro |
| `std.heap.FixedBufferAllocator` | reparte un búfer fijo, sin *heap* | embebidos, tamaño máximo conocido |
| `std.heap.page_allocator` | pide páginas al sistema | base de otros allocators |
| `std.heap.c_allocator` | usa `malloc` de C | cuando se enlaza libc |
| `std.testing.allocator` | falla la prueba si hay fugas | pruebas |

En las versiones recientes, `main` puede recibir un allocator ya preparado por el *runtime*:

```zig
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;                     // allocator de uso general

    var lista: std.ArrayList(u32) = .empty;
    defer lista.deinit(gpa);

    try lista.append(gpa, 10);
    try lista.append(gpa, 20);

    std.debug.print("{any}\n", .{lista.items});
}
```

## Arenas

Una **arena** asigna avanzando un puntero y nunca libera valores individuales: todo se devuelve junto con `deinit`. Es rápida y elimina la contabilidad de liberar cada cosa.

```zig
var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
defer arena.deinit();                 // libera todo de una vez
const a = arena.allocator();

const nombres = try a.alloc([]const u8, 100);
const texto = try std.fmt.allocPrint(a, "alumno {d}", .{7});
_ = nombres;
_ = texto;
// sin free individuales
```

Casos típicos: un programa de línea de comandos que corre y termina, el manejo de **un pedido** en un servidor (arena por pedido) o **un cuadro** en un videojuego.

## Búfer fijo

Cuando el tamaño máximo se conoce, no hace falta *heap*:

```zig
var memoria: [1024]u8 = undefined;
var fba = std.heap.FixedBufferAllocator.init(&memoria);
const a = fba.allocator();

const datos = try a.alloc(u8, 256);     // sale del arreglo en la pila
_ = datos;
```

Si se pide más de lo que hay, devuelve `error.OutOfMemory`.

## Colecciones

Las colecciones de la biblioteca estándar no guardan el allocator: se les pasa en cada operación que puede asignar.

| Colección | Uso |
|---|---|
| `std.ArrayList(T)` | arreglo dinámico; `.items` es el *slice* con los datos |
| `std.AutoHashMap(K, V)` | tabla *hash* |
| `std.StringHashMap(V)` | tabla *hash* con claves de texto |
| `std.MultiArrayList(T)` | estructura de arreglos (un arreglo por campo), amigable con la caché |
| `std.PriorityQueue(T, …)` | cola de prioridad |

> [!WARNING]
> El *slice* `lista.items` deja de ser válido cuando la lista crece, porque puede realojarse. No guardes punteros a elementos mientras seguís agregando.

## Detectar fugas

El allocator de pruebas reporta toda memoria no liberada:

```zig
test "sin fugas" {
    const gpa = std.testing.allocator;

    var lista: std.ArrayList(u8) = .empty;
    defer lista.deinit(gpa);            // sin esta línea, la prueba falla

    try lista.append(gpa, 1);
    try std.testing.expectEqual(1, lista.items.len);
}
```

Con `std.testing.checkAllAllocationFailures` se puede comprobar además que el código se comporta bien cuando **cada** asignación falla.

## Liberación parcial con errdefer

Cuando una función hace varias asignaciones y una falla, hay que deshacer las anteriores:

```zig
fn crearMatriz(gpa: std.mem.Allocator, filas: usize, cols: usize) ![][]f64 {
    const m = try gpa.alloc([]f64, filas);
    errdefer gpa.free(m);

    var hechas: usize = 0;
    errdefer for (m[0..hechas]) |fila| gpa.free(fila);

    for (m) |*fila| {
        fila.* = try gpa.alloc(f64, cols);
        hechas += 1;
    }
    return m;
}
```

## Errores típicos

| Error | Síntoma | Prevención |
|---|---|---|
| Fuga | la memoria crece sin límite | `defer` junto a cada asignación; arenas |
| Uso tras liberar | datos corruptos o caída | `DebugAllocator` en desarrollo |
| Doble liberación | caída | un solo dueño por asignación |
| Liberar con otro allocator | corrupción | pasar el mismo allocator que asignó |
| Puntero a la pila que escapa | datos basura | devolver por valor o asignar |
| Guardar punteros a `items` y luego crecer | puntero colgante | guardar índices |

## Convenciones

- Una función que **devuelve memoria asignada** lo dice en su documentación, y quien llama es el dueño.
- Un tipo que posee memoria ofrece `init` y `deinit`.
- Una biblioteca **nunca** elige el allocator: lo recibe por parámetro.
- El parámetro suele llamarse `gpa` cuando hay que liberar cada cosa y `arena` cuando no.

> [!NOTE]
> Un servidor atiende pedidos y, en cada uno, arma decenas de cadenas temporales. ¿Qué allocator conviene?
>
> Una **arena por pedido**. Al comenzar se crea la arena, todo el manejo asigna de ahí sin liberar nada, y al terminar un único `deinit` devuelve todo. Es más rápido que liberar cada cadena, y es imposible olvidarse de una. Con `arena.reset(.retain_capacity)` se reutiliza la memoria entre pedidos sin volver a pedirla al sistema.

> [!TIP]
> Elegir el allocator es una decisión de diseño. La pregunta que ordena todo es **cuándo muere este dato**: si muchos datos mueren juntos, van en una arena.
