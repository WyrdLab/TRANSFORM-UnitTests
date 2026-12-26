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

## Hydrogen in metals

`SievertsLawCoefficient.Models.ArrheniusEquation` holds 25 rows of data $k_S = k_{S0}\, e^{-\Delta H/(R T)}$ in mol H2/(m³ Pa$^{0.5}$). Compared with a source that can be read:

| Row | $k_{S0}$, $\Delta H$ [kJ/mol] | Compared with | Difference |
| --- | --- | --- | --- |
| 12, aluminium | 0.0232, 39.7 | largest value at room temperature reviewed in SAND2007-0458P, $2.5\cdot10^{-6}$ mol H2/(m³ MPa$^{0.5}$) | +3 % |
| 13, vanadium | 0.138, -29.0 | Veleckis and Edwards, quoted in INL/JOU-24-80797, Table II | equal |
| | | measurements in Figure 5 of BNWL-SA-4473, 1073 to 1273 K: up to 10 ppm of hydrogen by weight; 50 to 185 ppm | -15 to +21 %; -34 to -40 % |
| 15, austenitic stainless steel | 0.266, 6.9 | Sandia Technical Reference, code 2101, Table 2.1 | within 1 % |
| 16, nickel | 0.564, 15.8 | Louthan, Donovan and Caskey (1975), abstract: 1100 mol H/(m³ MPa$^{0.5}$), 15.8 | +3 % |
| 17, copper | 0.792, 38.9 | Sandia Technical Reference, code 4001, Table 2.1 | equal |
| 18, alpha zirconium | 0.43, -49.5 | Kearns (1967), abstract: $C/\sqrt p = 0.014\, e^{11840/(R T)}$ at%/mm Hg$^{0.5}$, $R$ in cal/(mol K) | within 2 % |
| | | Douglas, J. Res. NBS 67A (1963), Eq. 71, 820 to 1069 K | -14 to +4 % |

Hydrogen in vanadium does not follow Sieverts' law exactly: the coefficient rises with the content. Row 9, nickel, is the ratio of permeability and
diffusivity of Yamanishi, Tanabe and Imoto (1983), Tables 2 and 3; it is 1.6 times row 16 at 1000 K.
The source writes mol without saying whether molecules or atoms are meant. It is read as atoms, so `kS0` is half of the 0.953 that the tables give: the permeability
then agrees within 6 % with that of Louthan, Donovan and Caskey from 600 to 1200 K. The other rows were not compared with a source.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Media.HenrysLaw_InverseTemperature` | the data of `ExponentialInverseTemperature` from 700 to 1100 K, and own coefficients | at 800 and 1000 K equal to the published relation within 1e-5, own coefficients by hand |
| `TRANSFORMTest.Media.SolubilityAndDiffusion_Coefficients` | `ArrheniusEquation` and `ExponentialTemperature_withT_reference` with their data and with own coefficients, and the three `GenericCoefficient`, for two substances from 700 to 1000 K; hydrogen in vanadium | within 1e-5 of the equations by hand |
| `TRANSFORMTest.Media.SolubilityInMetals` | rows 12, 15, 16, 17 and 18 of `SievertsLawCoefficient.Models.ArrheniusEquation` from 620 to 1060 K, aluminium at 298 K; the permeability of nickel from row 9 and row 10 of the diffusion coefficients | within 3 % of the published values above, the permeability within 6 % of Louthan, Donovan and Caskey |

Not covered by a test: the other published relations against measurements.
