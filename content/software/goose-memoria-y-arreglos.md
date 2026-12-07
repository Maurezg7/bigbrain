+++
title = "Goose: modelo de memoria y arreglos"
summary = "Cómo Goose reemplaza el heap por pilas de datos: dónde viven los valores, la familia de arreglos, cadenas, copias explícitas y referencias relativas."
branch = "Goose"
order = 2
level = "Avanzado"
tags = ["Goose", "memoria", "pilas de datos", "arreglos", "referencias"]
+++

## Sin heap: pilas de datos

Un programa Goose tiene la pila de llamadas nativa, datos estáticos y **N pilas de datos**, donde N es un número chico que el compilador calcula para el programa. Cada pila de datos es una reserva grande de espacio de direcciones con un puntero que avanza (*bump pointer*). No hay otro sistema de memoria.

> [!IMPORTANT]
> Todo valor dinámico tiene como dueño a una variable. Los valores se apilan en orden de vida y se liberan todos juntos cuando termina el ámbito del dueño, devolviendo el puntero a donde estaba.

Las reglas que el compilador verifica de forma estática:

1. Los valores se apilan en orden de tiempo de vida y se desapilan en masa al salir del ámbito.
2. En cada pila hay como máximo **un** valor redimensionable vivo, y es lo último de esa pila durante toda su vida.
3. Por eso crecer es avanzar un puntero, sin verificar capacidad, y el valor **nunca se mueve**.

Si hay tres arreglos creciendo a la vez, el compilador usa tres pilas. Una pila sin usar solo ocupa espacio de direcciones reservado. El lenguaje no tiene sintaxis para pilas: nunca se escriben.

```goose
for ronda in 3 {
    var borrador: u8[>..] = [];
    for i in 100000 { borrador.push((i % 256) as! u8); }
    print("ronda ", ronda, ": ", borrador.len, " bytes");
}   // acá el tope de la pila vuelve atrás: liberar cuesta una sola escritura
```

### Las referencias sobreviven al crecimiento

Como nada se mueve, una referencia a un elemento sigue siendo válida aunque el arreglo crezca. Ni `std::vector` de C++ ni `Vec` de Rust pueden prometerlo, porque ambos realojan.

```goose
struct Item { id: i32, peso: f32 }

var items: Item[>..] = [];
let primero .= items.push(Item { 1, 0.5 });        // referencia al elemento 0
for i in 2..1000001 { items.push(Item { i as i32, 0.0 }); }
primero.peso = 99.5;                               // sigue siendo válida
```

`push` devuelve una referencia al elemento recién creado, y `.=` enlaza una referencia (con `=` se copiaría el valor).

## La familia de arreglos

Goose no tiene un único tipo "arreglo": tiene varios, que solo difieren en qué le puede pasar a su tamaño.

| Tipo | Qué es | Uso típico |
|---|---|---|
| `T[k]` | tamaño fijo conocido al compilar | vectores, matrices chicas |
| `T[]` | se dimensiona al construir y queda congelado | cadenas, datos inmutables |
| `T[..k]` | lugar para `k` elementos, contiene de 0 a `k` | campos acotados dentro de un struct |
| `T[..]` | igual, con la capacidad elegida al construir | búferes de tamaño conocido en ejecución |
| `T[>..]` | redimensionable, **solo crece** | arenas, constructores, almacenamiento de árboles |
| `T[>..<]` | redimensionable, crece y decrece | pilas, colas, montículos |
| `T[:]` | *slice*: vista prestada de cualquiera de los anteriores | parámetros de funciones |

```goose
var fijo: i32[4] = [1, 2, 3, 4];
let ceros: f64[8] = [0.0; 8];        // forma de relleno
let congelado: i64[] = [7, 8, 9];
var crece: i64[>..] = [];
for i in 5 { crece.push(i * i); }

var pila: i64[>..<] = [];
pila.push(1); pila.push(2); pila.push(3);
let tope = pila.pop();

var chico: u8[..8] = [];             // vive en línea donde vive un valor fijo
chico.push('h'); chico.push('i');
print(chico.len, " de ", chico.cap); // 2 de 8
```

