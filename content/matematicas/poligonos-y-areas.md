+++
title = "Polígonos, perímetros y áreas"
summary = "Cuadriláteros y sus propiedades, polígonos regulares, suma de ángulos, fórmulas de área, fórmula de Gauss con coordenadas, figuras compuestas y relación entre escala y área."
branch = "Geometría y trigonometría"
order = 9
level = "Básico"
tags = ["polígonos", "áreas", "cuadriláteros", "perímetro", "polígonos regulares"]
+++

## Polígonos

Un **polígono** es una figura plana cerrada formada por segmentos. Es **convexo** si todos sus ángulos interiores miden menos de $180^\circ$ (ninguna diagonal sale de la figura) y **regular** si tiene todos los lados y todos los ángulos iguales.

Para un polígono convexo de $n$ lados:

| Propiedad | Fórmula |
|---|---|
| Suma de los ángulos interiores | $S = (n - 2) \cdot 180^\circ$ |
| Suma de los ángulos exteriores | $360^\circ$, para cualquier $n$ |
| Número de diagonales | $D = \dfrac{n(n - 3)}{2}$ |
| Ángulo interior, si es regular | $\dfrac{(n - 2) \cdot 180^\circ}{n}$ |
| Ángulo central, si es regular | $\dfrac{360^\circ}{n}$ |

La suma de los ángulos sale de dividir el polígono en $n - 2$ triángulos desde un vértice.

| $n$ | Nombre | Suma de ángulos | Ángulo interior (regular) | Diagonales |
|---|---|---|---|---|
| 3 | triángulo | $180^\circ$ | $60^\circ$ | 0 |
| 4 | cuadrilátero | $360^\circ$ | $90^\circ$ | 2 |
| 5 | pentágono | $540^\circ$ | $108^\circ$ | 5 |
| 6 | hexágono | $720^\circ$ | $120^\circ$ | 9 |
| 8 | octógono | $1080^\circ$ | $135^\circ$ | 20 |
| 10 | decágono | $1440^\circ$ | $144^\circ$ | 35 |
| 12 | dodecágono | $1800^\circ$ | $150^\circ$ | 54 |

## Cuadriláteros

| Cuadrilátero | Definición | Propiedades |
|---|---|---|
| Trapecio | un par de lados paralelos (las bases) | la base media mide $\tfrac{B + b}{2}$ |
| Trapecio isósceles | trapecio con lados no paralelos iguales | diagonales iguales; inscribible en una circunferencia |
| Paralelogramo | dos pares de lados paralelos | lados y ángulos opuestos iguales; las diagonales se cortan en su punto medio |
| Rectángulo | paralelogramo con cuatro ángulos rectos | diagonales iguales |
| Rombo | paralelogramo con cuatro lados iguales | diagonales perpendiculares, bisectrices de los ángulos |
| Cuadrado | rectángulo y rombo a la vez | diagonales iguales y perpendiculares |
| Romboide (cometa) | dos pares de lados consecutivos iguales | diagonales perpendiculares |

Las inclusiones importan: todo cuadrado es rectángulo y rombo; todo rectángulo y todo rombo son paralelogramos.

Para demostrar que un cuadrilátero es **paralelogramo** alcanza con una de estas condiciones:

- Los dos pares de lados opuestos son iguales.
- Un par de lados opuestos es igual y paralelo.
- Las diagonales se cortan en su punto medio.
- Los ángulos opuestos son iguales.

## Áreas

| Figura | Área | Perímetro |
|---|---|---|
| Cuadrado de lado $\ell$ | $\ell^2$ | $4\ell$ |
| Rectángulo de base $b$ y altura $h$ | $b\,h$ | $2(b + h)$ |
| Paralelogramo | $b\,h$ | $2(a + b)$ |
| Triángulo | $\dfrac{b\,h}{2}$ | $a + b + c$ |
| Trapecio | $\dfrac{(B + b)\,h}{2}$ | suma de los lados |
| Rombo o cometa, con diagonales $D$ y $d$ | $\dfrac{D\,d}{2}$ | $4\ell$ (rombo) |
| Polígono regular, con perímetro $P$ y apotema $a$ | $\dfrac{P\,a}{2}$ | $n\,\ell$ |
| Círculo | $\pi r^2$ | $2\pi r$ |
| Elipse de semiejes $a$ y $b$ | $\pi a b$ | sin fórmula elemental |

La **altura** siempre es perpendicular a la base; en un paralelogramo no coincide con el lado inclinado.

Todas las fórmulas se deducen de la del rectángulo: un paralelogramo se recorta y reacomoda como rectángulo; un triángulo es la mitad de un paralelogramo; un trapecio es la suma de dos triángulos.

Para cualquier cuadrilátero convexo con diagonales $p$ y $q$ que forman un ángulo $\varphi$:

$$A = \tfrac{1}{2}\,p\,q\,\operatorname{sen}\varphi$$

## Polígonos regulares

Un polígono regular de $n$ lados se descompone en $n$ triángulos isósceles con vértice en el centro. La **apotema** es la distancia del centro a un lado.

Con lado $\ell$, radio circunscrito $R$ y apotema $a$:

