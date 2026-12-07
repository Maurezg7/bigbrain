+++
title = "Cónicas: excentricidad, propiedades y clasificación"
summary = "Las cónicas como secciones de un cono y como lugares geométricos: foco, directriz y excentricidad, propiedades de reflexión, rectas tangentes, forma polar y ecuación general."
branch = "Geometría y trigonometría"
order = 12
level = "Avanzado"
tags = ["cónicas", "elipse", "parábola", "hipérbola", "excentricidad"]
+++

## Secciones de un cono

Las **cónicas** son las curvas que se obtienen al cortar un cono circular de dos hojas con un plano. Según la inclinación del plano:

| Plano de corte | Curva |
|---|---|
| Perpendicular al eje | circunferencia |
| Menos inclinado que la generatriz | elipse |
| Paralelo a una generatriz | parábola |
| Más inclinado que la generatriz (corta las dos hojas) | hipérbola |
| Pasa por el vértice | casos **degenerados**: un punto, una recta o dos rectas |

Las ecuaciones canónicas y sus elementos básicos están en el tema de geometría analítica; acá se estudia lo que las unifica.

## Definición unificada

Dados un punto $F$ (**foco**), una recta $d$ (**directriz**) y un número $e > 0$ (**excentricidad**), la cónica es el conjunto de puntos $P$ tales que

$$\frac{\operatorname{dist}(P, F)}{\operatorname{dist}(P, d)} = e$$

| Excentricidad | Cónica |
|---|---|
| $e = 0$ (caso límite) | circunferencia |
| $0 < e < 1$ | elipse |
| $e = 1$ | parábola |
| $e > 1$ | hipérbola |

## Resumen de cada cónica

| | Elipse | Hipérbola | Parábola |
|---|---|---|---|
| Ecuación canónica | $\dfrac{x^2}{a^2} + \dfrac{y^2}{b^2} = 1$ | $\dfrac{x^2}{a^2} - \dfrac{y^2}{b^2} = 1$ | $y^2 = 4px$ |
| Definición por focos | $PF_1 + PF_2 = 2a$ | $\lvert PF_1 - PF_2 \rvert = 2a$ | $PF = \operatorname{dist}(P, d)$ |
| Distancia focal | $c^2 = a^2 - b^2$ | $c^2 = a^2 + b^2$ | foco en $(p, 0)$ |
| Excentricidad | $e = c/a < 1$ | $e = c/a > 1$ | $e = 1$ |
| Directrices | $x = \pm a/e$ | $x = \pm a/e$ | $x = -p$ |
| Asíntotas | — | $y = \pm \dfrac{b}{a}\,x$ | — |
| Lado recto | $\dfrac{2b^2}{a}$ | $\dfrac{2b^2}{a}$ | $4p$ |

El **lado recto** es la cuerda que pasa por un foco y es perpendicular al eje focal.

La excentricidad mide la forma: una elipse con $e$ cercano a 0 es casi circular; con $e$ cercano a 1 es muy alargada. Todas las parábolas son **semejantes** entre sí, igual que todas las circunferencias.

Una hipérbola es **equilátera** si $a = b$: sus asíntotas son perpendiculares y $e = \sqrt{2}$. Girada $45^\circ$ tiene ecuación $xy = k$.

## Propiedades de reflexión

| Cónica | Propiedad | Aplicación |
|---|---|---|
| Parábola | un rayo paralelo al eje se refleja hacia el **foco** | antenas, faros, concentradores solares, telescopios |
| Elipse | un rayo que sale de un foco se refleja hacia el **otro foco** | galerías de susurros, litotricia |
| Hipérbola | un rayo dirigido a un foco se refleja hacia el otro | telescopios Cassegrain |

Se deben a que la recta tangente forma ángulos iguales con los segmentos que unen el punto con los focos.

## Rectas tangentes

La tangente en un punto $(x_0, y_0)$ **de la curva** se obtiene por **desdoblamiento**: se reemplaza $x^2 \to x_0 x$, $y^2 \to y_0 y$, $x \to \tfrac{x + x_0}{2}$, $y \to \tfrac{y + y_0}{2}$.

| Cónica | Tangente en $(x_0, y_0)$ |
|---|---|
| Circunferencia $x^2 + y^2 = r^2$ | $x_0 x + y_0 y = r^2$ |
| Elipse | $\dfrac{x_0 x}{a^2} + \dfrac{y_0 y}{b^2} = 1$ |
| Hipérbola | $\dfrac{x_0 x}{a^2} - \dfrac{y_0 y}{b^2} = 1$ |
| Parábola $y^2 = 4px$ | $y_0 y = 2p\,(x + x_0)$ |

El mismo resultado sale derivando de forma implícita.

## Parametrizaciones

| Cónica | Ecuaciones paramétricas |
|---|---|
| Circunferencia | $x = r\cos t,\; y = r\,\operatorname{sen} t$ |
| Elipse | $x = a\cos t,\; y = b\,\operatorname{sen} t$ |
| Parábola | $x = p\,t^2,\; y = 2p\,t$ |
| Hipérbola | $x = a\cosh t,\; y = b\,\operatorname{senh} t$ (una rama) |

El área de la elipse es $A = \pi a b$. Su perímetro no tiene fórmula elemental; una buena aproximación, de Ramanujan, es

$$L \approx \pi \left[ 3(a + b) - \sqrt{(3a + b)(a + 3b)} \right]$$

