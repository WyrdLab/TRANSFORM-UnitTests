# Pressurizer: water pushed in and drawn off

**In short:** `Fluid.Volumes.Pressurizer` follows the pressure of a small steam and water tank to within 0.024 MPa while cold water is pushed in, and
to within 0.007 MPa while hot water is drawn off, without any fitted number. For comparison: the measured pressure changes by 0.153 and 0.052 MPa in that time.
After the flow has stopped, the difference grows to 0.045 and 0.015 MPa. For that, **the steel wall must be able to take heat from the steam, and the exchange
between steam and water surface must be off when cold water enters from below.** Either one done differently gives a completely wrong pressure.

![Pressure over time in both tests, measured and calculated](figure.svg)

## The experiment

A closed steel tank at the Massachusetts Institute of Technology, 1.14 m high and 0.203 m wide with a wall of 9.5 mm, held water with steam above it.

| | Cold water pushed in | Hot water drawn off |
| --- | --- | --- |
| Pressure at the start | 0.699 MPa | 0.865 MPa |
| Water level, start to end | 0.36 to 0.84 m | 0.75 to 0.24 m |
| Time of the flow | 22 to 85 s | 6.5 to 62.5 s |
| Temperature of the water that enters | 24 °C | |

## The model

| Part | How it is calculated |
| --- | --- |
| Water and steam | `Fluid.Volumes.Pressurizer`: one temperature for the water, one for the steam, one pressure |
| Flow | constant, so that it gives the measured change of the level |
| Wall in the steam, with the lid | `Conduction_1D`, 10 layers over the thickness, insulated outside |
| Steam to wall | 10 000 W/(m² K) when steam condenses (a film of water half a meter high), 10 W/(m² K) when the wall has dried |
| Steam to water surface | none: in the tests the cold water stays at the bottom, and hot water lies under the steam |

The report states 0.35 kg/s for the water drawn off. That does not fit its own levels, which give 0.26 kg/s. The levels are used here.

## Results

| | Measured | TRANSFORM |
| --- | --- | --- |
| Cold water in: highest pressure | 0.852 MPa | 0.876 MPa |
| Cold water in: pressure at 149 s | 0.796 MPa | 0.841 MPa |
| Hot water out: pressure at 60 s | 0.813 MPa | 0.819 MPa |
| Hot water out: pressure at 149 s | 0.806 MPa | 0.820 MPa |

- **The wall decides.** Steam condenses on the steel and gives it heat. Without that the pressure would go to 2.3 MPa.
- **After the flow has stopped** the measured pressure keeps falling, and the calculated one levels out. The model has no heat loss to the room and no heat
  flow along the wall to the cold water.
- **The reading of the figure** is a source of error of its own: a table of the report gives 0.817 MPa at the end of the second test, its figure 0.806 MPa.
- **For comparison:** two established plant codes, APROS and TRACE, reach 0.834 and 0.809 MPa in the first test.

How much the assumptions matter for the highest pressure in the first test:

| Change | Highest pressure |
| --- | --- |
| Steam to wall 5 000 or 20 000 instead of 10 000 W/(m² K) | 0.890 or 0.869 MPa |
| Levels of the report's table (0.35 to 0.86 m) instead of its figure | 0.896 MPa |
| Steam to water surface switched on with the values of the library example `Pressurizer_withWall_Test` | falls to 0.055 MPa |

## What this means for a model

- Give the wall in the steam its heat capacity: `heatPort_WV` to a wall, or `Pressurizer_withWall`.
- The water has one temperature. When cold water enters from below, that is far too cold for the surface, where hot water floats. Leave
  `MassTransfer_VL` and `HeatTransfer_VL` at zero then. With spray or strong mixing this advice does not hold, and this experiment does not test it.
- The tank is small, so its wall matters more than in a power plant.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.Pressurizer_Surge` | both pressures against the measured curves, within 0.03 MPa while water enters and 0.02 MPa while and after it is drawn off (the time after water has entered is not checked against the measurement); everything stays as calculated here |

## References

- E. Takasuo. *Modeling of Pressurizer Using APROS and TRACE Thermal Hydraulic Codes.* VTT Tiedotteita 2339, Espoo, 2006. [Free copy](https://publications.vtt.fi/pdf/tiedotteet/2006/T2339.pdf).
  Tank, conditions and curves: section 3.2, Figures 49 and 51. The measured curves were read from these figures, to about 0.001 MPa.
- S. Kim. *An Experimental and Analytical Model of a PWR Pressurizer During Transients.* Thesis, Massachusetts Institute of Technology, 1984. The original experiment, as cited there.
