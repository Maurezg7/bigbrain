+++
title = "Zig: sistema de construcción e interoperabilidad con C"
summary = "El archivo build.zig, dependencias con build.zig.zon, compilación cruzada, cómo llamar código C desde Zig y exportar Zig hacia C, y zig cc como compilador de C."
branch = "Zig"
order = 4
level = "Avanzado"
tags = ["Zig", "build.zig", "compilación cruzada", "C", "FFI"]
+++

## Construir con Zig

Zig no usa Make ni CMake: el proyecto se describe en **`build.zig`**, un programa escrito en Zig que arma un grafo de pasos. El comando `zig build` lo ejecuta.

```text
proyecto/
├── build.zig          # cómo se construye
├── build.zig.zon      # nombre, versión y dependencias
└── src/
    ├── main.zig
    └── root.zig
```

`zig init` genera esta estructura.

```zig
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "notas",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    if (b.args) |args| run.addArgs(args);
    b.step("run", "Ejecuta el programa").dependOn(&run.step);

    const pruebas = b.addTest(.{ .root_module = exe.root_module });
    b.step("test", "Corre las pruebas").dependOn(&b.addRunArtifact(pruebas).step);
}
```

| Comando | Efecto |
|---|---|
| `zig build` | construye e instala en `zig-out/` |
| `zig build run -- arg1` | construye y ejecuta con argumentos |
| `zig build test` | corre las pruebas |
| `zig build -Doptimize=fast` | elige el modo de optimización |
| `zig build -Dtarget=aarch64-linux` | compila para otra plataforma |
| `zig build --help` | lista los pasos y opciones del proyecto |

> [!WARNING]
> La API de `std.Build` es una de las partes que más cambia entre versiones de Zig. Si un `build.zig` de un tutorial no compila, lo más probable es que sea de otra versión: compará con el que genera `zig init` en la tuya.

El compilador guarda resultados intermedios en una caché (`.zig-cache/`), así que solo se rehace lo que cambió.

## Dependencias

Las dependencias se declaran en **`build.zig.zon`** (ZON es la notación de objetos de Zig). Cada una se identifica por una URL y una suma de verificación.

```bash
zig fetch --save https://github.com/usuario/biblioteca/archive/refs/tags/v1.0.0.tar.gz
```

Ese comando descarga el paquete, calcula su *hash* y lo agrega al archivo. Después se conecta en `build.zig`:

```zig
const dep = b.dependency("biblioteca", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("biblioteca", dep.module("biblioteca"));
```

Y se usa con `const biblioteca = @import("biblioteca");`. No hay un registro central de paquetes: las dependencias se obtienen de cualquier URL o repositorio.

## Compilación cruzada

Zig trae lo necesario para compilar hacia muchas plataformas desde cualquier máquina, sin instalar herramientas extra: incluye las cabeceras y fuentes de varias bibliotecas de C.

```bash
zig build -Dtarget=x86_64-windows
zig build -Dtarget=aarch64-macos
zig build -Dtarget=x86_64-linux-musl      # binario estático
zig build -Dtarget=wasm32-wasi
zig build -Dtarget=thumb-freestanding     # microcontroladores ARM
```

El *target* tiene la forma `arquitectura-sistema-abi`.

## Llamar código C

La interoperabilidad con C es directa, sin capa intermedia ni costo en la llamada. Hay tres piezas:

**1. Declarar funciones externas a mano**

```zig
extern "c" fn puts(s: [*:0]const u8) c_int;
extern "c" fn strlen(s: [*:0]const u8) usize;

pub fn main() void {
    _ = puts("hola desde C");
}
```

**2. Traducir cabeceras automáticamente**

`zig translate-c` convierte un archivo `.h` en declaraciones Zig equivalentes. El sistema de construcción puede hacerlo como un paso y exponer el resultado como un módulo importable.

```bash
zig translate-c -lc cabecera.h > cabecera.zig
```

En versiones anteriores esto se hacía dentro del código con `@cImport` y `@cInclude`, que todavía aparece en muchos ejemplos.

**3. Compilar y enlazar C junto con Zig**

```zig
const exe = b.addExecutable(.{
    .name = "app",
    .root_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    }),
});
exe.root_module.addCSourceFile(.{ .file = b.path("src/calculo.c"), .flags = &.{"-std=c99"} });
exe.root_module.addIncludePath(b.path("include"));
exe.root_module.linkSystemLibrary("sqlite3", .{});
```

### Tipos en la frontera

| C | Zig |
|---|---|
| `int`, `long`, `char` | `c_int`, `c_long`, `c_char` |
| `size_t` | `usize` |
| `T *` (uno solo) | `*T` o `?*T` si puede ser nulo |
| `T *` (arreglo) | `[*]T` |
| `const char *` (cadena) | `[*:0]const u8` |
| `void *` | `?*anyopaque` |
| `struct` | `extern struct` (misma disposición que en C) |

Un *slice* de Zig (`[]T`) no existe en C: se pasa como puntero y longitud por separado (`s.ptr`, `s.len`). Para convertir una cadena de C en *slice* se usa `std.mem.span(ptr)`.

## Exportar Zig hacia C

Zig puede producir bibliotecas que C, Python, Rust o cualquier lenguaje con FFI consumen.

```zig
export fn sumar(a: c_int, b: c_int) c_int {
    return a + b;
}

const Punto = extern struct { x: f64, y: f64 };

export fn norma(p: *const Punto) f64 {
    return @sqrt(p.x * p.x + p.y * p.y);
}
```

En `build.zig` se usa `b.addLibrary` con enlace estático o dinámico. Las funciones `export` usan la convención de llamada de C.

## zig cc

El ejecutable de Zig incluye Clang, por lo que funciona como **compilador de C y C++** con compilación cruzada lista:

```bash
zig cc -o hola hola.c
zig cc -target aarch64-linux-gnu -o hola hola.c
zig c++ -o app app.cpp
```

Muchos proyectos que no usan Zig como lenguaje lo usan así: es la forma más simple de compilar C hacia otra plataforma o contra una versión específica de glibc. Se integra con otras herramientas definiendo `CC="zig cc"`.

## Migrar de a poco

Como Zig compila C y lo enlaza sin fricción, un proyecto en C se puede migrar gradualmente:

1. Reemplazar el sistema de construcción por `build.zig`, compilando el mismo C.
2. Escribir los módulos nuevos en Zig, llamando al C existente.
3. Reescribir módulo por módulo, con las pruebas de `zig test` como red.

## Proyectos y bibliotecas

| Proyecto | Qué es |
|---|---|
| **Bun** | entorno de ejecución de JavaScript, escrito en gran parte en Zig |
| **TigerBeetle** | base de datos financiera distribuida |
| **Ghostty** | emulador de terminal |
| **Mach** | motor de videojuegos y gráficos |
| **libxev** | bucle de eventos multiplataforma |
| **ZLS** | servidor de lenguaje para editores |

> [!NOTE]
> Se necesita un binario para un servidor Linux x86-64 viejo, pero se desarrolla en una Mac con ARM. ¿Cómo se compila?
>
> ```bash
> zig build -Dtarget=x86_64-linux-musl -Doptimize=safe
> ```
>
> Con `musl` la biblioteca de C queda enlazada de forma estática, así que el ejecutable no depende de la versión de glibc del servidor. No hace falta instalar ningún compilador cruzado ni contenedor: Zig trae lo necesario.

> [!TIP]
> Aunque no escribas una línea de Zig, `zig cc` y `build.zig` sirven como cadena de herramientas para C: una sola descarga reemplaza al compilador, al enlazador y a las bibliotecas de cada plataforma.
