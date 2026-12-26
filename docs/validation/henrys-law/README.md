# Henry's law coefficients and similar closure models

The models in `TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models` give the coefficient $k_H$ of a dissolved gas, with the concentration
$C = k_H p$ in mol/m³. In the same way `SievertsLawCoefficient` gives $k_S$ in $C = k_S \sqrt{p}$ and `MassDiffusionCoefficient` the diffusion coefficient.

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

`ExponentialTemperature_withT_reference` uses $k_H = k_1 e^{b (T - T_{ref})}$, and `ArrheniusEquation`
$k_H = k_0 \exp(-(E_a/(R T))^\beta)$. `GenericCoefficient`, one in each of the three packages, passes on values given by the user.

## Hydrogen in vanadium

Row 13 of `SievertsLawCoefficient.Models.ArrheniusEquation` is $k_S = 0.22\, e^{29000/(R T)}$ mol H2/(m³ Pa$^{0.5}$). It follows from the equation of Edwards and Veleckis for the
pressure $p$ in mm Hg over vanadium with $r$ hydrogen atoms per metal atom, printed in BNWL-SA-4473 (Charlot, Johnson and Westerman, 1972), Eq. 3:

$$\ln p^{1/2} = 10.283 + 1.0598 \ln\frac{r}{0.89 - r} + \frac{1}{T}\left(-3489.2 - 3269.0\, r + 2563.0\, r^2 - 762.39\, r^3 + 4818.3\, r^4\right)$$

| Compared with | Range | Difference |
| --- | --- | --- |
| this equation, $r$ = 0.001 to 0.03 | 519 to 827 K | -8 to +5 % |
| points read from Figure 5 of the report, 82 to 100 ppm of hydrogen by weight | 1073 to 1273 K | -6 to +5 % |

At a few ppm the report finds less hydrogen than Sieverts' law gives.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Media.HenrysLaw_InverseTemperature` | the data of `ExponentialInverseTemperature` from 700 to 1100 K, and own coefficients | at 800 and 1000 K equal to the published relation within 1e-5, own coefficients by hand |
| `TRANSFORMTest.Media.SolubilityAndDiffusion_Coefficients` | `ArrheniusEquation` and `ExponentialTemperature_withT_reference` with their data and with own coefficients, and the three `GenericCoefficient`, for two substances from 700 to 1000 K; hydrogen in vanadium | within 1e-5 of the equations by hand; vanadium within 5 % of the equation of Edwards and Veleckis |

Not covered by a test: the other published relations against measurements.
