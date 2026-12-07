+++
title = "Zig: ecosistema, bibliotecas y frameworks"
summary = "Panorama del ecosistema de Zig: servidores web, bucles de eventos, gráficos y videojuegos, sistemas embebidos, WebAssembly y cómo elegir y fijar dependencias."
branch = "Frameworks de Zig y Mojo"
order = 1
level = "Intermedio"
tags = ["Zig", "frameworks", "web", "videojuegos", "embebidos"]
+++

## Un ecosistema joven

Zig no llegó a la versión 1.0, y eso marca a su ecosistema: hay pocas bibliotecas «oficiales», no existe un registro central de paquetes y muchas bibliotecas siguen una versión concreta del compilador. A cambio, **todo el ecosistema de C** está disponible sin capa intermedia.

> [!WARNING]
> Antes de adoptar una biblioteca de Zig, revisá **qué versión de Zig soporta** y cuándo fue su último cambio. Una biblioteca que no acompañó la última versión del lenguaje puede no compilar. Esta página describe una selección representativa, no un listado completo.

| Área | Proyectos |
|---|---|
| Servidores web | `std.http`, http.zig, Zap, Jetzig, Tokamak |
| Entrada y salida asíncrona | libxev, `std.Io` |
| Gráficos y videojuegos | raylib (con *bindings*), Mach, zig-gamedev, SDL, sokol |
| Embebidos | MicroZig |
| Datos | SQLite y PostgreSQL mediante sus bibliotecas de C; pg.zig |
| Herramientas | ZLS (servidor de lenguaje), zig fmt |
| Línea de comandos | zig-clap, yazap |

## La biblioteca estándar

Antes de buscar un paquete conviene revisar `std`, que es amplia:

| Módulo | Contenido |
|---|---|
| `std.mem`, `std.heap` | memoria y allocators |
| `std.fs`, `std.Io` | archivos, lectura y escritura |
| `std.net`, `std.http` | sockets, cliente y servidor HTTP |
| `std.json` | serialización, usando reflexión en compilación |
| `std.crypto` | *hashes*, cifrado, firmas |
| `std.Thread` | hilos, *mutex*, *pool* de hilos |
| `std.testing` | pruebas |
| `std.fmt`, `std.unicode` | formato y texto |
| `std.compress` | gzip, zlib, zstd |

## Servidores web

| Proyecto | Enfoque |
|---|---|
| `std.http.Server` | servidor HTTP básico de la biblioteca estándar; sin enrutador |
| **http.zig** | servidor escrito en Zig puro, con enrutador, *middleware* y WebSocket |
| **Zap** | envoltura de una biblioteca de C (facil.io) orientada al rendimiento |
| **Jetzig** | *framework* completo estilo MVC: rutas por archivos, plantillas, sesiones, tareas |
| **Tokamak** | *framework* con inyección de dependencias |

Todos comparten el esquema de cualquier *framework* web:

```text
pedido → enrutador → middlewares → handler(pedido, respuesta) → respuesta
```

Lo propio de Zig es la **memoria**: lo habitual es dar a cada pedido una **arena** que se libera completa al responder. El *handler* asigna sin preocuparse por liberar, y no hay fugas entre pedidos.

```zig
// Esquema de un handler; los nombres exactos dependen de cada biblioteca
fn buscarAlumno(req: *Request, res: *Response) !void {
    const id = req.param("id") orelse return error.FaltaId;
    const alumno = try repositorio.buscar(req.arena, id);   // memoria del pedido
    try res.json(alumno, .{});
}
```

La serialización JSON no necesita anotaciones: `std.json` recorre los campos del struct en compilación.

## Entrada y salida asíncrona

Un servidor que atiende miles de conexiones no puede usar un hilo bloqueado por cada una. Hay dos piezas:

- **libxev**: bucle de eventos multiplataforma (io_uring en Linux, kqueue en macOS, IOCP en Windows), sin asignaciones en ejecución. Es la base del terminal Ghostty.
- **`std.Io`**: en las versiones recientes, la entrada y salida de la biblioteca estándar pasa por una **interfaz** que el programa recibe como parámetro, igual que un allocator. El mismo código puede correr sobre hilos bloqueantes o sobre un bucle de eventos, según la implementación que se le entregue.

Es la misma filosofía que con la memoria: la biblioteca no elige la estrategia, la recibe.

## Gráficos y videojuegos

| Proyecto | Qué ofrece |
|---|---|
| **raylib** | biblioteca de C simple para juegos 2D y 3D; hay *bindings* para Zig |
| **Mach** | motor y bibliotecas gráficas escritas en Zig |
| **zig-gamedev** | colección de bibliotecas: gráficos, física, audio, interfaz |
| **SDL**, **sokol**, **GLFW** | bibliotecas de C usadas directamente |

