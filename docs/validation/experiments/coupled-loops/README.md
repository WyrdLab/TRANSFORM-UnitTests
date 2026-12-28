# Two coupled oil loops driven by heat alone

**In short:** heat drives the oil round two loops that share a heat exchanger. TRANSFORM gives the flow of the upper loop **within 2.5 %, and that of the lower loop within 7.4 %, in all
25 steady states**. Other reasonable data for the oil or the cooler move the upper flow by 2 %, so trust the result to a few percent, not to the last digit. With a pressure loss that a formula from tests gives,
**check which pipe the velocity in the formula belongs to**: here the wrong choice would cost 18 % of the flow.

![Flow in both loops over the heat, measured and calculated, for three temperatures behind the cooler](figure.svg)

## The experiment

CIET at the University of California, Berkeley, is a small copy of a reactor cooled by molten salt. Oil (Dowtherm A) stands in for the salt. In these tests all pumps are off.

| | Lower loop | Upper loop |
| --- | --- | --- |
| Job | takes heat from the heater to the heat exchanger | takes it from there to a cooler high up |
| Length around | 9.0 m | 12.2 m |
| Height | 3.9 m | 5.2 m |
| Flow | 17 to 38 g/s | 23 to 47 g/s |

The fan of the cooler holds the oil behind it at 35, 40 or 46 °C.

## The model

| Part | How it is calculated |
| --- | --- |
| Pipes | `GenericPipe_MultiTransferSurface`, straight run by straight run, with friction and weight of the oil |
| Heat exchanger | `GenericDistributed_HX` with `ShellAndTubeHX`: 19 tubes in a shell, `Nus_SinglePhase_2Region` on both sides |
| Mixers, flow meters, cooler, bends | loss coefficients of the report; those of the mixers and flow meters were measured |
| Cooler | the upper half of its vertical run holds hot oil, the lower half cooled oil, as in the report. The report chose this after its flows had come out too high |
| Heat lost by the upper loop | conduction through 50.8 mm of fiberglass |
| Heat lost by the lower loop | as measured (difference of the heat given and the heat passed on), spread over its pipes |
| Oil | `LinearDOWTHERM_A_95C`, set for 60 °C and with the density line of the report |

## Results

| Difference to the measured flow | Average | Scatter around it | Lowest | Highest |
| --- | --- | --- | --- | --- |
| Upper loop, 25 states | +1.4 % | 0.5 % | +0.2 % | +2.5 % |
| Lower loop, 25 states | +1.8 % | 2.7 % | −2.5 % | +7.4 % |

- **What the choices are worth.** With the viscosity of the report, which is 4 to 6 % lower than that of the maker of the oil, used here, at 45 to 65 °C, the upper flow is 2.3 % too high on average. With the whole
  vertical run of the cooler cold, it is about 3.3 % too high.
- **The heat exchanger is not confirmed by this test.** The oil enters its shell at 69 to 180 °C. The report found its own calculated oil temperature too high there and raised the heat transfer to
  match the measurement. Better heat transfer would make this oil colder and the lower flow smaller.
- **The largest differences** are at the highest power with 40 and 46 °C behind the cooler. There the measured lower flow stops rising or falls; the calculated one goes on.
- **For comparison:** the system code SAM reaches 0.04 % on average (scatter 0.5 %) when each loop is calculated alone, and 0.4 % (2.5 %) and 1.2 % (2.8 %) for the two together (upper and lower). Its heat losses and
  its heat exchanger were adjusted to the tests.
- **Uncertainty of the measurement.** The report shows it for the lower flow. The calculated flow lies inside in 19 of 24 states.
- **The number of volumes** does not matter: 2, 3 or 4 in each straight run give the same averages within 0.3 %.

## What this means for a model

- **Loss formula of the cooler.** The report gives `400 + 52000/Re`. With the velocity in the 1 inch pipe, the flow comes out 18 % too low. The report does not say where the velocity
  belongs. With that in the 12 thin tubes of the cooler, which together have 2.2 times the flow area, its own published solution comes out within 1 %.
- **Density of the oil.** `d_T` of Dowtherm A is fitted from 15 to 300 °C. Its slope is 5 % steeper than that of the report near 60 °C, which gives 2 % more flow when heat alone drives the oil.
- **Where to join the tank.** Join it to a volume (`fluidPorts` of a pipe), not between two pipes. Between two pipes, the solver can stop when the small flow to the tank turns round.
- **Tolerance.** Friction in a short piece of pipe is well below 1 Pa here. Use 1e-7, and no needlessly short volumes.
- **Settings in `systemTF`** for start and inertia do not reach the pipes. Set `energyDynamics` and `momentumDynamics` in each pipe.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.CoupledLoops_NaturalCirculation` | the flow of the upper loop in 25 states within 3 % and that of the lower loop within 9 % of the measured ones |

## References

- L. Zou, R. Hu, A. Charpentier. *SAM Code Validation Using the Compact Integral Effects Test (CIET) Experimental Data.* ANL/NSE-19/11, Argonne National Laboratory, 2019. [Free copy](https://www.osti.gov/servlets/purl/1571236).
  Dimensions: Table A.1. Loss coefficients: Figure A.1. Heat: Tables 3.2 and 3.4. Measured flows: read from Figures 3.4 and 3.7.
- L. Zou, G. Hu, D. O'Grady, R. Hu. *Code Validation of SAM Using Natural-Circulation Experimental Data from the Compact Integral Effects Test (CIET) Facility.* The lower flow of one state (3.03 kW, 35 °C), missing in the figure: Table 4.
- N. Zweibaum. *Experimental Validation of Passive Safety System Models: Application to Design and Optimization of Fluoride-Salt-Cooled, High-Temperature Reactors.* PhD dissertation, University of California, Berkeley, 2015. The original measurements, as cited there.
- Tubes of the cooler and thickness of the insulation: `TRANSFORM.Examples.CIET_Facility`.
