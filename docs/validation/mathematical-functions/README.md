# Mathematical functions: easing, smooth steps, smooth maximum, regularized powers, splines, Bessel functions, arrays, test sequences

This page covers functions of `TRANSFORM.Math` that other models use to join two laws, to keep a slope finite, to fill
arrays and to excite a system in a test.

## Equations

**Easing** (`Math.Easing`). With the progress $s = (x/\Delta x + 1)/2$ and a shape $f$ with $f(0) = 0$, $f(1) = 1$, the step from `neg` to `pos` is

$$e_{in} = f(s), \qquad e_{out} = 1 - f(1 - s), \qquad e_{inout} = \tfrac12 f(2s) \;\text{ for } s < \tfrac12, \quad 1 - \tfrac12 f(2 - 2s) \;\text{ after}$$

| Family | $f(s)$ | Beyond the ends (easeIn or easeOut / easeInOut) |
| --- | --- | --- |
| Sine | $1 - \cos(\pi s/2)$ | no |
| Quad, Cubic, Quart, Quint | $s^2$, $s^3$, $s^4$, $s^5$ | no |
| Expo | $2^{10 s - 10} - c(s)$ | no |
| Circ | $1 - \sqrt{1 - s^2}$ | no |
| Back | $4 s^3 - 3 s^2$ | 25 % / 12.5 % |
| Elastic | $-2^{10 s - 10} \sin((10 s - b)\,2\pi/p) - c(s)$, $b = 10.75$, $p = 3$ (easeInOut: 11.125 and 4.5) | 37 % / 12 % |

The shapes are those of easings.net, except that Back has the coefficients 4 and 3 in place of 2.70158 and 1.70158, and that the cubic $c(s)$ takes the value
and the slope off that the published Expo and Elastic have at $s = 0$. The slope at the abrupt end of `easeIn` and `easeOut` jumps.

**Smooth steps.** `spliceTanh`: $\tfrac12 (1 + \tanh\tan\frac{\pi x}{2 \Delta x})$ for $|x| < \Delta x$, 0 and 1 outside. `sigmoid` and `spliceSigmoid`:
$1/(1 + e^{-kx})$, which `spliceSigmoid` sets to 0 or 1 within $10^{-9}$ of them. `spliceCosN` and `smoothing_cosN`: the integral of $\cos^n$ from
$-\pi/2$ to $\pi x/\Delta x$, kept within $\pm\pi/2$, over the integral up to $\pi/2$; here $\Delta x$ is the whole width of the step, and `smoothing_cosN` falls from 1 to 0.
The first $n$ derivatives of the step are continuous; both functions declare one, which holds for every $n$ from 1 to 4.

**Smooth maximum and minimum.** With $k = 4/\Delta x$, `smoothMax_exponential` is $\frac1k \ln(e^{k x_1} + e^{k x_2})$ and `smoothMin_exponential` is $-\frac1k \ln(e^{-k x_1} + e^{-k x_2})$: above
the larger and below the smaller value, by $\Delta x \ln 2/4$ where both are equal. With $h = \max(\Delta x - |x_1 - x_2|, 0)$, `smoothMin_quadratic` is $\min(x_1, x_2) - h^2/(4 \Delta x)$ and `smoothMin_cubic`
$\min(x_1, x_2) - h^3/(6 \Delta x^2)$. `smoothMax_splice` and `smoothMin_splice` pass from one value to the other with the step of `spliceTanh`. `clamp` is $\min(\max(x, x_{min}), x_{max})$.

**Regularized powers.** `regExponent_cinterp` is $\mathrm{sign}(x)|x|^z$ for $|x| > \Delta x$ and an odd cubic with the same value and slope at $\Delta x$ inside:
$\left(\frac{3 - z}{2} \Delta x^{z - 1} + \frac{z - 1}{2} \Delta x^{z - 3} x^2\right) x$. `regRoot_cinterp` is the case $z = 1/2$; its slope at zero is $\frac54 \Delta x^{-1/2}$.

