+++
title = "Mojo: SIMD, paralelismo y GPU"
summary = "Por qué Mojo es rápido: tipos estáticos, vectorización con SIMD, paralelismo en varios núcleos, programación de GPU y cómo optimizar código paso a paso."
branch = "Mojo"
order = 3
level = "Avanzado"
tags = ["Mojo", "SIMD", "GPU", "paralelismo", "rendimiento"]
+++

## De dónde sale el rendimiento

Un bucle numérico en Python es lento por razones acumuladas: cada número es un objeto en el *heap*, cada operación consulta tipos en ejecución y el GIL impide usar varios núcleos. Mojo quita esos costos uno por uno.

| Paso | Qué cambia | De dónde viene la ganancia |
|---|---|---|
| 1 | Tipos estáticos y compilación | sin intérprete ni objetos por número |
| 2 | Datos contiguos, sin punteros | mejor uso de la caché |
| 3 | SIMD | varios datos por instrucción |
| 4 | Paralelismo | todos los núcleos |
| 5 | GPU | miles de hilos para trabajo masivo |

> [!WARNING]
> Las aceleraciones de «miles de veces» que se citan comparan contra **Python puro**, sin NumPy. Frente a NumPy, C++ o Rust bien escritos, la diferencia es mucho menor. Medí siempre tu caso.

## SIMD

**SIMD** (*single instruction, multiple data*) es la capacidad del procesador de aplicar una operación a varios datos a la vez, usando registros vectoriales (SSE y AVX en x86, NEON en ARM).

```text
Escalar: 4 instrucciones          SIMD: 1 instrucción
  a[0] + b[0] → c[0]                [a0 a1 a2 a3]
  a[1] + b[1] → c[1]              + [b0 b1 b2 b3]
  a[2] + b[2] → c[2]              = [c0 c1 c2 c3]
  a[3] + b[3] → c[3]
```

En Mojo, SIMD es un **tipo del lenguaje**: `SIMD[tipo, tamaño]`. Los escalares son el caso particular de tamaño 1.

```mojo
def main():
    var a = SIMD[DType.float32, 4](1.0, 2.0, 3.0, 4.0)
    var b = SIMD[DType.float32, 4](10.0, 20.0, 30.0, 40.0)

    var c = a + b              # una sola instrucción vectorial
    var d = a * b + c
    print(c)                   # [11.0, 22.0, 33.0, 44.0]
    print(d.reduce_add())      # suma de los cuatro elementos
```

El compilador elige las instrucciones de la CPU de destino, sin escribir intrínsecos ni ensamblador. El tamaño debe ser potencia de 2; si supera el ancho del registro de la máquina, el vector se reparte en varios registros.

### Recorrer un arreglo de a bloques

El patrón típico procesa el grueso del arreglo en bloques del ancho vectorial y el resto, elemento por elemento:

```mojo
def sumar_arreglo(datos: List[Float32]) -> Float32:
    comptime ancho = 8
    var acumulado = SIMD[DType.float32, ancho](0)
    var n = len(datos)
    var i = 0

    while i + ancho <= n:
        var bloque = SIMD[DType.float32, ancho](0)
        comptime for j in range(ancho):
            bloque[j] = datos[i + j]
        acumulado += bloque
        i += ancho

    var total = acumulado.reduce_add()
    while i < n:                    # cola: lo que no llenó un bloque
        total += datos[i]
        i += 1
    return total
```

En código real, el bloque se carga directamente desde la memoria con las funciones de carga vectorial de la biblioteca estándar, en lugar de elemento por elemento.

Para una suma de $n$ elementos con ancho vectorial $w$, las iteraciones bajan de $n$ a aproximadamente

$$\left\lfloor \frac{n}{w} \right\rfloor + (n \bmod w)$$

## Disposición de los datos

SIMD rinde cuando los datos del mismo tipo están **contiguos**. Por eso se prefiere una **estructura de arreglos** a un arreglo de estructuras:

| Disposición | Memoria | Vectorización |
|---|---|---|
| Arreglo de estructuras: `[(x,y,z), (x,y,z), …]` | campos intercalados | difícil |
| Estructura de arreglos: `xs[…], ys[…], zs[…]` | cada campo contiguo | directa |

