+++
title = "Geometría del espacio: cuerpos, áreas y volúmenes"
summary = "Rectas y planos en el espacio, poliedros y fórmula de Euler, prismas, pirámides, cilindros, conos y esferas, principio de Cavalieri, troncos y sólidos de revolución."
branch = "Geometría y trigonometría"
order = 10
level = "Intermedio"
tags = ["geometría del espacio", "volumen", "poliedros", "esfera", "Cavalieri"]
+++

## Rectas y planos en el espacio

En el espacio aparecen posiciones que no existen en el plano.

| Objetos | Posiciones posibles |
|---|---|
| Dos rectas | secantes, paralelas, coincidentes o **alabeadas** (no se cortan ni son paralelas) |
| Recta y plano | secante (un punto), paralela, o contenida |
| Dos planos | secantes (en una recta), paralelos o coincidentes |

Un plano queda determinado por tres puntos no alineados, por una recta y un punto exterior, o por dos rectas secantes o paralelas.

- Una recta es **perpendicular a un plano** si lo es a dos rectas secantes de ese plano.
- El **ángulo diedro** entre dos planos se mide en un plano perpendicular a su recta de intersección.
- **Teorema de las tres perpendiculares:** si $\overline{PA}$ es perpendicular a un plano y $\overline{AB}$ es perpendicular a una recta $r$ del plano, entonces $\overline{PB}$ también es perpendicular a $r$.

## Poliedros

Un **poliedro** es un cuerpo limitado por caras planas poligonales. Tiene **caras** ($C$), **aristas** ($A$) y **vértices** ($V$).

**Fórmula de Euler**, para todo poliedro convexo:

$$V - A + C = 2$$

### Los cinco sólidos platónicos

Un poliedro es **regular** si sus caras son polígonos regulares iguales y en cada vértice concurre el mismo número de caras. Solo existen cinco:

| Poliedro | Caras | $C$ | $V$ | $A$ | Volumen (arista $a$) |
|---|---|---|---|---|---|
| Tetraedro | triángulos | 4 | 4 | 6 | $\dfrac{\sqrt{2}}{12}\,a^3$ |
| Cubo (hexaedro) | cuadrados | 6 | 8 | 12 | $a^3$ |
| Octaedro | triángulos | 8 | 6 | 12 | $\dfrac{\sqrt{2}}{3}\,a^3$ |
| Dodecaedro | pentágonos | 12 | 20 | 30 | $\dfrac{15 + 7\sqrt{5}}{4}\,a^3$ |
| Icosaedro | triángulos | 20 | 12 | 30 | $\dfrac{5(3 + \sqrt{5})}{12}\,a^3$ |

Son solo cinco porque en cada vértice deben concurrir al menos tres caras y la suma de sus ángulos debe ser **menor** que $360^\circ$: con triángulos equiláteros caben 3, 4 o 5; con cuadrados, 3; con pentágonos, 3; con hexágonos, tres ya suman $360^\circ$.

## Prismas y cilindros

Un **prisma** tiene dos bases poligonales iguales y paralelas, y caras laterales que son paralelogramos. Es **recto** si las aristas laterales son perpendiculares a las bases.

$$V = A_{\text{base}} \cdot h$$

| Cuerpo | Volumen | Área total |
|---|---|---|
| Cubo de arista $a$ | $a^3$ | $6a^2$ |
| Paralelepípedo recto $a \times b \times c$ | $abc$ | $2(ab + bc + ca)$ |
| Prisma recto | $A_b\,h$ | $2A_b + P_b\,h$ |
| Cilindro circular recto | $\pi r^2 h$ | $2\pi r^2 + 2\pi r h$ |

La diagonal de un paralelepípedo recto es $d = \sqrt{a^2 + b^2 + c^2}$; la del cubo, $a\sqrt{3}$.

El área lateral del cilindro, $2\pi r h$, es la del rectángulo que se obtiene al desenrollarlo.

## Pirámides y conos

Una **pirámide** tiene una base poligonal y caras laterales triangulares que concurren en el vértice. El **cono** es el caso de base circular.

$$V = \frac{1}{3}\,A_{\text{base}} \cdot h$$

| Cuerpo | Volumen | Área lateral |
|---|---|---|
| Pirámide regular | $\tfrac{1}{3}\,A_b\,h$ | $\tfrac{1}{2}\,P_b\,a_p$, con $a_p$ la apotema lateral |
| Cono circular recto | $\tfrac{1}{3}\,\pi r^2 h$ | $\pi r g$, con $g = \sqrt{r^2 + h^2}$ la generatriz |

El factor $\tfrac{1}{3}$ se puede ver en el cubo: se descompone en tres pirámides iguales de base cuadrada con vértice en una esquina.

### Troncos

Al cortar una pirámide o un cono con un plano paralelo a la base queda un **tronco**. Con bases de áreas $A_1$ y $A_2$ y altura $h$:

$$V = \frac{h}{3}\left(A_1 + A_2 + \sqrt{A_1 A_2}\right)$$

