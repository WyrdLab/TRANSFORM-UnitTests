# Mathematical functions: easing, smooth steps, regularized powers, splines, arrays, test sequences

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
The first $n$ derivatives of the step are continuous; `smoothing_cosN` declares one, which holds for every $n$ from 1 to 4, and `spliceCosN` four, so a derivative above the $n$-th should not be used.

**Regularized powers.** `regExponent_cinterp` is $\mathrm{sign}(x)|x|^z$ for $|x| > \Delta x$ and an odd cubic with the same value and slope at $\Delta x$ inside:
$\left(\frac{3 - z}{2} \Delta x^{z - 1} + \frac{z - 1}{2} \Delta x^{z - 3} x^2\right) x$. `regRoot_cinterp` is the case $z = 1/2$; its slope at zero is $\frac54 \Delta x^{-1/2}$.

**Splines.** `cubicHermiteSpline` is the cubic through two points with given slopes. `cspline` joins several, with straight lines outside.

**Others.** `arrheniusEquation`: $A \exp(-(E_a/(R T))^\beta)$. `pochhammer`: $(q)_n = q (q + 1) \cdots (q + n - 1)$.
`hypergeometric2F1`: $\sum_{i=0}^{n} \frac{(a)_i (b)_i}{(c)_i} \frac{z^i}{i!}$, for $|z| < 1$. `integral_TrapezoidalRule`: $\sum (x_{i+1} - x_i)(y_{i+1} + y_i)/2$.
`quadraticCoefficients`: the parabola $c_1 + c_2 x + c_3 x^2$ through three points. `linspace_1D` and its matrix forms: evenly spaced values, and the mean for one point.

**Test sequences.** `max_len_seq_ternary`: $y_i = \sum_j g_j\, y_{i-j}$ modulo 3, with -1 for 2. A generator $g$ of maximum length gives $3^n - 1$ values, of which $3^{n-1}$ are 1,
$3^{n-1}$ are -1 and $3^{n-1} - 1$ are 0, and the second half is the first with the opposite sign. `max_len_seq_sine`: 1 where $\sum_j w_j \cos(2 \pi h_j t) > 0$, else 0, at $\max(h)^2$ points of one
period; `max_len_seq__sine_time` gives the times at which it changes, on the grid of these points, and then the first level.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Math.Easing_Curves` | all 27 functions over the whole step and outside it | the equations above, calculated outside Modelica, within 1e-5 |
| `TRANSFORMTest.Math.Splice_Curves` | `smoothing_cosN` and `spliceCosN` with n = 1 to 4 inside and outside the step, and the slope of one of each; `spliceTanh` between two lines; `spliceSigmoid` and `sigmoid`; how closely `spliceTanh` and `spliceSigmoid` reach the values before and after the step | numerical integral of the power of the cosine and the equations above, within 1e-5 |
| `TRANSFORMTest.Math.Interpolation_Regularization` | powers 0.5, 0.7 and 2 with their cubic, the time derivatives of the first two, also at zero; a cubic given from right to left; a spline through four points with its time derivative and both extrapolations; `arrheniusEquation` with exponent 2 | cubics from their end values and slopes, calculated outside Modelica, within 1e-6 |
| `TRANSFORMTest.Math.Arrays_Sequences` | arrays with one and several points; an integral with uneven steps; a parabola from points in mixed order; rising factorial with a change of sign; a ternary sequence of 80 values; a binary sequence of 64 values and its times of change, with a bias; `hypergeometric2F1` for a logarithm with 10 and an arc tangent with 40 terms | by hand, from the known properties of the sequences, and $-\ln(1 - z)/z$ and $\arctan(z)/z$, within 1e-6 |

Not covered by a test: derivatives of a step above the first; `hypergeometric2F1` with $|z|$ near 1, where its error is that of the terms left out; ternary sequences with other than four digits.
