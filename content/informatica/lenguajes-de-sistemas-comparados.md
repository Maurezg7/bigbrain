+++
title = "Lenguajes de sistemas comparados: C, Rust, Go, Zig, Mojo y Goose"
summary = "Cómo elegir entre lenguajes compilados modernos: modelos de memoria, manejo de errores, concurrencia, genéricos, herramientas, madurez del ecosistema y casos de uso."
branch = "Frameworks de Zig y Mojo"
order = 3
level = "Intermedio"
tags = ["lenguajes de sistemas", "Rust", "Go", "Zig", "Mojo", "Goose"]
+++

## Seis respuestas a los mismos problemas

Todo lenguaje compilado a código nativo debe decidir cómo administra la memoria, cómo informa errores, cómo aprovecha varios núcleos y cómo se reutiliza código. Comparar esas decisiones enseña más que memorizar sintaxis.

| Lenguaje | Año | Idea central |
|---|---|---|
| **C** | 1972 | un ensamblador portable: mínimo y sin protección |
| **Go** | 2009 | simplicidad y concurrencia, con recolector de basura |
| **Rust** | 2015 (1.0) | seguridad de memoria verificada al compilar, sin recolector |
| **Zig** | 2016 | un C mejor: explícito, sin nada oculto |
| **Mojo** | 2023 | sintaxis de Python con rendimiento de sistemas, para IA |
| **Goose** | reciente, experimental | sin *heap*: toda la memoria en pilas administradas por el compilador |

## Memoria

Es la decisión que más separa a estos lenguajes.

| Lenguaje | Modelo | Quién libera | Costo |
|---|---|---|---|
| C | manual: `malloc` y `free` | el programador | errores de memoria |
| Go | recolector de basura concurrente | el *runtime* | pausas breves y más uso de memoria |
| Rust | *ownership* y préstamos | el compilador inserta la liberación | curva de aprendizaje |
| Zig | manual con *allocators* explícitos | el programador, con `defer` | disciplina; verificación en ejecución |
| Mojo | *ownership* con destrucción temprana | el compilador | convenciones de argumento |
| Goose | pilas de datos; sin *heap* | el compilador, al desapilar | restricciones sobre referencias y estructuras |

Los errores de memoria clásicos y quién los impide:

| Error | C | Go | Rust | Zig | Mojo | Goose |
|---|---|---|---|---|---|---|
| Uso tras liberar | posible | imposible | imposible en código seguro | detectado en modo de depuración | rechazado al compilar | rechazado al compilar |
| Desborde de búfer | posible | detectado en ejecución | detectado en ejecución | detectado en modos seguros | detectado en ejecución | detectado en ejecución |
| Puntero nulo | posible | pánico en ejecución | no hay nulos: `Option` | no hay nulos: `?T` | `Optional` | sin punteros nulos |
| Fuga de memoria | posible | rara | posible, poco común | posible; la detecta el allocator de pruebas | rara | no hay nada que liberar |
| Carrera de datos | posible | posible; hay detector | imposible en código seguro | posible | restringida por exclusividad | sin memoria compartida entre hilos |

## Errores

| Lenguaje | Mecanismo | Ejemplo |
|---|---|---|
| C | código de retorno y `errno` | `if (f == NULL) { … }` |
| Go | valor `error` como último retorno | `if err != nil { return err }` |
| Rust | `Result<T, E>` y el operador `?` | `let x = leer()?;` |
| Zig | unión de error `!T` con `try` | `const x = try leer();` |
| Mojo | `raises` con `try` y `except` | `try: … except e: …` |
| Goose | retorno de error hacia una función nombrada | `return E from f` |

Ninguno usa excepciones al estilo de Java o C++: en todos, el error forma parte de la **firma** de la función. La diferencia está en cuánto ayuda el compilador: en C se puede ignorar un código de retorno sin aviso; en Rust y Zig, no.

## Concurrencia

| Lenguaje | Modelo |
|---|---|
| C | hilos del sistema (`pthread`); todo manual |
| Go | *goroutines* livianas y canales, integrados al lenguaje |
| Rust | hilos y `async`/`await`; el compilador impide las carreras de datos |
| Zig | hilos del sistema; entrada y salida abstraída por una interfaz |
| Mojo | paralelismo de datos: SIMD, varios núcleos y GPU |
| Goose | funciones de hilo con colas tipadas; sin memoria compartida |

Go es el más cómodo para servicios con muchas conexiones; Rust, el que da más garantías; Mojo apunta a otro problema, el cómputo numérico masivo.

## Genéricos y metaprogramación

| Lenguaje | Mecanismo |
|---|---|
| C | macros del preprocesador y `void *` |
| Go | parámetros de tipo con restricciones (desde 1.18) |
| Rust | genéricos con *traits* y macros |
| Zig | `comptime`: código común ejecutado al compilar; los tipos son valores |
| Mojo | parámetros de compilación entre corchetes, *traits* y `comptime` |
| Goose | funciones genéricas monomorfizadas |