Para el tronco de cono: $V = \dfrac{\pi h}{3}\left(R^2 + Rr + r^2\right)$ y área lateral $\pi (R + r)\,g$.

La sección paralela a la base a distancia $x$ del vértice es semejante a la base con razón $x/h$; su área es $A_b\,(x/h)^2$.

## Esfera

$$V = \frac{4}{3}\,\pi r^3, \qquad A = 4\pi r^2$$

| Parte | Fórmula |
|---|---|
| Casquete de altura $h$ | $V = \dfrac{\pi h^2}{3}(3r - h)$, área $2\pi r h$ |
| Zona esférica de altura $h$ | área $2\pi r h$ |
| Sector esférico | $V = \dfrac{2}{3}\,\pi r^2 h$ |
| Huso de ángulo $\alpha$ (radianes) | área $2 r^2 \alpha$ |

El área de una zona esférica depende solo de su altura, no de dónde esté: es igual a la de la franja correspondiente del cilindro circunscrito. Por eso el área de la esfera, $4\pi r^2$, coincide con el área lateral de ese cilindro, $2\pi r \cdot 2r$.

Arquímedes demostró que esfera y cilindro circunscrito guardan la razón $2:3$, tanto en volumen como en área total.

## Principio de Cavalieri

> Si dos cuerpos tienen la misma altura y todas sus secciones paralelas a la base, a igual altura, tienen la misma área, entonces tienen el **mismo volumen**.

Con él se justifica que un prisma oblicuo tiene el volumen de uno recto de igual base y altura, y se deduce el volumen de la esfera.

**Volumen de la semiesfera.** A altura $z$, la sección de la semiesfera de radio $r$ es un círculo de área $\pi(r^2 - z^2)$. Un cilindro de radio y altura $r$ al que se le quita un cono invertido tiene, a esa altura, una corona de área $\pi r^2 - \pi z^2$. Son iguales, así que

$$V_{\text{semiesfera}} = \pi r^3 - \tfrac{1}{3}\,\pi r^3 = \tfrac{2}{3}\,\pi r^3$$

Con cálculo integral es la misma idea: $V = \displaystyle\int_a^b A(z)\,dz$.

## Sólidos de revolución

Al girar una región plana alrededor de un eje se obtiene un sólido de revolución: el rectángulo genera un cilindro; el triángulo rectángulo, un cono; el semicírculo, una esfera.

**Teoremas de Pappus-Guldin.** Si una figura plana gira alrededor de un eje exterior de su plano:

$$V = 2\pi\,d\,A, \qquad S = 2\pi\,d\,L$$

donde $d$ es la distancia del **centroide** al eje, $A$ el área de la figura y $L$ la longitud de la curva.

Para un **toro**, generado por un círculo de radio $r$ cuyo centro está a distancia $R$ del eje:

$$V = 2\pi R \cdot \pi r^2 = 2\pi^2 R\,r^2, \qquad S = 2\pi R \cdot 2\pi r = 4\pi^2 R\,r$$

## Semejanza y unidades

Si un cuerpo se amplía con factor $k$: las longitudes se multiplican por $k$, las áreas por $k^2$ y los volúmenes por $k^3$.

| Unidad | Equivalencia |
|---|---|
| $1\ \text{m}^3$ | $1000\ \text{dm}^3 = 10^6\ \text{cm}^3$ |
| $1\ \text{L}$ | $1\ \text{dm}^3 = 1000\ \text{cm}^3$ |
| $1\ \text{mL}$ | $1\ \text{cm}^3$ |

La relación entre área y volumen explica por qué los cuerpos chicos se enfrían más rápido: al reducir el tamaño, el volumen (calor almacenado) cae más rápido que la superficie (por donde se pierde).

> [!NOTE]
> Un tanque cilíndrico vertical de $1{,}2\ \text{m}$ de diámetro y $2\ \text{m}$ de alto termina abajo en un cono de $0{,}5\ \text{m}$ de altura. ¿Cuántos litros contiene lleno?
>
> $$V_{\text{cil}} = \pi \cdot 0{,}6^2 \cdot 2 \approx 2{,}262\ \text{m}^3, \qquad V_{\text{cono}} = \tfrac{1}{3}\,\pi \cdot 0{,}6^2 \cdot 0{,}5 \approx 0{,}188\ \text{m}^3$$
>
> Total: $2{,}450\ \text{m}^3 \approx 2450\ \text{L}$.

> [!NOTE]
> Una maqueta a escala $1:50$ de un depósito tiene $240\ \text{cm}^3$ de volumen. ¿Cuál es el volumen real?
>
> El factor es $k = 50$, y los volúmenes escalan con $k^3 = 125\,000$:
>
> $$V = 240 \cdot 125\,000 = 3 \cdot 10^7\ \text{cm}^3 = 30\ \text{m}^3$$

> [!TIP]
> Dos fórmulas cubren casi todo: «base por altura» para los cuerpos que no se afinan, y «un tercio de base por altura» para los que terminan en punta.