## Forma polar

Con un foco en el origen, las tres cónicas tienen **la misma ecuación**:

$$r = \frac{\ell}{1 + e\cos\theta}$$

donde $\ell$ es el semilado recto ($\ell = b^2/a$ en la elipse y la hipérbola; $\ell = 2p$ en la parábola).

Es la forma que aparece en mecánica: un cuerpo sometido a una fuerza central inversamente proporcional al cuadrado de la distancia describe una cónica con el centro de fuerzas en un foco.

| Energía de la órbita | Trayectoria |
|---|---|
| negativa (cuerpo ligado) | elipse o circunferencia |
| cero | parábola |
| positiva | hipérbola |

**Primera ley de Kepler:** los planetas describen elipses con el Sol en un foco. En una órbita, la distancia mínima es $r_{\min} = a(1 - e)$ y la máxima $r_{\max} = a(1 + e)$.

## Ecuación general

Toda cónica es el conjunto de soluciones de una ecuación de segundo grado:

$$Ax^2 + Bxy + Cy^2 + Dx + Ey + F = 0$$

El **discriminante** $\Delta = B^2 - 4AC$ indica el tipo (salvo casos degenerados):

| Discriminante | Tipo |
|---|---|
| $B^2 - 4AC < 0$ | elipse (circunferencia si $A = C$ y $B = 0$) |
| $B^2 - 4AC = 0$ | parábola |
| $B^2 - 4AC > 0$ | hipérbola |

### Sin término cruzado

Si $B = 0$, los ejes de la cónica son paralelos a los coordenados y se llega a la forma canónica **completando cuadrados**.

### Con término cruzado

Si $B \ne 0$, la cónica está girada. Una rotación de ejes de ángulo $\theta$ elimina el término $xy$:

$$\cot 2\theta = \frac{A - C}{B}$$

con el cambio $x = x'\cos\theta - y'\,\operatorname{sen}\theta$, $\;y = x'\,\operatorname{sen}\theta + y'\cos\theta$.

En lenguaje de álgebra lineal, la parte cuadrática es una **forma cuadrática** con matriz simétrica

$$Q = \begin{pmatrix} A & B/2 \\ B/2 & C \end{pmatrix}$$

Sus **autovectores** dan las direcciones de los ejes de la cónica y sus **autovalores** $\lambda_1, \lambda_2$ son los coeficientes en los ejes girados: $\lambda_1 x'^2 + \lambda_2 y'^2 + \dots = 0$. El signo de $\det Q = -\Delta/4$ decide el tipo.

La cónica es **degenerada** cuando se anula el determinante de la matriz completa:

$$\begin{vmatrix} A & B/2 & D/2 \\ B/2 & C & E/2 \\ D/2 & E/2 & F \end{vmatrix} = 0$$

## Cinco puntos determinan una cónica

La ecuación general tiene seis coeficientes, definidos salvo un factor común: quedan cinco parámetros libres. Por eso, por **cinco puntos** en posición general pasa una única cónica (así como por tres pasa una única circunferencia).

> [!NOTE]
> Identificar y llevar a forma canónica $9x^2 + 4y^2 - 36x + 8y + 4 = 0$.
>
> $B = 0$ y $B^2 - 4AC = -144 < 0$: es una elipse. Completando cuadrados:
>
> $$9(x^2 - 4x + 4) + 4(y^2 + 2y + 1) = -4 + 36 + 4 \;\Longrightarrow\; 9(x - 2)^2 + 4(y + 1)^2 = 36$$
>
> $$\frac{(x - 2)^2}{4} + \frac{(y + 1)^2}{9} = 1$$
>
> Centro $(2, -1)$; semieje mayor $a = 3$ (vertical), menor $b = 2$. $c = \sqrt{9 - 4} = \sqrt{5}$, focos en $(2, -1 \pm \sqrt{5})$, excentricidad $e = \sqrt{5}/3 \approx 0{,}745$.

> [!NOTE]
> Clasificar $xy = 4$ y hallar sus ejes.
>
> $A = C = 0$, $B = 1$: $\Delta = 1 > 0$, hipérbola. $\cot 2\theta = 0$ da $\theta = 45^\circ$. Con $x = \tfrac{x' - y'}{\sqrt{2}}$, $y = \tfrac{x' + y'}{\sqrt{2}}$:
>
> $$xy = \frac{x'^2 - y'^2}{2} = 4 \;\Longrightarrow\; \frac{x'^2}{8} - \frac{y'^2}{8} = 1$$
>
> Es una hipérbola equilátera con $a = b = 2\sqrt{2}$, cuyas asíntotas son los ejes coordenados originales.

> [!NOTE]
> Una antena parabólica tiene $1{,}2\ \text{m}$ de diámetro y $0{,}15\ \text{m}$ de profundidad. ¿Dónde va el receptor?
>
> Con el vértice en el origen, $x^2 = 4py$ pasa por $(0{,}6;\ 0{,}15)$: $0{,}36 = 4p \cdot 0{,}15$, de donde $p = 0{,}6\ \text{m}$. El receptor va en el foco, a $60\ \text{cm}$ del vértice sobre el eje.

> [!TIP]
> Para reconocer una cónica en su ecuación general: primero el signo de $B^2 - 4AC$, después completar cuadrados, y rotar solo si hay término $xy$.
