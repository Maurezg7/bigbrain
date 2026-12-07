+++
title = "Mojo: MAX y el ecosistema de IA"
summary = "La plataforma MAX de Modular: servir modelos con una API compatible con OpenAI, grafos de cómputo, kernels en Mojo y el lugar de Mojo frente a PyTorch, JAX y CUDA."
branch = "Frameworks de Zig y Mojo"
order = 2
level = "Avanzado"
tags = ["Mojo", "MAX", "inteligencia artificial", "inferencia", "GPU"]
+++

## Mojo y MAX

El ecosistema de Mojo gira alrededor de **MAX**, la plataforma de Modular para ejecutar modelos de inteligencia artificial. Mojo es el lenguaje en que están escritas sus partes de bajo nivel.

| Capa | Qué es | Lenguaje de uso |
|---|---|---|
| Servicio | servidor de inferencia con API compatible con OpenAI | línea de comandos, HTTP |
| Modelos | arquitecturas listas (LLM, visión, audio) | Python |
| Grafo | API para construir grafos de cómputo | Python |
| Motor | compilador de grafos y *runtime* | interno |
| *Kernels* | operaciones numéricas para CPU y GPU | **Mojo** |

> [!WARNING]
> MAX y Mojo evolucionan rápido: comandos, nombres de módulos y modelos soportados cambian entre versiones. Lo que sigue describe la arquitectura y el flujo de trabajo; para los nombres exactos, consultá la documentación de la versión que instales.

## El problema que ataca

El software de IA habitual tiene **dos lenguajes**: Python para describir el modelo, y C++ con CUDA para las operaciones rápidas. Eso trae costos:

- Para escribir una operación nueva hay que salir de Python y dominar C++ y CUDA.
- El código de GPU queda atado a un fabricante.
- Depurar atraviesa varias capas y lenguajes.

La apuesta de Modular es un solo lenguaje, Mojo, con sintaxis de Python, que sirva para todo el recorrido, y un compilador que genere código para CPU y GPU de distintos fabricantes.

## Servir un modelo

El uso más directo de MAX es levantar un servidor local para un modelo publicado:

```bash
max serve --model <organización>/<modelo>
```

El servidor descarga los pesos, compila el modelo para el hardware disponible y expone una API HTTP **compatible con la de OpenAI**. Cualquier cliente que hable ese protocolo funciona cambiando la URL base:

```python
from openai import OpenAI

cliente = OpenAI(base_url="http://localhost:8000/v1", api_key="local")

respuesta = cliente.chat.completions.create(
    model="<organización>/<modelo>",
    messages=[{"role": "user", "content": "Explicá la ley de Ohm en una oración."}],
)
print(respuesta.choices[0].message.content)
```

```bash
curl http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model": "<organización>/<modelo>", "messages": [{"role": "user", "content": "Hola"}]}'
```

Un servidor local no necesita clave de API. El mismo servidor se empaqueta en un contenedor para desplegarlo en la nube.

### Conceptos de un servidor de inferencia

| Concepto | Significado |
|---|---|
| *Token* | unidad de texto que procesa el modelo |
| Tiempo al primer *token* | latencia hasta que empieza la respuesta |
| *Tokens* por segundo | velocidad de generación |
| *Batching* | agrupar pedidos para aprovechar la GPU |
| Cuantización | pesos con menos bits: menos memoria, algo menos de precisión |
| Caché de claves y valores | reutiliza el cómputo de los *tokens* ya procesados |
| *Streaming* | enviar la respuesta a medida que se genera |

## Grafos de cómputo

Un modelo es un **grafo**: nodos que son operaciones (multiplicar matrices, sumar, activar) y aristas que son tensores. MAX permite construirlo desde Python y luego lo compila.

```text
entrada x ──► [ MatMul W ] ──► [ + b ] ──► [ ReLU ] ──► salida
```

$$y = \mathrm{ReLU}(Wx + b), \qquad \mathrm{ReLU}(z) = \max(0, z)$$

El flujo tiene tres etapas:

1. **Construir** el grafo: se declaran los tipos de entrada (forma y tipo de dato del tensor) y se encadenan operaciones.
2. **Compilar**: el motor optimiza el grafo (fusiona operaciones, elimina cómputo redundante, elige *kernels*) para el dispositivo.
3. **Ejecutar**: se le pasan tensores y devuelve tensores.

