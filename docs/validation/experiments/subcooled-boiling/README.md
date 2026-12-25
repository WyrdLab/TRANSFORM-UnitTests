# Steam bubbles in water that is still too cold to boil

**In short:** at a hot wall, bubbles form before the water as a whole reaches its boiling point. **TRANSFORM does not have this effect.** Where the heat balance just reaches boiling,
16 to 38 % of the cross section was measured to be steam, and TRANSFORM has none. Above a steam quality of 0.03 the two differ by 0.08 on average (root mean square), twice the accuracy of the measurement.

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

## Results

| Quality from the heat balance | Points | Measured steam share, average | TRANSFORM minus measured, average | Root mean square | Largest difference |
| --- | --- | --- | --- | --- | --- |
| below 0 (water too cold to boil) | 53 | 0.13 | −0.13 | 0.16 | 0.36 |
| the last part of these, −0.03 to 0 | 15 | 0.22 | −0.22 | 0.24 | 0.36 |
| 0 to 0.03 | 17 | 0.35 | −0.09 | 0.14 | 0.26 |
| above 0.03 | 15 | 0.49 | +0.01 | 0.08 | 0.17 |

- **At 11 MPa and below** the calculated share ends 0.03 to 0.11 too high, because steam is really faster than water. **At 14.7 MPa** it is still 0.08 too low at the end of the tube:
  steam and water are close in density there, so their speeds differ less, and part of the water is probably still too cold to boil. The small average difference above 0.03 comes from these two errors cancelling.
- **A slip ratio above 1** lowers the share everywhere. It helps where the share is too high, and makes the start of boiling worse.
- **The calculation itself is right** for water in equilibrium: it agrees with a heat balance by hand within 0.0002.

## What this means for a model

- **Fine:** heat balance and outlet quality.
- **Rough:** the steam share well into boiling, to about 0.1.
- **Not covered:** anything that depends on the first bubbles. Examples are the reactivity of a boiling water reactor in the lower core, the steam share in a hot channel of a pressurized water reactor,
  and the start of flow oscillations.
- **What could be added:** formulas for the start of bubbles (Saha and Zuber), for their growth (Levy) and for the slip ratio $S$ between steam and water. Calculated by hand for the same tests, the
  root mean square error would be:

| | Below boiling | Above |
| --- | --- | --- |
| TRANSFORM today | 0.16 | 0.12 |
| Bubble formulas, $S = 1$ | 0.13 | 0.16 |
| Bubble formulas, $S = 2$ | 0.07 | 0.07 |
| Bubble formulas, $S = (\rho_l/\rho_v)^{1/6}$ | 0.06 | 0.06 |

The bubble formulas help only together with a slip ratio above 1. The last two are the best of four that were tried on these tests, so they are a hint, not a proof.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare` | the steam share in six of the seven tubes against a heat balance by hand, within 0.01. It does not claim agreement with the measurement |

## References

- F. J. Collado, C. Monné, A. Pascau. *A New Heat Balance for Flow Boiling.* University of Zaragoza. Conditions: Table 1. Measured shares: read from Figures 3c and 7c; the last share of each test agrees with
  Table 1 within 0.002, and its height within 2 mm. Only at 3 MPa the figure ends 35 mm lower than the table; with the heights moved up by that much, the measured share where the heat balance reaches boiling would be 0.29 instead of 0.33.
- G. G. Bartolomei, V. G. Brantov, Yu. S. Molochnikov and others. *An Experimental Investigation of True Volumetric Vapour Content with Subcooled Boiling in Tubes.* Thermal Engineering 29 (1982) 132–135.
  The original measurements, as cited there.
