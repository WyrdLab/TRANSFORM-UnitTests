# Steam bubbles in water that is still too cold to boil

**In short:** at a hot wall, bubbles form before the water as a whole reaches its boiling point. **The pipe models of TRANSFORM do not have this effect; two functions calculate it from their results.** Where the heat balance just reaches boiling,
16 to 38 % of the cross section was measured to be steam, and the pipe model has none. Over all points it is off by 0.15 (root mean square), the functions by 0.07. The measurement is good to 0.04.

![Steam share over the height of the tube, measured and calculated, for four tests](figure.svg)

## The experiment

Measured at the Moscow Power Institute. Water flows up through an evenly heated tube, and the share of the cross section that is steam is measured along it.

| | |
| --- | --- |
| Tube | 12 mm inside, heated length up to 1.5 m |
| Pressure | 3.0 to 14.7 MPa |
| Mass flow per area | about 1000 kg/(m² s) |
| Heat flux | 0.44 to 1.70 MW/m² |
| Water at the inlet | 36 to 140 K below the boiling point |
| Accuracy of the steam share | ±0.04 |

Seven of the 24 published tests are used here. Two more (2a-2 and 2a-5 in the source) were read from the figures too; they show the same.

## The model

A `GenericPipe_MultiTransferSurface` with 10 volumes and even heating. The number of volumes does not matter: with even heating the enthalpy rises in a straight line. Its water, like all water in the library, is **in equilibrium**: a volume holds steam only when its average enthalpy
is above that of boiling water. The steam share follows from the quality with `alphaV_Homogeneous_wSlipRatio`, with steam and water equally fast (slip ratio 1, the default).

**With steam at the wall:** `x_SubcooledBoiling` finds the quality with the bubbles that form at the wall, from the heat flux, the flow and the enthalpy of the volume. It uses the onset of Saha and Zuber and the profile of
Levy in their form. `alphaV_DriftFlux` turns it into the steam share, with steam that is faster than water by the relation of Zuber and Findlay. All constants are those of the sources; none is fitted to these tests.
Twelve published and own relations for the speed of the steam were tried by hand on these seven tubes. The one of Zuber and Findlay was taken because it is widely used and among the closest; a slip ratio of $(\rho_l/\rho_v)^{1/6}$ is slightly closer
(0.06 against 0.07), but only because its exponent was chosen here. Seven tubes of one laboratory are a good sign, not a proof. The pressure of 14.7 MPa lies above the range of the onset (0.1 to 13.8 MPa).
With $q$ the heat flux at the wall, $G$ the mass flow per area and $h_{lv}$ the heat of evaporation:

$$x_o = -\frac{q}{h_{lv}} \min\left(0.0022\,\frac{D\, c_{p,l}}{\lambda_l},\ \frac{153.8}{G}\right), \qquad f = x_o\, e^{x_{th}/x_o - 1}, \qquad x = \frac{x_{th} - f}{1 - f}$$

$$\alpha = \frac{x\, G}{1.2 \left[x + (1 - x)\rho_v/\rho_l\right] G + \rho_v v_d}, \qquad v_d = 1.53 \left[\frac{\sigma g (\rho_l - \rho_v)}{\rho_l^2}\right]^{1/4}$$

## Results

In equilibrium, as in the pipe model:

| Quality from the heat balance | Points | Measured steam share, average | TRANSFORM minus measured, average | Root mean square | Largest difference |
| --- | --- | --- | --- | --- | --- |
| below 0 (water too cold to boil) | 53 | 0.13 | −0.13 | 0.16 | 0.36 |
| the last part of these, −0.03 to 0 | 15 | 0.22 | −0.22 | 0.24 | 0.36 |
| 0 to 0.03 | 17 | 0.35 | −0.09 | 0.14 | 0.26 |
| above 0.03 | 15 | 0.49 | +0.01 | 0.08 | 0.17 |

With the two functions:

| Quality from the heat balance | Points | Calculated minus measured, average | Root mean square | Largest difference |
| --- | --- | --- | --- | --- |
| below 0 | 53 | +0.02 | 0.08 | 0.20 |
| the last part of these, −0.03 to 0 | 15 | +0.07 | 0.11 | 0.20 |
| 0 to 0.03 | 17 | +0.05 | 0.08 | 0.16 |
| above 0.03 | 15 | −0.01 | 0.04 | 0.08 |

- **The functions** are worst at 3 MPa, up to 0.20 too high; in the other six tubes they are at most 0.11 off, 0.05 root mean square. At 14.7 MPa they are 0.07 too low on average.
- **In equilibrium, at 11 MPa and below** the calculated share ends 0.03 to 0.11 too high, because steam is really faster than water. **At 14.7 MPa** it is still 0.08 too low at the end of the tube:
  steam and water are close in density there, so their speeds differ less, and part of the water is probably still too cold to boil. The small average difference above 0.03 comes from these two errors cancelling.
- **A slip ratio above 1** lowers the share everywhere. It helps where the share is too high, and makes the start of boiling worse.
- **The calculation itself is right** for water in equilibrium: it agrees with a heat balance by hand within 0.0002.

## What this means for a model

- **Fine:** heat balance and outlet quality.
- **Rough:** the steam share well into boiling, to about 0.1; with the functions also below boiling.
- **Not covered by the pipe models:** anything that depends on the first bubbles, because the functions do not act on the density, the pressure loss or the heat transfer. Examples are the reactivity of a boiling water reactor in the lower core, the steam share in a hot channel of a pressurized water reactor,
  and the start of flow oscillations.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare` | the steam share in equilibrium in six of the seven tubes against a heat balance by hand, within 0.01; that of the two functions in all seven against the same equations by hand, within 0.01, and at four heights each against the measurement, within 0.11 (3 MPa: 0.20) |
| `TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SubcooledBoiling` | the two functions at a low and a high mass flux, with a cooled wall, from rest and without drift, against the equations by hand, within 1e-5 |

## References

- F. J. Collado, C. Monné, A. Pascau. *A New Heat Balance for Flow Boiling.* University of Zaragoza. Conditions: Table 1. Measured shares: read from Figures 3c and 7c; the last share of each test agrees with
  Table 1 within 0.002, and its height within 2 mm. Only at 3 MPa the figure ends 35 mm lower than the table; with the heights moved up by that much, the measured share where the heat balance reaches boiling would be 0.29 instead of 0.33.
- G. G. Bartolomei, V. G. Brantov, Yu. S. Molochnikov and others. *An Experimental Investigation of True Volumetric Vapour Content with Subcooled Boiling in Tubes.* Thermal Engineering 29 (1982) 132–135.
  The original measurements, as cited there.
- P. Saha, N. Zuber. *Point of net vapor generation and vapor void fraction in subcooled boiling.* Proc. 5th Int. Heat Transfer Conference, Tokyo, vol. 4 (1974) 175–179.
- S. Levy. *Forced convection subcooled boiling: prediction of vapor volumetric fraction.* Int. J. Heat Mass Transfer 10 (1967) 951–965.
- N. Zuber, J. A. Findlay. *Average volumetric concentration in two-phase flow systems.* J. Heat Transfer 87 (1965) 453–468.
