# Henry's law coefficients that depend on the temperature

The models in `TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models` give the coefficient $k_H$ of a dissolved gas.

## Equations

`ExponentialTemperature` uses $k_H = k_1 e^{b T}$ with $b$ in 1/K, and holds published data for hydrogen and
hydrogen fluoride in FLiBe. `ExponentialInverseTemperature` uses $k_H = k_2 e^{B/T}$ with $B$ in K. Its two rows of
data are not measured: they are the same relations, fitted at $T_1$ = 800 K and $T_2$ = 1000 K:

$$B = -b\,T_1 T_2, \qquad k_2 = k_1 e^{b (T_1 + T_2)}$$

| Temperature | Hydrogen, difference | Hydrogen fluoride, difference |
| --- | --- | --- |
| 700 K | -17 % | +20 % |
| 800 K | 0 | 0 |
| 894 K | +5 % | -5 % |
| 1000 K | 0 | 0 |
| 1100 K | -11 % | +12 % |

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Media.HenrysLaw_InverseTemperature` | the data of `ExponentialInverseTemperature` from 700 to 1100 K, and own coefficients | at 800 and 1000 K equal to the published relation within 1e-5, own coefficients by hand |

Not covered by a test: the published relations against measurements.