$$\ell = 2R\,\operatorname{sen}\frac{\pi}{n}, \qquad a = R\cos\frac{\pi}{n}, \qquad A = \frac{n\,\ell\,a}{2} = \frac{n\,\ell^2}{4\tan(\pi/n)} = \frac{n R^2}{2}\,\operatorname{sen}\frac{2\pi}{n}$$

| Polígono de lado $\ell$ | Área |
|---|---|
| Triángulo equilátero | $\dfrac{\sqrt{3}}{4}\,\ell^2 \approx 0{,}433\,\ell^2$ |
| Cuadrado | $\ell^2$ |
| Hexágono regular | $\dfrac{3\sqrt{3}}{2}\,\ell^2 \approx 2{,}598\,\ell^2$ |
| Octógono regular | $2(1 + \sqrt{2})\,\ell^2 \approx 4{,}828\,\ell^2$ |

En el hexágono regular, el lado es igual al radio: está formado por seis triángulos equiláteros.

Cuando $n$ crece, el polígono inscrito se acerca a la circunferencia y su área tiende a $\pi R^2$. Con ese método Arquímedes acotó $\pi$ entre $\tfrac{223}{71}$ y $\tfrac{22}{7}$, usando polígonos de 96 lados.

Solo tres polígonos regulares **teselan** el plano por sí solos: el triángulo, el cuadrado y el hexágono, porque sus ángulos interiores dividen exactamente a $360^\circ$.

## Área con coordenadas

Para un polígono simple con vértices $(x_1, y_1), \dots, (x_n, y_n)$ recorridos en orden, la **fórmula de Gauss** (o del cordón de zapato) da

$$A = \frac{1}{2} \left\lvert \sum_{i=1}^{n} \left( x_i\,y_{i+1} - x_{i+1}\,y_i \right) \right\rvert, \qquad (x_{n+1}, y_{n+1}) = (x_1, y_1)$$

Es la que usan los programas de topografía y de dibujo asistido.

```python
def area_poligono(vertices):
    n = len(vertices)
    suma = 0.0
    for i in range(n):
        x1, y1 = vertices[i]
        x2, y2 = vertices[(i + 1) % n]
        suma += x1 * y2 - x2 * y1
    return abs(suma) / 2

print(area_poligono([(0, 0), (4, 0), (4, 3), (0, 3)]))   # 12.0
```

**Teorema de Pick.** Si los vértices tienen coordenadas enteras, con $I$ puntos enteros interiores y $B$ en el borde: $A = I + \dfrac{B}{2} - 1$.

## Figuras compuestas

El área de una figura compleja se calcula **sumando** partes simples o **restando** huecos a una figura mayor.

1. Dividir la figura en rectángulos, triángulos, sectores circulares.
2. Calcular cada área con sus propias medidas.
3. Sumar las partes y restar los huecos.
4. Revisar las unidades.

## Escala y unidades

Si una figura se amplía con factor $k$, las longitudes se multiplican por $k$ y las áreas por $k^2$.

| Unidad | Equivalencia |
|---|---|
| $1\ \text{m}^2$ | $10^4\ \text{cm}^2 = 10^6\ \text{mm}^2$ |
| $1\ \text{ha}$ (hectárea) | $10^4\ \text{m}^2$ |
| $1\ \text{km}^2$ | $10^6\ \text{m}^2 = 100\ \text{ha}$ |

> [!WARNING]
> Convertir áreas no es convertir longitudes: $1\ \text{m}^2$ son $10\,000\ \text{cm}^2$, no 100. En un plano a escala $1:100$, $1\ \text{cm}^2$ del dibujo representa $1\ \text{m}^2$ real.

**Problema isoperimétrico.** Entre todas las figuras con el mismo perímetro, el **círculo** encierra la mayor área. Entre los rectángulos de igual perímetro, el de mayor área es el cuadrado.

> [!NOTE]
> Un terreno tiene vértices $A(0,0)$, $B(60,0)$, $C(80,40)$, $D(30,70)$ y $E(0,50)$, en metros. Hallar su área.
>
> Con la fórmula de Gauss, los productos $x_i y_{i+1} - x_{i+1} y_i$ son:
>
> - $A \to B$: $0 \cdot 0 - 60 \cdot 0 = 0$
> - $B \to C$: $60 \cdot 40 - 80 \cdot 0 = 2400$
> - $C \to D$: $80 \cdot 70 - 30 \cdot 40 = 4400$
> - $D \to E$: $30 \cdot 50 - 0 \cdot 70 = 1500$
> - $E \to A$: $0 \cdot 0 - 0 \cdot 50 = 0$
>
> Suma: $8300$. Área: $8300 / 2 = 4150\ \text{m}^2 = 0{,}415\ \text{ha}$.

> [!NOTE]
> ¿Cuánto mide cada ángulo interior de un polígono regular que tiene 27 diagonales?
>
> $\dfrac{n(n-3)}{2} = 27 \Rightarrow n^2 - 3n - 54 = 0 \Rightarrow n = 9$. Cada ángulo mide $\dfrac{7 \cdot 180^\circ}{9} = 140^\circ$.

> [!TIP]
> Antes de calcular un área, estimala a ojo con un rectángulo que encierre la figura. Si el resultado supera esa cota, hay un error.
