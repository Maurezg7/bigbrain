+++
title = "Circunferencia y círculo"
summary = "Elementos de la circunferencia, ángulos central e inscrito, tangentes, cuerdas, potencia de un punto, cuadriláteros cíclicos, longitud de arco y áreas de sector y segmento."
branch = "Geometría y trigonometría"
order = 8
level = "Intermedio"
tags = ["circunferencia", "círculo", "ángulo inscrito", "tangente", "arco"]
+++

## Definiciones

La **circunferencia** de centro $O$ y radio $r$ es el conjunto de los puntos del plano que están a distancia $r$ de $O$. El **círculo** es la región que encierra, borde incluido.

| Elemento | Definición |
|---|---|
| Radio | segmento del centro a un punto de la circunferencia |
| Cuerda | segmento que une dos puntos de la circunferencia |
| Diámetro | cuerda que pasa por el centro; mide $d = 2r$ |
| Arco | parte de la circunferencia entre dos puntos |
| Secante | recta que corta a la circunferencia en dos puntos |
| Tangente | recta que la toca en un solo punto |
| Sector | región entre dos radios y un arco |
| Segmento circular | región entre una cuerda y su arco |
| Corona | región entre dos circunferencias concéntricas |

## Longitud y área

$$L = 2\pi r, \qquad A = \pi r^2$$

El número $\pi \approx 3{,}14159$ es la razón entre la longitud de cualquier circunferencia y su diámetro. Es irracional y trascendente.

Con el ángulo central $\theta$ **en radianes**:

| Magnitud | Fórmula |
|---|---|
| Longitud de arco | $s = r\,\theta$ |
| Área del sector | $A = \tfrac{1}{2}\,r^2\,\theta$ |
| Longitud de la cuerda | $c = 2r\,\operatorname{sen}\dfrac{\theta}{2}$ |
| Área del segmento circular | $A = \tfrac{1}{2}\,r^2\,(\theta - \operatorname{sen}\theta)$ |
| Área de la corona | $A = \pi\,(R^2 - r^2)$ |

En grados, $s = 2\pi r \cdot \dfrac{\alpha}{360^\circ}$ y $A = \pi r^2 \cdot \dfrac{\alpha}{360^\circ}$. Un **radián** es el ángulo cuyo arco mide igual que el radio: $180^\circ = \pi\ \text{rad}$.

## Cuerdas

- La perpendicular desde el centro a una cuerda la corta en su **punto medio**.
- La mediatriz de toda cuerda pasa por el centro.
- Cuerdas iguales equidistan del centro; a mayor cuerda, menor distancia.

Si una cuerda de longitud $c$ está a distancia $d$ del centro:

$$r^2 = d^2 + \left(\frac{c}{2}\right)^2$$

Esto permite hallar el centro de una circunferencia: es la intersección de las mediatrices de dos cuerdas. Por tres puntos no alineados pasa una única circunferencia.

## Ángulos en la circunferencia

| Ángulo | Vértice | Medida |
|---|---|---|
| Central | en el centro | igual al arco que abarca |
| Inscrito | sobre la circunferencia; lados secantes | **mitad** del arco que abarca |
| Semiinscrito | sobre la circunferencia; un lado tangente | mitad del arco que abarca |
| Interior | dentro del círculo | semisuma de los arcos que abarcan él y su opuesto |
| Exterior | fuera del círculo | semidiferencia de los arcos que abarca |

**Teorema del ángulo inscrito.** Un ángulo inscrito mide la mitad del central que abarca el mismo arco.

*Demostración (caso en que un lado es diámetro).* Sea el ángulo inscrito $\angle APB$ con $\overline{PA}$ diámetro. El triángulo $OPB$ es isósceles ($OP = OB = r$), así que sus ángulos en $P$ y en $B$ valen ambos $\alpha$. El ángulo central $\angle AOB$ es exterior a ese triángulo, de modo que vale $\alpha + \alpha = 2\alpha$. Los otros casos se reducen a este trazando el diámetro por $P$. $\blacksquare$

Consecuencias:

- Todos los ángulos inscritos que abarcan el **mismo arco** son iguales.
- **Teorema de Tales (del semicírculo):** todo ángulo inscrito que abarca un diámetro es **recto**.
- Recíprocamente, la hipotenusa de un triángulo rectángulo es diámetro de su circunferencia circunscrita, y la mediana sobre la hipotenusa mide la mitad de ella.

