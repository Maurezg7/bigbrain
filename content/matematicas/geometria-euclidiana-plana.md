+++
title = "Geometría euclidiana plana"
summary = "Los fundamentos de la geometría: puntos, rectas y ángulos, los postulados de Euclides, rectas paralelas cortadas por una transversal, lugares geométricos y demostraciones."
branch = "Geometría y trigonometría"
order = 6
level = "Básico"
tags = ["geometría", "Euclides", "ángulos", "paralelas", "demostración"]
+++

## El método axiomático

La geometría euclidiana parte de unos pocos **términos primitivos** (punto, recta, plano), que no se definen, y de **postulados**, que se aceptan sin demostración. Todo lo demás, los **teoremas**, se deduce de ellos. Euclides lo sistematizó en los *Elementos*, hacia el 300 a. C.

Los cinco postulados:

1. Por dos puntos distintos pasa una única recta.
2. Un segmento se puede prolongar indefinidamente.
3. Dado un centro y un radio, se puede trazar una circunferencia.
4. Todos los ángulos rectos son iguales.
5. Por un punto exterior a una recta pasa **una única paralela** a ella.

El quinto, en esta forma debida a Playfair, es el que distingue a la geometría euclidiana de las no euclidianas.

## Elementos básicos

| Objeto | Descripción | Notación |
|---|---|---|
| Punto | posición sin dimensión | $A$ |
| Recta | infinita en ambos sentidos | $\overleftrightarrow{AB}$ |
| Semirrecta | origen en $A$, pasa por $B$ | $\overrightarrow{AB}$ |
| Segmento | parte de recta entre $A$ y $B$ | $\overline{AB}$ |
| Longitud | medida del segmento | $AB$ |
| Ángulo | dos semirrectas con origen común (vértice) | $\angle ABC$ |

Dos figuras son **congruentes** ($\cong$) si tienen la misma forma y tamaño: una se superpone con la otra mediante un movimiento rígido.

## Ángulos

Un giro completo mide $360^\circ = 2\pi\ \text{rad}$.

| Tipo | Medida |
|---|---|
| Agudo | $0^\circ < \alpha < 90^\circ$ |
| Recto | $\alpha = 90^\circ$ |
| Obtuso | $90^\circ < \alpha < 180^\circ$ |
| Llano | $\alpha = 180^\circ$ |
| Cóncavo | $180^\circ < \alpha < 360^\circ$ |

| Relación | Condición |
|---|---|
| Complementarios | $\alpha + \beta = 90^\circ$ |
| Suplementarios | $\alpha + \beta = 180^\circ$ |
| Adyacentes | comparten vértice y un lado, y sus otros lados forman una recta: son suplementarios |
| Opuestos por el vértice | formados por dos rectas que se cortan: son **iguales** |

La **bisectriz** de un ángulo es la semirrecta que lo divide en dos ángulos iguales.

## Rectas en el plano

Dos rectas del plano son **secantes** (un punto común), **paralelas** (ninguno) o **coincidentes**. Son **perpendiculares** si se cortan formando ángulos rectos.

- $r \parallel s$: paralelas.
- $r \perp s$: perpendiculares.

La **mediatriz** de un segmento es la recta perpendicular que pasa por su punto medio.

### Paralelas cortadas por una transversal

Una transversal que corta a dos rectas forma ocho ángulos. Si las rectas son **paralelas**:

| Par de ángulos | Posición | Relación |
|---|---|---|
| Correspondientes | mismo lado de la transversal, misma posición respecto de cada recta | iguales |
| Alternos internos | lados opuestos, entre las paralelas | iguales |
| Alternos externos | lados opuestos, fuera de las paralelas | iguales |
| Conjugados internos | mismo lado, entre las paralelas | suplementarios |

El recíproco también vale: si un par de ángulos alternos internos es igual, las rectas son paralelas. Es el criterio habitual para **demostrar** paralelismo.

## Distancias

- Entre dos puntos: la longitud del segmento que los une.
- De un punto a una recta: la longitud del segmento **perpendicular**; es la menor de todas.
- Entre dos rectas paralelas: la distancia de cualquier punto de una a la otra; es constante.

**Desigualdad triangular.** Para tres puntos cualesquiera:

$$AC \le AB + BC$$

con igualdad solo si $B$ está en el segmento $\overline{AC}$. El camino más corto entre dos puntos es el segmento.

## Lugares geométricos

Un **lugar geométrico** es el conjunto de todos los puntos que cumplen una condición.

| Condición | Lugar geométrico |
|---|---|
| Equidistar de dos puntos $A$ y $B$ | mediatriz de $\overline{AB}$ |
| Equidistar de los lados de un ángulo | bisectriz |
| Estar a distancia $r$ de un punto $O$ | circunferencia de centro $O$ y radio $r$ |
| Estar a distancia $d$ de una recta | dos rectas paralelas a ella |
| Equidistar de dos rectas paralelas | la paralela media |
| Ver un segmento $\overline{AB}$ bajo ángulo recto | circunferencia de diámetro $\overline{AB}$ |

## Construcciones con regla y compás

Las construcciones clásicas usan solo una regla sin marcas y un compás.

**Mediatriz de $\overline{AB}$.** Con centro en $A$ y luego en $B$, y un mismo radio mayor que la mitad de $AB$, se trazan dos arcos. La recta por los dos puntos donde se cortan es la mediatriz.

**Bisectriz de un ángulo.** Con centro en el vértice se traza un arco que corta a los lados en $P$ y $Q$. Con centro en $P$ y en $Q$ y un mismo radio, dos arcos se cortan en $R$. La semirrecta desde el vértice por $R$ es la bisectriz.

Tres problemas célebres resultaron **imposibles** con regla y compás: trisecar un ángulo cualquiera, duplicar el cubo y cuadrar el círculo. Se demostró recién en el siglo XIX, con álgebra.

## Cómo se demuestra

Una demostración encadena afirmaciones, cada una justificada por una definición, un postulado o un teorema anterior.

**Teorema.** Los ángulos opuestos por el vértice son iguales.

*Demostración.* Dos rectas se cortan formando los ángulos consecutivos $\alpha$, $\beta$, $\gamma$. Como $\alpha$ y $\beta$ son adyacentes, $\alpha + \beta = 180^\circ$. Como $\beta$ y $\gamma$ también, $\beta + \gamma = 180^\circ$. Restando, $\alpha = \gamma$. $\blacksquare$

| Método | Idea |
|---|---|
| Directo | de la hipótesis a la tesis, paso a paso |
| Por el absurdo | suponer falsa la tesis y llegar a una contradicción |
| Por el contrarrecíproco | probar «no tesis ⟹ no hipótesis» |
| Contraejemplo | un solo caso basta para refutar una afirmación general |

> [!WARNING]
> Un dibujo ayuda a pensar, pero **no demuestra**. Que dos segmentos «se vean» iguales en la figura no es un argumento.

> [!NOTE]
> Dos rectas paralelas son cortadas por una transversal. Un ángulo mide $3x + 10^\circ$ y su conjugado interno mide $2x + 20^\circ$. Hallar ambos.
>
> Los conjugados internos son suplementarios:
>
> $$(3x + 10^\circ) + (2x + 20^\circ) = 180^\circ \;\Longrightarrow\; 5x = 150^\circ \;\Longrightarrow\; x = 30^\circ$$
>
> Los ángulos miden $100^\circ$ y $80^\circ$. Verificación: $100^\circ + 80^\circ = 180^\circ$.

> [!TIP]
> En casi todo problema de ángulos, el primer paso es buscar paralelas y una transversal: aparecen ángulos iguales que no estaban a la vista.