| Ejecución inmediata (PyTorch por defecto) | Grafo compilado (MAX) |
|---|---|
| cada operación se ejecuta al escribirla | primero se describe, después se optimiza y se ejecuta |
| fácil de depurar | más rápida en producción |
| optimización limitada | el compilador ve el modelo completo |

## Kernels en Mojo

Un ***kernel*** es la implementación de una operación (por ejemplo, una convolución) para un dispositivo. En MAX están escritos en Mojo, y se pueden agregar **operaciones propias** sin tocar C++ ni CUDA.

La idea es la del tema de SIMD y GPU: una función Mojo recibe tensores de entrada y de salida y calcula cada elemento; el compilador la especializa para CPU (con SIMD y varios hilos) o para GPU.

```text
operación propia "sumar_constante":
    para cada posición i del tensor de salida, en paralelo:
        salida[i] = entrada[i] + constante
```

Es el punto donde Mojo aporta más: el investigador escribe la operación en un lenguaje con forma de Python, y obtiene código nativo portable entre fabricantes.

## Interoperar con Python

En la práctica, un proyecto con Mojo es **mixto**:

| Dirección | Para qué |
|---|---|
| Mojo llama a Python | usar NumPy, Matplotlib, pandas o cualquier paquete existente |
| Python llama a Mojo | reescribir solo la función lenta y conservar el resto en Python |

La segunda dirección es el camino de adopción realista: se perfila un programa Python, se identifica el bucle crítico, se lo escribe en Mojo como módulo y se lo importa desde Python.

## Mojo frente a las alternativas

| Herramienta | Qué es | Fortaleza | Límite |
|---|---|---|---|
| **NumPy** | arreglos en CPU | universal, simple | sin GPU; bucles propios lentos |
| **PyTorch** | *framework* de aprendizaje profundo | ecosistema y comunidad enormes | operaciones nuevas en C++ y CUDA |
| **JAX** | diferenciación y compilación de funciones | transformaciones componibles | restricciones de estilo funcional |
| **Numba** | compilador para funciones Python numéricas | acelera sin cambiar de lenguaje | subconjunto de Python |
| **CUDA** | programación de GPU | máximo control | solo NVIDIA; C++ |
| **Julia** | lenguaje científico compilado | maduro para cómputo numérico | ecosistema de IA más chico |
| **Mojo + MAX** | lenguaje de sistemas con sintaxis de Python y plataforma de inferencia | un lenguaje de punta a punta, portable entre GPU | joven, comunidad chica, en cambio constante |

Mojo no reemplaza hoy a PyTorch para **entrenar** modelos: su foco actual es la **inferencia** y el código numérico de alto rendimiento.

## Cuándo usar Mojo

Tiene sentido cuando:

- Hay un cuello de botella numérico en Python que NumPy no resuelve.
- Se necesita código de GPU que no dependa de un fabricante.
- Se quiere servir modelos con una API estándar y control del hardware.

No es la primera opción cuando:

- Se necesita estabilidad a largo plazo y muchas bibliotecas (conviene Python con C++ o Rust).
- El trabajo es desarrollo web, móvil o de escritorio general.
- El equipo no puede seguir un lenguaje que todavía cambia.

> [!NOTE]
> Un laboratorio tiene un programa Python que tarda 40 minutos: 2 en leer datos con pandas, 37 en un bucle propio que simula partículas y 1 en graficar. ¿Cómo aplicar Mojo?
>
> No conviene reescribir todo. El 92 % del tiempo está en el bucle, así que se escribe **solo esa función** en Mojo, con tipos estáticos, datos contiguos y SIMD, y se la llama desde Python. La lectura y los gráficos siguen con pandas y Matplotlib. Si el bucle queda 50 veces más rápido, el total baja de 40 a unos 3,7 minutos: lo que ahora domina son los 3 minutos que no se tocaron.

> [!TIP]
> Mojo se entiende mejor como parte de una plataforma que como lenguaje aislado: su ecosistema, por ahora, es MAX y la interoperabilidad con Python.