Con raylib, un programa gráfico completo es el bucle clásico de un videojuego:

```zig
const rl = @import("raylib");

pub fn main() void {
    rl.initWindow(800, 450, "BigBrain");
    defer rl.closeWindow();
    rl.setTargetFPS(60);

    var x: f32 = 400;

    while (!rl.windowShouldClose()) {
        // 1. Entrada y actualización
        if (rl.isKeyDown(.right)) x += 4;
        if (rl.isKeyDown(.left)) x -= 4;

        // 2. Dibujo
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.black);
        rl.drawCircle(@intFromFloat(x), 225, 30, .yellow);
        rl.drawText("Flechas para mover", 20, 20, 20, .white);
    }
}
```

Zig es atractivo para videojuegos por el control de la memoria (una arena por cuadro), los tiempos de compilación cortos y la compilación cruzada a Windows, Linux, macOS y WebAssembly desde una sola máquina.

## Sistemas embebidos

Zig compila sin sistema operativo (`freestanding`), no exige *runtime* ni asignación dinámica, y permite describir registros de hardware con precisión:

```zig
const Control = packed struct(u8) {
    habilitado: bool,
    modo: u2,
    interrupcion: bool,
    reservado: u4 = 0,
};

const registro: *volatile Control = @ptrFromInt(0x4000_1000);

fn iniciar() void {
    registro.* = .{ .habilitado = true, .modo = 2, .interrupcion = false };
}
```

Un `packed struct` define la posición exacta de cada bit, y `volatile` impide que el compilador elimine lecturas o escrituras al registro.

**MicroZig** aporta la capa de abstracción de hardware para familias como RP2040 (Raspberry Pi Pico), STM32, AVR y ESP32. El allocator típico es `FixedBufferAllocator`: memoria acotada y conocida de antemano.

## WebAssembly

Zig genera módulos WebAssembly pequeños, porque no arrastra *runtime*:

```bash
zig build-exe calculo.zig -target wasm32-freestanding -fno-entry --export=sumar -O ReleaseSmall
```

```zig
export fn sumar(a: i32, b: i32) i32 {
    return a + b;
}
```

Con `wasm32-wasi` el módulo además puede usar archivos y entrada y salida estándar fuera del navegador.

## Usar bibliotecas de C

Buena parte del «ecosistema de Zig» es el de C. El patrón para envolver una biblioteca:

1. Enlazarla desde `build.zig` (`linkSystemLibrary`) o compilar sus fuentes.
2. Traducir sus cabeceras a declaraciones Zig.
3. Escribir una capa fina con tipos de Zig: *slices* en lugar de puntero y longitud, uniones de error en lugar de códigos, `deinit` en lugar de funciones `_free`.

```zig
pub fn abrir(ruta: [:0]const u8) !Base {
    var db: ?*c.sqlite3 = null;
    if (c.sqlite3_open(ruta.ptr, &db) != c.SQLITE_OK) {
        return error.NoSePudoAbrir;
    }
    return .{ .db = db.? };
}
```

## Quién usa Zig

| Proyecto | Uso |
|---|---|
| **Bun** | entorno de ejecución de JavaScript y gestor de paquetes |
| **TigerBeetle** | base de datos financiera; asigna toda su memoria al arrancar |
| **Ghostty** | emulador de terminal acelerado por GPU |
| **Uber** | `zig cc` para compilación cruzada de C y C++ |

BigBrain mismo usa Bun para construir su interfaz.

## Cómo elegir una dependencia

1. ¿Lo resuelve `std`? Usalo.
2. ¿Existe una biblioteca de C madura? Suele ser más estable que una reescritura reciente.
3. Si elegís un paquete de Zig: mirá la versión de Zig soportada, la actividad del repositorio y las pruebas.
4. Fijá la dependencia a una **etiqueta o commit** en `build.zig.zon`, nunca a una rama.
5. Fijá también la **versión del compilador** del proyecto (un archivo `.zigversion` o la configuración de la integración continua).

> [!NOTE]
> Un equipo necesita una API REST con PostgreSQL, y evalúa Zig frente a Go.
>
> - **Go**: biblioteca estándar estable, *drivers* y herramientas maduras, recolector de basura. Menor riesgo y desarrollo más rápido.
> - **Zig**: control total de la memoria y latencia más predecible, pero las bibliotecas web cambian con cada versión del lenguaje.
>
> Para una API de gestión típica conviene Go. Zig se justifica cuando el requisito central es rendimiento predecible, tamaño mínimo, hardware restringido o integración estrecha con C.

> [!TIP]
> En Zig, «¿qué *framework* uso?» suele tener una respuesta distinta a la de otros lenguajes: la biblioteca estándar, una biblioteca de C probada y poco más.