## Paralelismo

Mojo no tiene GIL: el trabajo se reparte entre los núcleos con hilos reales. La biblioteca estándar ofrece una función que ejecuta un cuerpo para cada índice en paralelo:

```mojo
from std.algorithm import parallelize

def procesar_imagen(mut salida: List[Float32], alto: Int, ancho: Int):
    @parameter
    def fila(y: Int):
        for x in range(ancho):
            salida[y * ancho + x] = calcular_pixel(x, y)

    parallelize[fila](alto)       # una tarea por fila
```

Reglas para que funcione bien:

- Cada tarea escribe en una **zona distinta** de la memoria (acá, una fila por tarea).
- El trabajo por tarea debe ser lo bastante grande como para amortizar el reparto.
- Lo ideal es combinar: paralelismo **entre** filas y SIMD **dentro** de cada fila.

La aceleración máxima sigue la **ley de Amdahl**: si una fracción $p$ del programa se paraleliza en $N$ núcleos,

$$S = \frac{1}{(1 - p) + \dfrac{p}{N}}$$

Con $p = 0{,}9$ y $N = 8$: $S = 1 / (0{,}1 + 0{,}1125) \approx 4{,}7$. La parte secuencial pone el techo.

## GPU

Una GPU ejecuta miles de hilos simples a la vez: conviene cuando la misma operación se aplica a millones de elementos (álgebra lineal, imágenes, redes neuronales).

Mojo permite escribir el código de la GPU **en el mismo lenguaje**, sin CUDA ni un lenguaje de sombreadores aparte. Una función común se compila como *kernel* y se lanza sobre una grilla de hilos; el mismo código apunta a GPU de NVIDIA, AMD y Apple.

El esquema de un programa de GPU siempre tiene estos pasos:

| Paso | Qué ocurre |
|---|---|
| 1. Obtener el dispositivo | se consulta si hay una GPU disponible |
| 2. Reservar búferes | memoria en la GPU, separada de la del anfitrión |
| 3. Copiar los datos de entrada | del anfitrión al dispositivo |
| 4. Lanzar el *kernel* | se indica el tamaño de la grilla y de los bloques de hilos |
| 5. Sincronizar | esperar a que termine: la ejecución es asíncrona |
| 6. Copiar el resultado | del dispositivo al anfitrión |

Dentro del *kernel*, cada hilo calcula su índice a partir del identificador de bloque y de hilo, y procesa **un** elemento:

```text
índice = bloque_id × tamaño_de_bloque + hilo_id
si índice < n:  salida[índice] = a[índice] + b[índice]
```

> [!WARNING]
> Copiar datos entre el anfitrión y la GPU es caro. Para arreglos chicos o cálculos breves, la CPU con SIMD suele ganar. La GPU conviene cuando el volumen de datos es grande y el trabajo permanece en el dispositivo.

## Optimizar paso a paso

El método importa más que el truco:

1. **Medir** antes de tocar nada, con una herramienta de *benchmark* y entradas realistas.
2. Partir de una versión simple y correcta, y conservarla para comparar resultados.
3. Agregar **tipos** y quitar objetos dinámicos (`PythonObject`) del bucle crítico.
4. Revisar la **disposición de los datos**: contiguos y sin indirecciones.
5. **Vectorizar** el bucle interno.
6. **Paralelizar** el bucle externo.
7. Considerar la **GPU** solo si el problema es masivo.
8. Volver a medir después de cada paso, y verificar que el resultado no cambió.

> [!NOTE]
> Un programa tarda 100 s; el 80 % del tiempo es un bucle paralelizable. Con 16 núcleos, ¿cuánto tardará como mínimo?
>
> Por la ley de Amdahl, con $p = 0{,}8$ y $N = 16$:
>
> $$S = \frac{1}{0{,}2 + \dfrac{0{,}8}{16}} = \frac{1}{0{,}25} = 4$$
>
> Tardará unos 25 s. Aun con infinitos núcleos el límite es $1/0{,}2 = 5$ veces, es decir 20 s: para mejorar más hay que atacar el 20 % secuencial.

> [!TIP]
> El orden de las optimizaciones es siempre el mismo: primero el algoritmo, después los datos, después SIMD y paralelismo, y al final el hardware especial.