**Splines.** `cubicHermiteSpline` is the cubic through two points with given slopes. `cspline` joins several, with straight lines outside.
`regFun3` joins two points with given slopes $d_1$, $d_2$ without leaving the range between them: with one cubic where that is possible, otherwise with a cubic, a straight line and a cubic. The slope of the line is a quarter of the
smaller one of the mean slope between the points and the slope of the single cubic at its inflection point, but at least a tenth of the mean slope, and at least the slope at which the two cubics
fill the whole interval. This slope is the second output $c$. For a single cubic without an inflection point between the points, $c$ is its slope at $x_m + \Delta x^2/(4 (x_i - x_m))$ with the middle $x_m$, the distance $\Delta x$ of the points and the
inflection point $x_i$ outside: it has no jump when $x_i$ leaves the interval and when the cubic becomes a straight line. With $x_i$ inside, but closer to an end than a tenth of $\Delta x$, the limit of a tenth of the mean slope shrinks in proportion to this distance. `PerformanceCurve` is a spline through the points of a pump curve, taken at the speed ratio $r$:
$f(x/r)$, where $r$ in the division stays above half of `delta`. The other factor of the similarity laws, such as $r^2$ for a head, is left to the model that uses the function.

**Others.** `arrheniusEquation`: $A \exp(-(E_a/(R T))^\beta)$. `pochhammer`: $(q)_n = q (q + 1) \cdots (q + n - 1)$.
`hypergeometric2F1`: $\sum_{i=0}^{n} \frac{(a)_i (b)_i}{(c)_i} \frac{z^i}{i!}$, for $|z| < 1$. `integral_TrapezoidalRule`: $\sum (x_{i+1} - x_i)(y_{i+1} + y_i)/2$.
`quadraticCoefficients`: the parabola $c_1 + c_2 x + c_3 x^2$ through three points. `linspace_1D` and its matrix forms: evenly spaced values, and the mean for one point.

**Bessel and gamma functions.** `besselJ` and `besselY` are $J_k(x)$ and $Y_k(x)$, `gamma_Lanczos` is $\Gamma(z)$. With whole orders `besselJ` uses the
approximations and recurrences of Abramowitz and Stegun. An order $k = m + a$ with $0 < a < 1$ comes from the recurrence $J_{j-1} = \frac{2 j}{x} J_j - J_{j+1}$, which runs from high to low orders and below 0, with the scale from

$$\left(\frac x2\right)^a = \sum_{n=0}^{\infty} \frac{(a + 2n)\,\Gamma(a + n)}{n!}\,J_{a+2n}(x)$$

`besselI` is $I_n(x)$ by its power series, `besselK` is $K_n(x)$ by the approximations of Abramowitz and Stegun and the recurrence to higher orders; both carry a scale where the values become too small or too large for a number. Their time derivatives use $I_n' = (I_{n-1} + I_{n+1})/2$ and $K_n' = -K_{n-1} - \frac{n}{x} K_n$.
`psi` is the digamma function $\psi(x) = \psi(x + N + 1) - \sum_{k=0}^{N} \frac{1}{x + k}$, with $x + N + 1 > 10$ and there $\psi(z) = \ln z - \frac{1}{2z} - \frac{1}{12 z^2} + \frac{1}{120 z^4} - \frac{1}{252 z^6}$.

**Roots of cubics.** `ccubicRoots`, `cubicRoots_Real` and `cubicRoots_SingleReal` use the closed solution. With $e$ and $f$ of the reduced equation $y^3 + e y + f = 0$ the discriminant $D = (e/3)^3 + f^2/4$ gives one real root for $D > 0$, three for $D < 0$, and equal ones where
$|D|$ is within its rounding, which follows from the size of the roots, $R = \max(|b/a|, |c/a|^{1/2}, |d/a|^{1/3})$.

