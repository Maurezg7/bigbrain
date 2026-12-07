+++
title = "Triángulos"
summary = "Clasificación, suma de ángulos, criterios de congruencia y semejanza, teorema de Tales, teorema de Pitágoras, puntos notables, y los teoremas del seno y del coseno."
branch = "Geometría y trigonometría"
order = 7
level = "Básico"
tags = ["triángulos", "Pitágoras", "semejanza", "congruencia", "Tales"]
+++

## Elementos y clasificación

Un triángulo $ABC$ tiene tres vértices, tres lados y tres ángulos. Por convención, el lado $a$ es el opuesto al vértice $A$, y lo mismo para $b$ y $c$.

| Según los lados | Condición | Según los ángulos | Condición |
|---|---|---|---|
| Equilátero | tres lados iguales | Acutángulo | tres ángulos agudos |
| Isósceles | dos lados iguales | Rectángulo | un ángulo recto |
| Escaleno | tres lados distintos | Obtusángulo | un ángulo obtuso |

## Propiedades fundamentales

**Suma de los ángulos interiores:**

$$\alpha + \beta + \gamma = 180^\circ$$

*Demostración.* Por $C$ se traza la paralela al lado $\overline{AB}$. Los ángulos que forma con los lados $\overline{CA}$ y $\overline{CB}$ son alternos internos de $\alpha$ y $\beta$, de modo que son iguales a ellos. Junto con $\gamma$ forman un ángulo llano. $\blacksquare$

**Ángulo exterior.** Es igual a la suma de los dos interiores no adyacentes.

**Desigualdad triangular.** Tres longitudes forman un triángulo si y solo si cada una es menor que la suma de las otras dos:

$$\lvert b - c \rvert < a < b + c$$

**Lados y ángulos.** A mayor lado se opone mayor ángulo. En un triángulo isósceles, los ángulos opuestos a los lados iguales son iguales.

## Congruencia

Dos triángulos son congruentes si tienen iguales sus tres lados y sus tres ángulos. Basta comprobar tres datos bien elegidos:

| Criterio | Datos iguales |
|---|---|
| LLL | los tres lados |
| LAL | dos lados y el ángulo **comprendido** |
| ALA | dos ángulos y el lado comprendido |
| AAL | dos ángulos y un lado no comprendido |
| Hipotenusa-cateto | en triángulos rectángulos |

> [!WARNING]
> **No** son criterios: AAA (da la misma forma pero no el mismo tamaño) ni LLA (dos lados y un ángulo no comprendido pueden dar dos triángulos distintos).

## Semejanza

Dos triángulos son **semejantes** ($\sim$) si tienen la misma forma: ángulos iguales y lados proporcionales.

