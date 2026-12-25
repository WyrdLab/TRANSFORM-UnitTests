# Rod bundle cooled by steam alone

**In short:** when the water in a hot rod bundle has boiled down, only steam cools the upper part. With the standard
heat transfer choice, TRANSFORM calculates the rod temperature to within about 130 K at the four higher steam flows. At the two
lowest flows it is 255 to 620 K too high. **Do not use the standard choice for steam at
Reynolds numbers below about 4000**; see [what to use instead](#what-to-use-instead).

![Rod temperature over the height in six steady states, measured and calculated](figure.svg)

## The experiment

The Thermal Hydraulic Test Facility at Oak Ridge held a bundle of 64 rods, 60 of them heated electrically, 3.66 m long, with the
diameter and spacing of a pressurized water reactor. Water boiled off until its level stood in the upper half. Six steady states
(tests 3.09.10I to N) were held with the power and steam flow of a reactor some time after shutdown: 0.3 to 2.2 kW per meter of rod, 3 to
30 kg/(m² s), 4 to 7.5 MPa.

## The model

| Part | How it is calculated |
| --- | --- |
| Steam between the rods | `Fluid.Pipes.GenericPipe_MultiTransferSurface` with the average flow, 5 cm per volume, steady balances, one common pressure |
| Start | the steam temperature of the report at the lowest dry level |
| Heat to the steam | the measured power less the measured heat loss, spread evenly |
| Heat transfer | `Nus_SinglePhase_2Region`: Dittus-Boelter above a Reynolds number of 4000, the constant 4.36 below 2300 |
| Rod temperature | steam temperature plus the measured heat flux of the inner rods over the heat transfer coefficient |

Nothing was fitted.

## Results

Rod temperature, TRANSFORM minus measurement:

| Test | Steam flow, kg/(m² s) | Reynolds number | Mean | Lowest to highest |
| --- | --- | --- | --- | --- |
| I | 29.8 | 12 200 to 16 600 | +37 K | −12 to +96 K |
| L | 29.1 | 13 100 to 17 700 | −42 K | −133 to +38 K |
| J | 12.7 | 5 000 to 6 700 | +64 K | +2 to +116 K |
| M | 12.6 | 5 100 to 6 500 | +66 K | +39 to +106 K |
| N | 4.6 | 1 600 to 2 700 | +498 K | +423 to +618 K |
| K | 3.1 | 1 100 to 1 900 | +316 K | +255 to +403 K |

The calculated steam temperature stays within 20 K of the value that the report obtains from its own heat balance.

What explains the differences:

- **Radiation.** At these temperatures the rods also radiate heat to the steam. By the report's estimate that is 10 to 25 % of the heat at the
  highest flows and up to 65 % at the lowest. The pipe models of TRANSFORM leave it out unless `use_RadHT` is switched on.
- **Low flow.** Below a Reynolds number of 2300 the standard choice assumes calm flow in a round tube. Without the radiation, the measured coefficient is still 3.4 to 5.5 times that in test N,
  and 1.0 to 2.0 times in test K. The report takes mixed convection as the most likely cause, but does not prove it.
- **Spacer grids.** A grid stirs the steam. At the four higher flows the rods are 50 to 120 K cooler right behind it (at 3.34 m) than just before; at the two lowest flows the grid shows almost no effect.
  TRANSFORM has no grid effect.
- **Properties.** In test L, near the saturation temperature, the coefficient is also up to 60 % too high, because Dittus-Boelter takes all properties at the
  steam temperature and ignores the much hotter steam at the rod.

In tests K and N, the top three and two levels of the report are not used here. With them, the smallest differences would be about 15 K smaller.

## What to use instead

The report recommends a formula with the steam properties at the rod temperature (index w), to which the radiation is added:

$$Nu_w = 0.021\,Re_w^{0.8}\,Pr_w^{0.4}, \qquad Re_w = \frac{G D_h}{\mu_w}\,\frac{\rho_w}{\rho}, \qquad \alpha = \frac{Nu_w\,\lambda_w}{D_h}$$

In `Nus_SinglePhase_2Region`, set **all** of these:

| Parameter | Value |
| --- | --- |
| `Nus_turb` and `Nus_lam` | $Nu_w$ |
| `lambda` | the conductivity at the rod temperature, $\lambda_w$. The default is the one of the steam between the rods; with it the rods come out about 180 K hotter at the highest flows |
| `use_RadHT` | `true` |
| `epsilon` | 0.35, which gives the whole radiation that the report calculates for these tests: to the steam, and to the unheated rods. For the steam alone it would be 0.29 to 0.33 |

TRANSFORM then gives, with the steam temperature of the report:

| Test | I | L | J | M | N | K |
| --- | --- | --- | --- | --- | --- | --- |
| $Re_w$, thousands | 5.4 to 6.5 | 4.2 to 5.9 | 2.8 to 3.1 | 2.7 to 3.1 | 1.1 to 1.3 | 0.9 to 1.0 |
| Mean difference | +55 K | +59 K | +14 K | +38 K | +66 K | −3 K |
| Lowest to highest | +25 to +112 K | +13 to +130 K | −16 to +61 K | −7 to +78 K | +40 to +117 K | −19 to +16 K |

- **Its range:** the report recommends the formula for $Re_w$ from 2000 to 10 000. Below 2000 (tests N and K) it gives no best formula and advises $Nu_w = 4\,Pr_w^{0.4}$ as a
  cautious choice. That the formula also comes close in N and K is an observation on these two tests, not a rule.
- **Not always on the safe side:** in J, M and K, some rods are up to 19 K hotter than calculated.
- `TRANSFORMTest.Experiments.RodBundle_SteamCooling_WallProperties` shows how to write it.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.RodBundle_SteamCooling` | the rod temperature along the dry part of all six states stays as calculated here. It locks the result and does not claim agreement with the measurement |
| `TRANSFORMTest.Experiments.RodBundle_SteamCooling_WallProperties` | the rod temperature with the formula above against the same formula worked out by hand, within 5 K |

## References

- T. M. Anklam, R. J. Miller, M. D. White. *Experimental Investigations of Uncovered-Bundle Heat Transfer and Two-Phase Mixture-Level Swell
  Under High-Pressure Low-Heat-Flux Conditions.* NUREG/CR-2456, ORNL-5848, Oak Ridge National Laboratory, 1982. Free copy at [OSTI](https://www.osti.gov). Conditions: Table 3; measured values:
  Appendix B.