## Tangentes

- La tangente es **perpendicular al radio** en el punto de contacto.
- Desde un punto exterior $P$ se pueden trazar dos tangentes, y los dos segmentos hasta los puntos de contacto son **iguales**.
- La recta $\overline{PO}$ es bisectriz del ángulo que forman.

La longitud de la tangente desde un punto a distancia $d$ del centro es

$$t = \sqrt{d^2 - r^2}$$

### Posiciones relativas

| Recta y circunferencia (distancia $d$ del centro a la recta) | Puntos comunes |
|---|---|
| $d > r$: exterior | 0 |
| $d = r$: tangente | 1 |
| $d < r$: secante | 2 |

| Dos circunferencias (distancia $d$ entre centros, $R \ge r$) | Posición |
|---|---|
| $d > R + r$ | exteriores |
| $d = R + r$ | tangentes exteriores |
| $R - r < d < R + r$ | secantes |
| $d = R - r$ | tangentes interiores |
| $d < R - r$ | una interior a la otra |
| $d = 0$ | concéntricas |

## Potencia de un punto

Si por un punto $P$ se traza una recta que corta a la circunferencia en $A$ y $B$, el producto $PA \cdot PB$ **no depende de la recta**. Ese valor constante es la potencia de $P$:

$$PA \cdot PB = \lvert d^2 - r^2 \rvert$$

| Caso | Relación |
|---|---|
| Dos cuerdas que se cortan en $P$ interior | $PA \cdot PB = PC \cdot PD$ |
| Dos secantes desde $P$ exterior | $PA \cdot PB = PC \cdot PD$ |
| Secante y tangente desde $P$ exterior | $PT^2 = PA \cdot PB$ |

Se demuestra por semejanza de triángulos, usando ángulos inscritos iguales.

## Polígonos inscritos y circunscritos

Un polígono está **inscrito** si todos sus vértices están en la circunferencia, y **circunscrito** si todos sus lados son tangentes a ella.

- Todo triángulo tiene circunferencia circunscrita (radio $R$) e inscrita (radio $r$):

$$R = \frac{abc}{4A}, \qquad r = \frac{A}{s}$$

donde $A$ es el área y $s$ el semiperímetro.

- Un cuadrilátero es **cíclico** (inscribible) si y solo si sus ángulos opuestos suman $180^\circ$.
- **Teorema de Ptolomeo:** en un cuadrilátero cíclico $ABCD$, $\;AC \cdot BD = AB \cdot CD + AD \cdot BC$.
- Un cuadrilátero es circunscribible si y solo si las sumas de lados opuestos son iguales (teorema de Pitot).

## Ecuación

En coordenadas, la circunferencia de centro $(h, k)$ y radio $r$ es

$$(x - h)^2 + (y - k)^2 = r^2$$

y en forma paramétrica, $x = h + r\cos t$, $y = k + r\,\operatorname{sen} t$, con $0 \le t < 2\pi$.

> [!NOTE]
> Una cuerda de $24\ \text{cm}$ está a $5\ \text{cm}$ del centro. Hallar el radio y el área del segmento circular menor.
>
> Radio: $r = \sqrt{5^2 + 12^2} = 13\ \text{cm}$.
>
> Ángulo central: $\operatorname{sen}(\theta/2) = 12/13$, de donde $\theta/2 \approx 1{,}1760\ \text{rad}$ y $\theta \approx 2{,}3520\ \text{rad}$.
>
> $\operatorname{sen}\theta = 2 \cdot \tfrac{12}{13} \cdot \tfrac{5}{13} = \tfrac{120}{169} \approx 0{,}7101$.
>
> $$A = \tfrac{1}{2} \cdot 169 \cdot (2{,}3520 - 0{,}7101) \approx 138{,}7\ \text{cm}^2$$

> [!NOTE]
> Desde un punto $P$ se traza una tangente de longitud $6$ y una secante que corta a la circunferencia en $A$ y $B$, con $PA = 4$. Hallar $AB$.
>
> Por potencia de un punto: $PT^2 = PA \cdot PB$, es decir $36 = 4 \cdot PB$, así que $PB = 9$ y $AB = PB - PA = 5$.

> [!TIP]
> En problemas de circunferencias, trazá siempre los radios a los puntos importantes: aparecen triángulos isósceles y ángulos rectos con las tangentes.