Todos salvo los dos redimensionables se guardan como `[metadatos][elementos…]`, **en línea** dentro de lo que los contiene (una variable, un campo, un elemento de otro arreglo), sin puntero a un bloque aparte y sin relleno de alineación.

> [!WARNING]
> Pasar la capacidad de un `T[..k]` o `T[..]` no realoja: **aborta** el programa. Los redimensionables no tienen `.cap`; crecen hasta agotar la reserva de su pila de datos.

## Datos anidados en línea

Una cadena es un arreglo de bytes (`u8[]`). Un arreglo de cadenas es un único bloque contiguo: una longitud y luego cada cadena como `(longitud, caracteres)`, una tras otra.

```goose
var palabras: u8[][>..] = [];
for i in 5 { palabras.push(str("word", i)); }
```

```text
palabras:  05 00 00 00 | 05 w o r d 0 | 05 w o r d 1 | 05 w o r d 2 | ...
```

En C++ eso sería un `vector<string>`: una asignación para el vector, una por cada cadena, y un recorrido completo al destruirlo. En Goose no hay punteros dentro del bloque ni liberaciones individuales.

La contrapartida: como los elementos tienen tamaños distintos y están pegados, **un arreglo de elementos de tamaño variable no se puede indexar**; se recorre en orden. Para acceso aleatorio se guarda al lado un índice de referencias.

## Las copias se ven

Los valores de tamaño fijo (escalares, structs, arreglos fijos, referencias, *slices*) se copian al asignar, como en C. Los que no son de tamaño fijo **nunca se copian de forma implícita**, porque esa copia cuesta $O(n)$:

```goose
var a: i64[>..] = [1, 2, 3];
var b = copy(a);      // copia explícita y visible
b.push(4);
```

Sin `copy`, `var b = a;` enlaza `b` con `a` por referencia. En una llamada pasa lo mismo: `f(xs)` pasa el arreglo por referencia.

## Enlaces sin punteros

Una referencia `T&` es una dirección de máquina de 8 bytes, sin aritmética ni conversiones, y nunca queda colgando. Para estructuras con muchos enlaces existen las **referencias relativas**, que guardan un desplazamiento angosto:

| Forma | Significado |
|---|---|
| `T&<u32>` | relativa a sí misma: desplazamiento desde el campo hasta el destino, dentro del mismo arreglo |
| `T&<u32 in pool>` | relativa a la base de un *pool* global con nombre |
| `T&<u32>?` | igual, donde el desplazamiento 0 representa nulo |

```goose
struct Nodo { clave: i32, cuenta: i32 = 1, izq: Nodo&<u32>?, der: Nodo&<u32>? }
```

Ese árbol binario vive entero en un `Nodo[>..]`, con hijos de 4 bytes en lugar de 8. Como los enlaces relativos a sí mismos no dependen de la posición en memoria, la estructura completa se puede guardar y cargar como bytes, sin serializador:

```goose
var imagen: u8[>..] = indice.to_bytes();
var cargado, ok = from_bytes<Nodo[>..]>(imagen);
```

## Vidas que no se anidan

Entradas de caché o nodos que se borran en cualquier orden no encajan en "se libera al salir del ámbito". Para eso la biblioteca trae `slot_pool<T>`: un arreglo de elementos más una lista de casilleros libres.

```goose
import slot_pool;

var pool = slot_pool<Item> {};
let s0 = pool.alloc_index(Item { 10, 1.0 });
pool.free(s0);
let s2 = pool.alloc_index(Item { 12, 2.0 });   // reutiliza el casillero s0
```

`free` no libera memoria ni termina ninguna vida: solo anota el índice para reutilizarlo. Usar un casillero después de devolverlo no es inseguro, pero se lee lo que haya puesto su siguiente dueño (el equivalente a un índice viejo).

> [!TIP]
> La pregunta que Goose obliga a responder es "¿quién es el dueño de este dato y cuánto dura su ámbito?". Casi siempre la respuesta es "la función que lo construye", y no hace falta nada más.
