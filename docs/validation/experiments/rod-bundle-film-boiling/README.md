# Rod bundle after dryout

**In short:** when the water film on a hot rod has dried out, only steam with drops cools it, and the rod gets several hundred kelvin hotter.
Up to a steam quality of 0.9, the default of the boiling models after dryout (Groeneveld and Delorme) gives 53 to 102 % of the measured
heat transfer coefficient, so most rods come out too hot, by 115 K on average. Groeneveld's older formula, which can be given instead, is a little closer here: 63 to 107 % and 58 K. The coefficient of
steam that is as hot as the drops is 1.4 to 2.8 times the measured one, and its rods are 100 to 245 K too cold. **Set `x_CHF` to the steam quality at which the rods dry out, less `dx_CHF` (0.1).** The change to the dryout formula is spread over
`x_CHF` ± `dx_CHF`, so with the dryout quality itself, 8 of the 26 levels would still come out 240 to 400 K too cold. The default of `x_CHF` is made for other conditions: here it would keep
14 of the 26 levels partly in boiling, with rods 190 to 430 K too cold.

![Calculated over measured heat transfer coefficient, and calculated against measured rod temperature](figure.svg)

## The experiment

The Thermal Hydraulic Test Facility at Oak Ridge held a bundle of 64 rods, 60 of them heated electrically, with the diameter and spacing of a
pressurized water reactor. Water flowed upwards, and the power was raised until the upper part of the rods dried out. The report has 22
steady states at 4.4 to 13.4 MPa.

This page uses 26 levels from 17 of the 22 tests: 226 to 806 kg/(m² s), a steam quality of 0.47 to 0.99 and 330 to 950 kW/m². Each value is the
mean of the 8 to 50 dry rods whose printed values could be read at that level. Compared with the means that the report gives, it is up to 17 K off. The other levels are left out because the printed tables could not be read
reliably, or because fewer than eight dry rods were measured there. Rods at one level differ: their temperatures typically spread over 50 to 200 K.

## The model

| Part | How it is calculated |
| --- | --- |
| Dryout | `x_CHF` = 0.2, below every measured quality, so that all levels count as dried out |
| Given | pressure, mass flux, heat flux, steam quality (from the heat balance of the report) and measured surface temperature |
| Default after dryout | the formula of Groeneveld and Delorme in `Alphas_TwoPhase_4Region`, up to a quality of 0.9; from 0.9 to 1 it changes gradually to Dittus-Boelter for steam |
| Groeneveld | his formula given as `alphas_PostCHF` in the same model |
| Steam as hot as the drops | Dittus-Boelter for steam at the speed of the mixture, known as Dougall-Rohsenow, given as `alphas_PostCHF` in `Alphas_TwoPhase_5Region` |
| Rod temperature in the figure | saturation temperature plus the measured heat flux over the calculated coefficient |

$$\alpha_{Groeneveld} = 0.00327\,\frac{\lambda_v}{D_h}\left(\frac{G D_h}{\mu_v}\left[x+\frac{\rho_v}{\rho_l}(1-x)\right]\right)^{0.9} Pr_w^{1.32}\,Y^{-1.5}, \qquad
Y = 1-0.1\left[\left(\frac{\rho_l}{\rho_v}-1\right)(1-x)\right]^{0.4}$$

The equations of Groeneveld and Delorme are on the page of the [wall models](../../wall-heat-transfer-models/README.md). Index v is saturated steam, l saturated water, and w steam at the wall temperature. Nothing was fitted.

## Results

| | Levels | Coefficient, calculated / measured: mean (lowest to highest) | Rod temperature, calculated − measured: mean (lowest to highest) |
| --- | --- | --- | --- |
| Default, quality below 0.9 | 19 | 0.78 (0.53 to 1.02) | +115 K (−7 to +358 K) |
| Default, quality above 0.9 | 7 | 1.44 (0.77 to 2.40) | −54 K (−147 to +115 K) |
| Groeneveld, quality below 0.9 | 19 | 0.88 (0.63 to 1.07) | +58 K (−22 to +237 K) |
| Groeneveld, quality above 0.9 | 7 | 1.42 (0.78 to 2.40) | −49 K (−147 to +111 K) |
| Steam as hot as the drops, all | 26 | 2.13 (1.35 to 2.79) | −178 K (−245 to −103 K) |

- **Below a quality of 0.9** the default is on the safe side: its rods are too hot. The largest errors are at the lowest flows and
  pressures.
- **Above 0.9** the change to pure steam raises the coefficient too early. The formula of Groeneveld and Delorme alone would stay at 0.72 to 1.07 of
  the measurement there.
- **Steam as hot as the drops** is not what the experiment shows: the steam is hotter, so it cools the rods
  less. The report finds the same for this formula: up to 2.5 times too high.
- **In tubes** the default is closer than Groeneveld's formula, above all at low pressure: see the comparison with a look-up table on the page of the [wall models](../../wall-heat-transfer-models/README.md).

The report also calculates the three formulas for each measurement. For the two older ones TRANSFORM lies 1 to 5 % above those numbers, for the default 3 to 9 % (levels below a quality of 0.9),
because the steam properties differ.

## What this comparison does not show

- Where dryout starts. The tests begin after it; in TRANSFORM the quality at dryout is an input (`x_CHF`).
- Rods that calculate their own temperature. Here the wall is given.
- Spacer grids, which cool the rods right behind them. TRANSFORM has no such effect.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.RodBundle_FilmBoiling` | the coefficients against the values of the report for the same formulas: steam as hot as the drops and Groeneveld within 5 %, the default within 10 % (the last two up to a quality of 0.9); the rod temperatures stay as calculated here |

## References

- G. L. Yoder, D. G. Morris, C. B. Mullins, L. J. Ott, D. A. Reed. *Dispersed Flow Film Boiling in Rod Bundle Geometry: Steady State Heat Transfer Data and Correlation
  Comparisons.* NUREG/CR-2435, ORNL-5822, Oak Ridge National Laboratory, 1982. Free copy at [OSTI](https://www.osti.gov). Conditions: Table 1; measured and calculated coefficients: Appendix D.