$$\frac{a'}{a} = \frac{b'}{b} = \frac{c'}{c} = k$$

| Criterio | Condición |
|---|---|
| AA | dos ángulos iguales |
| LAL | dos lados proporcionales y el ángulo comprendido igual |
| LLL | los tres lados proporcionales |

Si la razón de semejanza es $k$:

| Magnitud | Razón |
|---|---|
| Longitudes (lados, alturas, perímetro) | $k$ |
| Áreas | $k^2$ |
| Volúmenes (en cuerpos semejantes) | $k^3$ |

### Teorema de Tales

Si varias rectas paralelas cortan a dos transversales, los segmentos que determinan en una son **proporcionales** a los que determinan en la otra.

En un triángulo: una recta paralela a un lado, que corta a los otros dos en $D$ y $E$, forma un triángulo semejante al original:

$$\frac{AD}{AB} = \frac{AE}{AC} = \frac{DE}{BC}$$

Caso particular: el segmento que une los **puntos medios** de dos lados es paralelo al tercero y mide la mitad.

## Triángulo rectángulo

Los lados que forman el ángulo recto son los **catetos** ($a$, $b$); el opuesto es la **hipotenusa** ($c$).

**Teorema de Pitágoras:**

$$a^2 + b^2 = c^2$$

*Demostración.* Se arma un cuadrado de lado $a + b$ con cuatro copias del triángulo en las esquinas; en el centro queda un cuadrado de lado $c$. Igualando áreas:

$$(a + b)^2 = 4 \cdot \frac{ab}{2} + c^2 \;\Longrightarrow\; a^2 + 2ab + b^2 = 2ab + c^2 \;\Longrightarrow\; a^2 + b^2 = c^2 \quad\blacksquare$$

El **recíproco** también vale: si $a^2 + b^2 = c^2$, el triángulo es rectángulo. Además, si $c$ es el lado mayor:

- $c^2 < a^2 + b^2$: acutángulo.
- $c^2 > a^2 + b^2$: obtusángulo.

**Ternas pitagóricas** (enteros que cumplen el teorema): $(3,4,5)$, $(5,12,13)$, $(8,15,17)$, $(7,24,25)$ y sus múltiplos.

**Triángulos notables:**

| Ángulos | Lados |
|---|---|
| $45^\circ$–$45^\circ$–$90^\circ$ | $1 : 1 : \sqrt{2}$ |
| $30^\circ$–$60^\circ$–$90^\circ$ | $1 : \sqrt{3} : 2$ |

**Altura sobre la hipotenusa.** Si $h$ divide a la hipotenusa en las proyecciones $m$ y $n$ de los catetos:

$$h^2 = m\,n, \qquad a^2 = m\,c, \qquad b^2 = n\,c$$

## Rectas y puntos notables

| Recta | Definición | Punto de corte | Propiedad |
|---|---|---|---|
| Mediana | une un vértice con el punto medio del lado opuesto | **baricentro** $G$ | centro de gravedad; divide a cada mediana en razón $2:1$ |
| Mediatriz | perpendicular a un lado por su punto medio | **circuncentro** $O$ | equidista de los vértices; centro de la circunferencia circunscrita |
| Bisectriz | divide un ángulo en dos iguales | **incentro** $I$ | equidista de los lados; centro de la circunferencia inscrita |
| Altura | perpendicular desde un vértice al lado opuesto | **ortocentro** $H$ | — |

El baricentro, el circuncentro y el ortocentro están alineados en la **recta de Euler**, con $HG = 2\,GO$. En un triángulo equilátero los cuatro puntos coinciden.

Con coordenadas, el baricentro es el promedio de los vértices:

$$G = \left( \frac{x_A + x_B + x_C}{3},\; \frac{y_A + y_B + y_C}{3} \right)$$

**Teorema de la bisectriz.** La bisectriz del ángulo $A$ divide al lado opuesto en segmentos proporcionales a los lados adyacentes: $\dfrac{BD}{DC} = \dfrac{c}{b}$.

## Área

$$A = \frac{b \cdot h}{2}$$

| Datos | Fórmula |
|---|---|
| Dos lados y el ángulo comprendido | $A = \tfrac{1}{2}\,a\,b\,\operatorname{sen}\gamma$ |
| Tres lados (Herón), con $s = \tfrac{a+b+c}{2}$ | $A = \sqrt{s(s-a)(s-b)(s-c)}$ |
| Radio inscrito $r$ | $A = r \cdot s$ |
| Radio circunscrito $R$ | $A = \dfrac{abc}{4R}$ |
| Equilátero de lado $\ell$ | $A = \dfrac{\sqrt{3}}{4}\,\ell^2$ |
| Vértices con coordenadas | $A = \tfrac{1}{2}\,\lvert x_A(y_B - y_C) + x_B(y_C - y_A) + x_C(y_A - y_B) \rvert$ |

## Triángulos cualesquiera

**Teorema del seno:**

$$\frac{a}{\operatorname{sen}\alpha} = \frac{b}{\operatorname{sen}\beta} = \frac{c}{\operatorname{sen}\gamma} = 2R$$

**Teorema del coseno**, que generaliza a Pitágoras:

$$c^2 = a^2 + b^2 - 2ab\cos\gamma$$

| Datos conocidos | Herramienta |
|---|---|
| Dos ángulos y un lado | suma de ángulos y teorema del seno |
| Dos lados y el ángulo comprendido | teorema del coseno |
| Tres lados | teorema del coseno, despejando el ángulo |
| Dos lados y un ángulo no comprendido | teorema del seno; puede haber 0, 1 o 2 soluciones |

> [!NOTE]
> Un poste proyecta una sombra de $4{,}5\ \text{m}$. En el mismo momento, una vara vertical de $1{,}2\ \text{m}$ proyecta una sombra de $0{,}9\ \text{m}$. ¿Cuánto mide el poste?
>
> Los rayos del sol son paralelos, así que los dos triángulos rectángulos (objeto, sombra, rayo) tienen los mismos ángulos: son semejantes por AA.
>
> $$\frac{h}{4{,}5} = \frac{1{,}2}{0{,}9} \;\Longrightarrow\; h = 4{,}5 \cdot \frac{1{,}2}{0{,}9} = 6\ \text{m}$$

> [!NOTE]
> Hallar el área de un triángulo de lados 13, 14 y 15.
>
> Semiperímetro: $s = (13 + 14 + 15)/2 = 21$. Por Herón:
>
> $$A = \sqrt{21 \cdot 8 \cdot 7 \cdot 6} = \sqrt{7056} = 84$$
>
> La altura sobre el lado 14 es $h = 2A/14 = 12$, y efectivamente divide al triángulo en dos rectángulos con ternas $(5,12,13)$ y $(9,12,15)$.

> [!TIP]
> Ante un problema de triángulos: marcá todo lo que es igual, buscá un par de triángulos congruentes o semejantes, y recién después escribí ecuaciones.
