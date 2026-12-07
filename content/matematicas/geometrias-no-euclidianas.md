+++
title = "Geometrías no euclidianas"
summary = "Qué ocurre al cambiar el postulado de las paralelas: geometría esférica e hiperbólica, curvatura, suma de ángulos de un triángulo, geodésicas y la geometría del espacio físico."
branch = "Geometría y trigonometría"
order = 13
level = "Avanzado"
tags = ["geometría no euclidiana", "geometría esférica", "geometría hiperbólica", "curvatura", "geodésicas"]
+++

## El problema del quinto postulado

Durante dos mil años se intentó **demostrar** el postulado de las paralelas a partir de los otros cuatro, porque parecía menos evidente que el resto. Todos los intentos fallaron.

En el siglo XIX, Gauss, Bolyai y Lobachevski llegaron por separado a la conclusión contraria: se puede **negar** ese postulado y obtener una geometría tan coherente como la de Euclides. El quinto postulado es **independiente** de los demás.

Dada una recta $r$ y un punto $P$ exterior, ¿cuántas paralelas a $r$ pasan por $P$?

| Geometría | Paralelas por $P$ | Suma de ángulos de un triángulo | Curvatura |
|---|---|---|---|
| **Euclidiana** | exactamente una | $= 180^\circ$ | $K = 0$ |
| **Elíptica** (esférica) | ninguna | $> 180^\circ$ | $K > 0$ |
| **Hiperbólica** | infinitas | $< 180^\circ$ | $K < 0$ |

## Geodésicas

En una superficie curva no hay rectas. Su papel lo cumplen las **geodésicas**: las curvas de menor longitud entre dos puntos cercanos, las «más rectas posibles» dentro de la superficie.

| Superficie | Geodésicas |
|---|---|
| Plano | rectas |
| Esfera | circunferencias máximas |
| Cilindro | hélices, rectas y circunferencias |

## Geometría esférica

El modelo es la superficie de una esfera de radio $R$.

- Las «rectas» son las **circunferencias máximas**: las que tienen el mismo centro que la esfera, como el ecuador y los meridianos. Los paralelos geográficos (salvo el ecuador) **no** lo son.
- Dos circunferencias máximas siempre se cortan, en dos puntos opuestos: **no hay paralelas**.
- Las «rectas» son cerradas y de longitud finita, $2\pi R$.
- Por dos puntos opuestos (antípodas) pasan infinitas «rectas».

### Triángulos esféricos

Sus lados son arcos de circunferencia máxima. La suma de sus ángulos **excede** $180^\circ$, y el exceso es proporcional al área (teorema de Girard):

$$A = R^2\,(\alpha + \beta + \gamma - \pi)$$

con los ángulos en radianes. Un triángulo con un vértice en el polo y dos sobre el ecuador, separados $90^\circ$ de longitud, tiene **tres ángulos rectos**: suman $270^\circ$ y ocupa un octavo de la esfera.

Consecuencias que no ocurren en el plano:

- No existen triángulos semejantes de distinto tamaño: los ángulos determinan el tamaño.
- Los triángulos chicos son casi euclidianos, porque el exceso tiende a cero.

Con los lados $a$, $b$, $c$ medidos como ángulos desde el centro:

| Teorema | Fórmula |
|---|---|
| Coseno | $\cos c = \cos a \cos b + \operatorname{sen} a\,\operatorname{sen} b\,\cos\gamma$ |
| Seno | $\dfrac{\operatorname{sen} a}{\operatorname{sen}\alpha} = \dfrac{\operatorname{sen} b}{\operatorname{sen}\beta} = \dfrac{\operatorname{sen} c}{\operatorname{sen}\gamma}$ |
| Pitágoras ($\gamma = 90^\circ$) | $\cos c = \cos a \cos b$ |

### Navegación

La ruta más corta entre dos ciudades es el arco de circunferencia máxima (**ortodrómica**). Por eso los vuelos entre continentes del hemisferio norte pasan por latitudes altas, aunque en un mapa plano parezca un rodeo.

La distancia entre dos puntos de latitudes $\varphi_1, \varphi_2$ y diferencia de longitud $\Delta\lambda$ sale del teorema del coseno:

$$d = R \arccos\left( \operatorname{sen}\varphi_1 \operatorname{sen}\varphi_2 + \cos\varphi_1 \cos\varphi_2 \cos\Delta\lambda \right)$$

con $R \approx 6371\ \text{km}$ para la Tierra.

Ningún mapa plano puede representar la esfera sin deformar: es consecuencia del **teorema egregio** de Gauss. Cada proyección elige qué conservar: la de Mercator conserva ángulos y deforma áreas; otras conservan áreas y deforman formas.

## Geometría hiperbólica

Por un punto exterior a una recta pasan **infinitas** rectas que no la cortan. No se puede realizar completa como una superficie común del espacio, así que se estudia con **modelos**.

**Disco de Poincaré.** El plano hiperbólico es el interior de un círculo.

- Las «rectas» son los diámetros y los arcos de circunferencia **perpendiculares** al borde.
- El borde está infinitamente lejos: las distancias crecen sin límite al acercarse a él.
- El modelo es **conforme**: los ángulos se ven como son, aunque las distancias no.