**Lists and tables.** `cumulativeSum`: running sums. `logspace`: $x_i = x_1 (x_n/x_1)^{(i-1)/(n-1)}$, and `logspace_dx` the steps between these. `radialspace`: radii with equal ring areas,
$r_i^2 = r_1^2 + \frac{i - 1}{n - 1}(r_n^2 - r_1^2)$. `linspace_2Dcorner`: bilinear between four corners. `linspace_3Dface`: the mean of the three lines between opposite faces, and on an edge or in a corner the mean of the
faces that meet there. `interpolate2D`: bilinear in a table. `findPlace`: the number of elements of a rising list that are not larger than a value. `indexFilter`: the elements of a list that are, or are not, in a second one.
`xor`: 1 where two lists of zeros and ones differ. `replaceArrayValues`: a copy with some elements exchanged.

**Test sequences.** `max_len_seq`: the coefficients, modulo 2, of a division by the polynomial `generator`. With a primitive polynomial of degree $n$ the sequence has $2^n - 1$ values, of which $2^{n-1}$ are 1. `max_len_seq_ternary`: $y_i = \sum_j g_j\, y_{i-j}$ modulo 3, with -1 for 2. A generator $g$ of maximum length gives $3^n - 1$ values, of which $3^{n-1}$ are 1,
$3^{n-1}$ are -1 and $3^{n-1} - 1$ are 0, and the second half is the first with the opposite sign. `max_len_seq_sine`: 1 where $\sum_j w_j \cos(2 \pi h_j t) > 0$, else 0, at $\max(h)^2$ points of one
period; `max_len_seq__sine_time` gives the roots of this sum at which its sign changes, and then the first level. `cosineSum_signChanges` finds them: from a place where the sum is $x$ it goes ahead by
$|x| / (2 \pi \sum_j |w_j h_j|)$, within which the sum cannot reach zero, but at least by $10^{-5}/\max(h)$, and halves the interval of each change. Two changes closer than this smallest step can be missed.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Math.Easing_Curves` | all 27 functions over the whole step and outside it | the equations above, calculated outside Modelica, within 1e-5 |
| `TRANSFORMTest.Math.Easing_CircleEnds` | `Circ.easeIn` and `Circ.easeOut` from end to end, and at 5e-10 of half the width from the steep end | equation of a circle, by hand: the curves within 1e-6, the distance from the end value (2.236e-5) within 1e-4 of itself |
| `TRANSFORMTest.Math.Splice_Curves` | `smoothing_cosN` and `spliceCosN` with n = 1 to 4 inside and outside the step, and the slope of one of each; `spliceTanh` between two lines; `spliceSigmoid` and `sigmoid`; how closely `spliceTanh` and `spliceSigmoid` reach the values before and after the step | numerical integral of the power of the cosine and the equations above, within 1e-5 |
| `TRANSFORMTest.Math.Interpolation_Regularization` | powers 0.5, 0.7 and 2 with their cubic, the time derivatives of the first two, also at zero; a cubic given from right to left; a spline through four points with its time derivative and both extrapolations; `arrheniusEquation` with exponent 2 | cubics from their end values and slopes, calculated outside Modelica, within 1e-6 |
| `TRANSFORMTest.Math.Arrays_Sequences` | arrays with one and several points; an integral with uneven steps; a parabola from points in mixed order; rising factorial with a change of sign; a ternary sequence of 80 values; a binary sequence of 64 values; its times of change and the lengths between them, with a bias; `hypergeometric2F1` for a logarithm with 10 and with 200 terms, an arc tangent with 40 terms and a series of three terms with $c = -4$ | by hand, from the known properties of the sequences, from the roots of the sum of cosines, found outside Modelica, and $-\ln(1 - z)/z$ and $\arctan(z)/z$, within 1e-6 |
| `TRANSFORMTest.Math.SmoothMinMax_Crossing` | the six smooth forms and `clamp` for two values that cross while the width of the transition grows; the time derivative of `smoothMax_exponential`, and the same with 2000 added to both values | the equations above, calculated outside Modelica, and difference quotients, within 2e-6 |
| `TRANSFORMTest.Math.Bessel_Gamma` | $J$ of order 0, 1, 5, -3 and 2.5, $Y$ of order 0 and 4, $\Gamma$ from -2.8 to -2.1 and from 0.2 to 6 | scipy, within 1e-6 ($J_{2.5}$ 1e-5) |
| `TRANSFORMTest.Math.Bessel_Orders` | $J$ of order 10.5, 3.5, -0.5, -7.3 and 40.25 with arguments below and above the order, of order 5 at $10^{-22}$; $I_{200}$, and $I_0$ from 700 to 712; $\Gamma$ from 141.5 to 170.5, near -150 and from -190 to -290 | mpmath with 60 digits, within 1e-6, the first three 1e-9 |
| `TRANSFORMTest.Math.RegFun3_PerformanceCurve` | one cubic, two cubics with a line, a falling curve, the slope of the line, the time derivative; a pump curve whose speed ratio goes from 0.9 to -0.2, and its time derivative | cubics and similarity laws, calculated outside Modelica, within 1e-6; time derivative of the pump curve within 1e-4. The slope of the line is a choice of the function and only locked against change |
| `TRANSFORMTest.Math.RegFun3_Slopes` | `regFun3` with equal slopes at both points, flatter and steeper than the line between them, rising and falling; with slopes of 1e-7; with a slope that falls all the way; between points 1e-8 apart; almost flat at one end, with the inflection point close to it | cubics, calculated outside Modelica, within 1e-6, between the close points 1e-5 |
| `TRANSFORMTest.Math.Derivatives_Joints` | time derivatives of `sigmoid` far from the step and in it, of the four polynomial forms of the smooth maximum and minimum from equal values on, and of `regExponent_cinterp` with an exponent of 4.5 | by hand, within 1e-5 |
| `TRANSFORMTest.Math.Digamma_Roots` | `psi` from 0.4 to 60.4, between two poles and just below one; number and values of the real roots of cubics whose roots grow from 1e-5 to 794, with two roots or a complex pair 1e-6 of their size apart; a root of 1e-16 to 2e-16 | scipy, within 1e-6; at five arguments digamma values with 30 digits, within 3e-11; factored equations, within 1e-6 |
| `TRANSFORMTest.Math.Bessel_Derivatives` | time derivatives of `besselI` of order 0 and 2, and of order 1 from 705 to 713.9, `besselK` of order 0 and 3, `hypergeometric2F1` and `pochhammer` | calculated outside Modelica with 30 digits, within 1e-6 ($K_3$ 3e-6) |
| `TRANSFORMTest.Math.Derivatives_FlowPolynomial` | time derivatives of `flowPastEnds` at both ends of a pump curve; first and second of a polynomial and of its slope (`Media.Interfaces.Solids.Polynomials_Temp`) | calculated outside Modelica with 30 digits, within 2e-6 |
| `TRANSFORMTest.Math.Parabola_Derivative` | time derivative of `quadraticCurve` past both ends, past the end of a convex curve and at its limit of 0; only in OpenModelica, Dymola does not differentiate the function | calculated outside Modelica with 30 digits, within 1e-6 |
| `TRANSFORMTest.Math.Parabola_BesselHighOrder` | `quadraticCurve` with points in falling order; $\lg K_{1000}$ from 1000 to 1100, $\lg I_{2000}$ from 1000 to 1450, $\lg K_{1500}$ from 1000 to 1100; a sampled sequence with a sample on zero | by hand; recurrence and series in logarithms outside Modelica, within 1e-6 |
| `TRANSFORMTest.Math.Arrays_Spacing` | running sums, a point in a matrix, three points in a three-dimensional array, spacing with a constant ratio and with equal ring areas | by hand, within 1e-6 |
| `TRANSFORMTest.Math.Tables_Selection` | a table read inside and outside its range, with both settings of `useBound`; places in a list, also of values that are in it, filters, differences and exchanged elements | by hand, within 1e-6 |

Not covered by a test: the messages of `besselJ` for arguments that it refuses; derivatives of a step above the first; `hypergeometric2F1` with $|z|$ near 1, where its error is that of the terms left out; ternary sequences with other than three to six digits.
