+++
title = "Transformaciones geométricas"
summary = "Isometrías, homotecias y semejanzas: traslación, rotación, reflexión, su expresión con matrices y coordenadas homogéneas, composición, simetrías y transformaciones afines."
branch = "Geometría y trigonometría"
order = 11
level = "Intermedio"
tags = ["transformaciones", "isometrías", "rotación", "matrices", "simetría"]
+++

## Qué es una transformación

Una **transformación geométrica** del plano es una función que asigna a cada punto $P$ otro punto $P'$, su **imagen**. Se clasifican por lo que **conservan**.

| Familia | Conserva | Ejemplos |
|---|---|---|
| **Isometrías** (movimientos rígidos) | distancias, ángulos, áreas | traslación, rotación, reflexión |
| **Semejanzas** | ángulos y razones de distancias | homotecia, isometrías y sus composiciones |
| **Afines** | rectas, paralelismo, razones sobre una recta | escalado desigual, cizalla |
| **Proyectivas** | rectas | perspectiva |

Cada familia contiene a la anterior. Felix Klein propuso en 1872 definir cada geometría por las propiedades que sus transformaciones conservan.

## Isometrías

### Traslación

Desplaza todos los puntos según un vector $\vec{v} = (a, b)$:

$$(x, y) \mapsto (x + a,\; y + b)$$

No tiene puntos fijos (salvo que $\vec{v} = \vec{0}$) y conserva la orientación.

### Rotación

Gira un ángulo $\theta$ alrededor de un centro. Con centro en el origen y sentido antihorario:

$$\begin{pmatrix} x' \\ y' \end{pmatrix} = \begin{pmatrix} \cos\theta & -\operatorname{sen}\theta \\ \operatorname{sen}\theta & \cos\theta \end{pmatrix} \begin{pmatrix} x \\ y \end{pmatrix}$$

| Ángulo | Imagen de $(x, y)$ |
|---|---|
| $90^\circ$ | $(-y,\; x)$ |
| $180^\circ$ | $(-x,\; -y)$ |
| $270^\circ$ | $(y,\; -x)$ |

La rotación de $180^\circ$ es la **simetría central**. Para rotar alrededor de un centro $C$ cualquiera: se traslada $C$ al origen, se rota y se vuelve a trasladar.

$$P' = C + R_\theta\,(P - C)$$

### Reflexión

La **simetría axial** respecto de una recta $r$ envía cada punto a su «imagen en el espejo»: $r$ es la mediatriz de $\overline{PP'}$. **Invierte** la orientación.

| Eje | Imagen de $(x, y)$ | Matriz |
|---|---|---|
| Eje $x$ | $(x,\; -y)$ | $\begin{pmatrix} 1 & 0 \\ 0 & -1 \end{pmatrix}$ |
| Eje $y$ | $(-x,\; y)$ | $\begin{pmatrix} -1 & 0 \\ 0 & 1 \end{pmatrix}$ |
| Recta $y = x$ | $(y,\; x)$ | $\begin{pmatrix} 0 & 1 \\ 1 & 0 \end{pmatrix}$ |
| Recta por el origen con inclinación $\alpha$ | — | $\begin{pmatrix} \cos 2\alpha & \operatorname{sen} 2\alpha \\ \operatorname{sen} 2\alpha & -\cos 2\alpha \end{pmatrix}$ |

### Clasificación

Toda isometría del plano es de uno de cuatro tipos:

| Isometría | Orientación | Puntos fijos |
|---|---|---|
| Traslación | la conserva | ninguno |
| Rotación | la conserva | uno (el centro) |
| Reflexión | la invierte | una recta (el eje) |
| Reflexión con deslizamiento | la invierte | ninguno |

Las reflexiones son los ladrillos básicos: **toda isometría es composición de, a lo sumo, tres reflexiones**.

- Dos reflexiones con ejes **paralelos** a distancia $d$ dan una **traslación** de longitud $2d$.
- Dos reflexiones con ejes que se **cortan** con ángulo $\alpha$ dan una **rotación** de ángulo $2\alpha$.

## Homotecia y semejanza

La **homotecia** de centro $O$ y razón $k \ne 0$ envía $P$ al punto $P'$ con $\overrightarrow{OP'} = k\,\overrightarrow{OP}$. Con centro en el origen:

$$(x, y) \mapsto (kx,\; ky)$$

| Razón | Efecto |
|---|---|
| $\lvert k \rvert > 1$ | ampliación |
| $\lvert k \rvert < 1$ | reducción |
| $k < 0$ | además, simetría central |
| $k = 1$ | identidad |

Una homotecia transforma cada recta en una paralela, conserva los ángulos, multiplica las longitudes por $\lvert k \rvert$ y las áreas por $k^2$.

Una **semejanza** es la composición de una homotecia con una isometría. Dos figuras son semejantes exactamente cuando una semejanza lleva una a la otra.

## Matrices y composición

Una transformación **lineal** del plano se representa con una matriz $2 \times 2$ cuyas columnas son las imágenes de los vectores $(1, 0)$ y $(0, 1)$.