Los grabados *Límite circular* de M. C. Escher son teselados de este disco: todas las figuras tienen el mismo tamaño hiperbólico, aunque se vean cada vez más chicas hacia el borde.

Propiedades:

- La suma de los ángulos de un triángulo es **menor** que $180^\circ$, y el defecto da el área:

$$A = \frac{\pi - (\alpha + \beta + \gamma)}{\lvert K \rvert}$$

- El área de un triángulo está **acotada**: nunca supera $\pi / \lvert K \rvert$.
- Tampoco hay triángulos semejantes de distinto tamaño.
- La longitud de una circunferencia crece **exponencialmente** con el radio: para $K = -1$, $L = 2\pi \operatorname{senh} r$, mayor que $2\pi r$.

Superficies con curvatura negativa aparecen en una silla de montar, en las hojas de una lechuga rizada o en un coral: tienen «demasiada» superficie para caber planas.

## Curvatura

La **curvatura de Gauss** $K$ de una superficie en un punto es el producto de sus dos curvaturas principales (la máxima y la mínima de las secciones normales):

$$K = k_1\,k_2$$

| Superficie | Curvatura |
|---|---|
| Plano | $K = 0$ |
| Esfera de radio $R$ | $K = 1/R^2$ |
| Cilindro | $K = 0$ (una curvatura principal es nula) |
| Silla de montar | $K < 0$ |

**Teorema egregio.** La curvatura de Gauss es **intrínseca**: se puede determinar midiendo distancias y ángulos dentro de la superficie, sin salir de ella. Un habitante de la superficie puede saber si su mundo es curvo sumando los ángulos de un triángulo grande.

Por eso un cilindro se puede desenrollar en un plano sin deformarlo (ambos tienen $K = 0$) y una esfera no. Es también la razón por la que una porción de pizza se sostiene rígida al curvarla en una dirección.

**Teorema de Gauss-Bonnet.** Para un triángulo geodésico:

$$\alpha + \beta + \gamma - \pi = \iint_T K\,dA$$

Reúne los tres casos: exceso positivo, nulo o negativo según el signo de la curvatura. Para una superficie cerrada, la curvatura total es $2\pi\chi$, donde $\chi = V - A + C$ es la característica de Euler: un vínculo entre geometría y topología.

## La geometría del espacio físico

Riemann generalizó estas ideas a espacios de cualquier dimensión con curvatura variable. Einstein usó esa geometría en la **relatividad general** (1915): la materia y la energía curvan el espaciotiempo, y los cuerpos en caída libre siguen sus geodésicas.

| Fenómeno | Explicación geométrica |
|---|---|
| Desviación de la luz cerca del Sol | la luz sigue geodésicas de un espaciotiempo curvo |
| Precesión del perihelio de Mercurio | la órbita no es una elipse cerrada |
| Lentes gravitacionales | galaxias que deforman la imagen de objetos más lejanos |
| Corrección de los relojes del GPS | el tiempo transcurre distinto según la gravedad y la velocidad |

Cuál es la geometría del universo a gran escala es una pregunta **experimental**: las mediciones cosmológicas indican que es plana, dentro del margen de error.

La lección de fondo es sobre las matemáticas: los postulados no son verdades evidentes sobre el mundo, sino **reglas de un sistema**. Cada sistema coherente es legítimo, y decidir cuál describe la realidad le corresponde a la física.

> [!NOTE]
> Un triángulo sobre la Tierra tiene ángulos de $70^\circ$, $80^\circ$ y $50^\circ$. ¿Qué área ocupa?
>
> La suma es $200^\circ$: el exceso es $20^\circ = \pi/9\ \text{rad} \approx 0{,}349$. Por el teorema de Girard:
>
> $$A = R^2 \cdot 0{,}349 = 6371^2 \cdot 0{,}349 \approx 1{,}42 \cdot 10^7\ \text{km}^2$$
>
> Es cerca del $2{,}8\ \%$ de la superficie terrestre, algo menos que el área de América del Sur. Un triángulo del tamaño de una ciudad tendría un exceso imperceptible: por eso la geometría de Euclides funciona en la vida diaria.

> [!NOTE]
> Hallar la distancia entre Salta ($24{,}8^\circ$ S, $65{,}4^\circ$ O) y Buenos Aires ($34{,}6^\circ$ S, $58{,}4^\circ$ O).
>
> $\varphi_1 = -24{,}8^\circ$, $\varphi_2 = -34{,}6^\circ$, $\Delta\lambda = 7{,}0^\circ$.
>
> $$\cos\frac{d}{R} = (0{,}4195)(0{,}5678) + (0{,}9078)(0{,}8231)(0{,}9925) \approx 0{,}2382 + 0{,}7416 = 0{,}9798$$
>
> $d/R = \arccos(0{,}9798) \approx 0{,}2013\ \text{rad}$, y $d \approx 6371 \cdot 0{,}2013 \approx 1280\ \text{km}$.

> [!TIP]
> La prueba más simple para saber en qué geometría estás: sumá los ángulos de un triángulo. Más de $180^\circ$, curvatura positiva; menos, negativa; exactamente $180^\circ$, plana.
