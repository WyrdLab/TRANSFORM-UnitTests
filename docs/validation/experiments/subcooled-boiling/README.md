# Steam bubbles in water that is still too cold to boil

**In short:** at a hot wall, bubbles form before the water as a whole reaches its boiling point. **TRANSFORM does not have this effect.** Where the heat balance just reaches boiling,
16 to 38 % of the cross section was measured to be steam, and TRANSFORM has none. A few percent of steam quality later, the two agree within about 0.17, on average within 0.01.

![Steam share over the height of the tube, measured and calculated, for four tests](figure.svg)

## The experiment

Moscow Power Institute, 1970s. Water flows up through an electrically heated steel tube. A gamma ray through the tube measures the share of the cross section that is steam.

| | |
| --- | --- |
| Tube | 12 mm inside, heated length up to 1.5 m |
| Pressure | 3.0 to 14.7 MPa |
| Mass flow per area | about 1000 kg/(m² s) |
| Heat flux | 0.44 to 1.70 MW/m² |
| Water at the inlet | 36 to 140 K below the boiling point |
| Accuracy of the steam share | ±0.04 |

Seven of the 24 published tests are used here.

## The model

A `GenericPipe_MultiTransferSurface` with 10 volumes and even heating. Its water, like all water in the library, is **in equilibrium**: a volume holds steam only when its average enthalpy
is above that of boiling water. The steam share follows from the quality with `alphaV_Homogeneous_wSlipRatio`, with steam and water equally fast (slip ratio 1, the default).

## Results

| Quality from the heat balance | Points | Measured steam share, average | TRANSFORM minus measured, average | Largest difference |
| --- | --- | --- | --- | --- |
| below 0 (water too cold to boil) | 53 | 0.13 | −0.13 | 0.36 |
| the last part of these, −0.03 to 0 | 15 | 0.22 | −0.22 | 0.36 |
| 0 to 0.03 | 17 | 0.35 | −0.09 | 0.26 |
| above 0.03 | 15 | 0.49 | +0.01 | 0.17 |

- **At 11 MPa and below** the calculated share ends 0.03 to 0.11 too high, because steam is really faster than water. **At 14.7 MPa** it is still 0.08 too low at the end of the tube.
- **A slip ratio above 1** lowers the share everywhere. It helps where the share is too high, and makes the start of boiling worse.
- **The calculation itself is right** for water in equilibrium: it agrees with a heat balance by hand within 0.0001.

## What this means for a model

- **Fine:** heat balance, outlet quality, and steam share well into boiling.
- **Not covered:** anything that depends on the first bubbles. Examples are the reactivity of a boiling water reactor in the lower core, the steam share in a hot channel of a pressurized water reactor,
  and the start of flow oscillations.
- A published formula for the start of bubbles (Saha and Zuber) with one for their growth (Levy) and a slip ratio, calculated by hand for the same tests, brings the scatter (rms) from 0.16 to 0.06 below boiling and from 0.12 to
  0.06 above. The library does not have these yet.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.SubcooledBoiling_SteamShare` | the steam share against a heat balance by hand, within 0.01. It does not claim agreement with the measurement |

## References

- F. J. Collado, C. Monné, A. Pascau. *A New Heat Balance for Flow Boiling.* University of Zaragoza. Conditions: Table 1. Measured shares: read from Figures 3c and 7c; the last point of each test agrees with
  Table 1 within 0.002.
- G. G. Bartolomei, V. G. Brantov, Yu. S. Molochnikov and others. *An Experimental Investigation of True Volumetric Vapour Content with Subcooled Boiling in Tubes.* Thermal Engineering 29 (1982) 132–135.
  The original measurements, as cited there.