## Herramientas y ecosistema

| | C | Go | Rust | Zig | Mojo | Goose |
|---|---|---|---|---|---|---|
| Versión estable 1.0 | sí (estándar ISO) | sí | sí | no | sí, reciente | no |
| Gestor de paquetes | externo | `go mod` | `cargo` | integrado, sin registro central | externo (Pixi, uv) | no |
| Formateador oficial | no | `gofmt` | `rustfmt` | `zig fmt` | `mojo format` | no |
| Pruebas integradas | no | sí | sí | sí | sí | no |
| Compilación cruzada | compleja | trivial | buena | trivial | limitada | por medio de C |
| Velocidad de compilación | rápida | muy rápida | lenta | rápida | media | rápida |
| Bibliotecas | enormes | muchas | muchas | pocas, más las de C | pocas, más las de Python | casi ninguna, más las de C |

## Frameworks por lenguaje

| Necesidad | Go | Rust | Zig | Mojo |
|---|---|---|---|---|
| API web | `net/http`, chi, Gin, Echo, Fiber | Axum, Actix Web, Rocket | http.zig, Zap, Jetzig | — |
| Base de datos | pgx, sqlc, GORM | SQLx, Diesel, SeaORM | bibliotecas de C | mediante Python |
| Asincronía | *runtime* incorporado | Tokio | libxev | — |
| Línea de comandos | Cobra | clap | zig-clap | — |
| Videojuegos y gráficos | Ebitengine | Bevy | raylib, Mach | — |
| IA y cómputo numérico | Gonum | Burn, Candle | — | MAX |
| Embebidos | TinyGo | Embassy | MicroZig | — |

## Cómo elegir

| Si el proyecto es… | Conviene | Por qué |
|---|---|---|
| un servicio web o microservicio | **Go** | productividad, concurrencia, despliegue simple |
| una herramienta de línea de comandos | **Go** o **Rust** | un solo binario |
| un sistema donde un error de memoria es inaceptable | **Rust** | garantías al compilar |
| un núcleo, *driver* o *firmware* | **C**, **Rust** o **Zig** | sin *runtime*, control del hardware |
| una base de código en C que hay que modernizar | **Zig** | compila y enlaza C; migración gradual |
| cómputo numérico o inferencia de IA | **Mojo** con Python | SIMD, GPU y bibliotecas de Python |
| aprender cómo funciona la memoria | **C** y luego **Zig** | nada está oculto |
| explorar ideas de diseño de lenguajes | **Goose** | un modelo de memoria radicalmente distinto |

> [!WARNING]
> La madurez importa tanto como el diseño. Para un trabajo final, una tesis o un producto, un lenguaje con versión estable, documentación y comunidad (C, Go, Rust) reduce el riesgo. Zig, Mojo y Goose son valiosos para aprender y para nichos concretos, pero pueden cambiar bajo tus pies.

## Un mismo programa, cuatro estilos

Sumar los elementos de una lista muestra el carácter de cada lenguaje:

```go
func sumar(xs []int) int {
    total := 0
    for _, x := range xs {
        total += x
    }
    return total
}
```

```rust
fn sumar(xs: &[i32]) -> i32 {
    xs.iter().sum()
}
```

```zig
fn sumar(xs: []const i32) i32 {
    var total: i32 = 0;
    for (xs) |x| total += x;
    return total;
}
```

```mojo
def sumar(xs: List[Int]) -> Int:
    var total = 0
    for x in xs:
        total += x
    return total
```

Go es directo; Rust, expresivo y con abstracciones sin costo; Zig, explícito hasta en el desborde; Mojo se lee como Python.

> [!NOTE]
> Una cátedra debe elegir lenguaje para tres trabajos: (a) el *firmware* de un sensor con 32 kB de memoria, (b) el servidor que recibe las mediciones y las guarda, (c) el análisis numérico de millones de muestras.
>
> - (a) **C**, **Rust** o **Zig**: sin *runtime* ni recolector, y con control de cada byte. Go queda descartado por su *runtime*, salvo con TinyGo.
> - (b) **Go**: servidor HTTP, concurrencia y acceso a base de datos resueltos con la biblioteca estándar y pocas dependencias.
> - (c) **Python** con NumPy, y **Mojo** si un bucle propio resulta el cuello de botella.
>
> No hay un lenguaje mejor en general: cada uno optimiza una restricción distinta.

> [!TIP]
> Para comparar lenguajes, hacé siempre las mismas cuatro preguntas: ¿quién libera la memoria?, ¿cómo viaja un error?, ¿cómo se comparten datos entre hilos? y ¿qué se resuelve al compilar?