| Transformación | Matriz | Determinante |
|---|---|---|
| Rotación $\theta$ | $\begin{pmatrix} \cos\theta & -\operatorname{sen}\theta \\ \operatorname{sen}\theta & \cos\theta \end{pmatrix}$ | $1$ |
| Reflexión | — | $-1$ |
| Homotecia $k$ | $\begin{pmatrix} k & 0 \\ 0 & k \end{pmatrix}$ | $k^2$ |
| Escalado $(s_x, s_y)$ | $\begin{pmatrix} s_x & 0 \\ 0 & s_y \end{pmatrix}$ | $s_x s_y$ |
| Cizalla horizontal | $\begin{pmatrix} 1 & m \\ 0 & 1 \end{pmatrix}$ | $1$ |

El **determinante** dice cuánto cambia el área: $A' = \lvert \det M \rvert \cdot A$. Si es negativo, la transformación invierte la orientación.

**Componer** transformaciones es **multiplicar** sus matrices. Aplicar primero $A$ y después $B$ corresponde a $BA$:

$$P' = B\,(A\,P) = (BA)\,P$$

> [!WARNING]
> La composición **no es conmutativa**: rotar y después trasladar no da lo mismo que trasladar y después rotar. Las matrices se leen de derecha a izquierda.

### Coordenadas homogéneas

La traslación no es lineal (no deja fijo el origen), así que no entra en una matriz $2 \times 2$. Se resuelve agregando una coordenada: el punto $(x, y)$ se escribe $(x, y, 1)$ y se usan matrices $3 \times 3$.

$$\begin{pmatrix} x' \\ y' \\ 1 \end{pmatrix} = \begin{pmatrix} 1 & 0 & a \\ 0 & 1 & b \\ 0 & 0 & 1 \end{pmatrix} \begin{pmatrix} x \\ y \\ 1 \end{pmatrix}$$

Así **todas** las transformaciones afines se componen multiplicando matrices. Es la base de los gráficos por computadora: cada objeto se ubica en la escena con una matriz (en 3D, de $4 \times 4$) que combina escala, rotación y traslación.

```python
import numpy as np

def traslacion(a, b):
    return np.array([[1, 0, a], [0, 1, b], [0, 0, 1]], dtype=float)

def rotacion(theta):
    c, s = np.cos(theta), np.sin(theta)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])

# Rotar 90° alrededor del punto (2, 1)
M = traslacion(2, 1) @ rotacion(np.pi / 2) @ traslacion(-2, -1)
print(M @ np.array([3, 1, 1]))     # [2. 2. 1.]
```

## Simetrías de una figura

Una **simetría** de una figura es una isometría que la deja igual. Las simetrías de una figura forman un **grupo**: componer dos da otra, y cada una tiene inversa.

| Figura | Ejes de simetría | Giros que la conservan |
|---|---|---|
| Triángulo isósceles | 1 | solo la identidad |
| Triángulo equilátero | 3 | 3 |
| Rectángulo | 2 | 2 |
| Cuadrado | 4 | 4 |
| Polígono regular de $n$ lados | $n$ | $n$ |
| Circunferencia | infinitos | infinitos |

El grupo de simetrías del polígono regular de $n$ lados es el **grupo diedral** $D_n$, con $2n$ elementos.

Con simetrías de traslación aparecen los patrones que se repiten: hay exactamente **7** tipos de frisos y **17** tipos de mosaicos periódicos del plano, y son la base de la cristalografía.

## Aplicaciones

- **Demostraciones:** una reflexión convierte un camino quebrado en una recta. El camino más corto de $A$ a $B$ tocando una recta se halla reflejando $B$: es la ley de reflexión de la luz.
- **Gráficos por computadora y robótica:** posición y orientación de cada objeto o eslabón, con matrices homogéneas.
- **Diseño asistido:** copiar, girar, escalar y espejar piezas.
- **Física:** las simetrías de un sistema se corresponden con cantidades conservadas (teorema de Noether).

> [!NOTE]
> Hallar la imagen del punto $P(3, 1)$ por la rotación de $90^\circ$ con centro $C(2, 1)$.
>
> 1. Trasladar $C$ al origen: $P - C = (1, 0)$.
> 2. Rotar $90^\circ$: $(x, y) \mapsto (-y, x)$ da $(0, 1)$.
> 3. Volver: $(0, 1) + (2, 1) = (2, 2)$.
>
> $P' = (2, 2)$. Verificación: $CP = 1$ y $CP' = 1$, y los vectores $(1,0)$ y $(0,1)$ son perpendiculares.

> [!NOTE]
> Un triángulo de área $6$ se transforma con la matriz $M = \begin{pmatrix} 2 & 1 \\ 0 & 3 \end{pmatrix}$. ¿Qué área tiene la imagen?
>
> $\det M = 2 \cdot 3 - 1 \cdot 0 = 6$, así que el área se multiplica por 6: la imagen tiene área $36$, con la misma orientación porque el determinante es positivo.

> [!TIP]
> Para entender una transformación preguntá qué deja fijo y qué conserva. Con esas dos respuestas queda clasificada.
