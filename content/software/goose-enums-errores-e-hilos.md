+++
title = "Goose: enums, errores, genéricos e hilos"
summary = "Tipos algebraicos en modo fijo y variable, manejo de errores con return … from, genéricos monomorfizados, hilos sin memoria compartida, llamadas a C y limitaciones."
branch = "Goose"
order = 3
level = "Avanzado"
tags = ["Goose", "enums", "errores", "genéricos", "concurrencia"]
+++

## Enums en dos tamaños

Los tipos algebraicos (ADT) son el **único** polimorfismo dinámico de Goose: no hay herencia, *traits* ni tablas virtuales.

```goose
enum Figura { Circulo { r: f64 }, Rect { ancho: f64, alto: f64 }, Punto }
```

Lo inusual es que cada ADT se puede guardar de dos maneras, elegidas en el lugar de uso:

| Modo | Se escribe | Tamaño de cada valor | Permite |
|---|---|---|---|
| Fijo | `Figura` | etiqueta + la variante más grande (acá 17 bytes) | indexar y sobrescribir con otra variante |
| Variable | `Figura..` | etiqueta + su propia variante (`Punto` ocupa 1 byte) | almacenamiento compacto, recorrido en orden |

```goose
var figuras: Figura[>..] = [];
figuras.push(Figura.Circulo { r: 1.0 });
figuras.push(Figura.Punto);
figuras[1] = Figura.Rect { ancho: 1.0, alto: 1.0 };   // otra variante, en el lugar
```

> [!WARNING]
> Un enum en modo variable no se puede sobrescribir (cambiaría de tamaño y pisaría al vecino) y un arreglo de ellos no se puede indexar. Se elige el modo según lo que se necesite en cada uso.

`match` desarma un ADT por variante, igual que en Rust.

## Errores

No hay excepciones ni tipo `Result`, y el lenguaje no impone una convención. Hay tres herramientas:

| Situación | Idioma |
|---|---|
| La llamada puede fallar | devolver un `bool` final: `let edad, ok = leer_edad(s);` |
| "Encontrado o no" | devolver `T?`, una referencia opcional |
| Falla profunda, muchas llamadas adentro | `return E from f` |

### `return … from`

`return E from f` devuelve `E` como resultado de la llamada activa más interna de `f`, desarmando todos los marcos intermedios. Funciona como una excepción liviana, pero verificada al compilar.

```goose
fn cargar(texto: u8[:]) -> Usuario[>..], u8[] {
    var usuarios: Usuario[>..] = [];
    var linea = 0;
    each_split(texto, '\n') {
        linea++;
        if it.len > 0 { usuarios.push(leer_registro(it, linea)); }
    };
    return usuarios, "";
}

fn leer_registro(reg: u8[:], linea: i64) -> Usuario {
    let coma = find(reg, ",");
    guard coma >= 0 else { return [], str("linea ", linea, ": falta la coma") from cargar; }
    let edad, ok = leer_edad(reg[coma + 1..]);
    guard ok else { return [], str("linea ", linea, ": edad invalida") from cargar; }
    return Usuario { nombre: trim(reg[..coma]), edad: edad };
}
```

`leer_registro` devuelve `Usuario`, no `Result<Usuario, E>`; no tiene parámetro de error ni operador `?`. Lo mismo vale para todas las funciones intermedias.

> [!IMPORTANT]
> La validez se comprueba de forma estática: toda llamada a una función que contiene `return … from cargar` debe ocurrir dentro de una llamada a `cargar`. El compilador de programa completo lo verifica.

## Genéricos

Un parámetro sin tipo ya es genérico. `<T>` se usa para exigir que dos parámetros tengan el mismo tipo o para nombrar un tipo que ningún parámetro lleva.

```goose
fn doble(x) { x + x }
fn distancia<T>(a: T, b: T) -> T { if a > b { a - b } else { b - a } }
fn cero<T>() -> T { default<T>() }

let mitad = cero<f64>() + 0.5;
```

Todo se **monomorfiza**: el cuerpo genérico solo se verifica en cada instanciación con tipos concretos. También hay sobrecarga por tipo de argumento, y un parámetro *slice* (`T[:]`) acepta cualquier clase de arreglo.

Los valores de función existen solo al compilar: se pasan como parámetros genéricos, toda llamada es directa y se puede expandir en línea, y **no pueden escapar** (guardarlos o devolverlos es error). No hay objetos clausura ni punteros a función.

## Hilos que no comparten nada

Un trabajador se declara con `thread_fn`. El compilador lo compila, junto con todo lo que llama, como un programa aparte, con sus propias pilas de datos y sus propias copias de las variables globales que usa.

Los valores cruzan entre hilos por **colas tipadas**, una por tipo. Solo pueden cruzar valores *planos* (sin referencias ni *slices* a ninguna profundidad), que se copian con un `memcpy`.

```goose
struct Tarea     { n: i32 }
struct Resultado { n: i32, digitos: i32 }

thread_fn trabajador() {
    loop {
        let tarea = qget<Tarea>();            // bloquea hasta que haya una
        guard tarea.n >= 0 else { break; }    // -1 significa terminar
        qput(Resultado { n: tarea.n, digitos: contar_digitos(tarea.n) });
    }
}
```

Como no hay memoria compartida, no hay carreras de datos ni hacen falta *mutex* para los datos del lenguaje.

## Llamar a C

`extern fn` asocia una firma de Goose a un símbolo de C. Solo cruzan los tipos con forma simple en C: escalares, structs y arreglos fijos planos, *slices* de esos (como `{ data, len }`) y un constructor `u8[>..]&`. Lo demás se rechaza en la declaración.

```goose
extern fn raiz_cubica(x: f64) -> f64 = "cbrt";
extern fn hypot(x: f64, y: f64) -> f64;
extern fn crc32_bytes(s: const u8[:]) -> u32;
```

## Limitaciones

| Limitación | Qué implica |
|---|---|
| Hay que pensar dónde vive cada dato | Si las vidas no se anidan, usar un `slot_pool` |
| La recursión no puede conservar datos que crecen a través de una llamada recursiva | El estado pasa a ser local de la función de entrada no recursiva |
| Arreglos de elementos variables no se indexan | Elegir entre compacto o indexable |
| Sin clausuras que escapen, punteros a función ni despacho dinámico | No se puede escribir un sistema de *plugins* |
| Compilación de programa completo | No hay compilación separada ni bibliotecas compartidas de Goose |
| Biblioteca joven | Todavía sin subprocesos ni red |

> [!NOTE]
> Se quiere guardar una lista de mensajes de registro de largos muy distintos y solo recorrerla al final. ¿Conviene `u8[][>..]` o un arreglo de `u8[..256]`?
>
> - `u8[..256][>..]` reserva 256 bytes por mensaje más su longitud, aunque el mensaje tenga 10 caracteres; a cambio se puede indexar.
> - `u8[][>..]` guarda cada mensaje con su tamaño exacto, uno tras otro; no se puede indexar, pero sí recorrer.
>
> Como solo se recorre, conviene `u8[][>..]`: usa mucha menos memoria y el recorrido es secuencial y amigable con la caché.

> [!TIP]
> Goose cambia flexibilidad por rendimiento: un mundo cerrado, sin heap y sin despacho dinámico, le permite al compilador decidir de forma estática dónde vive cada dato.
