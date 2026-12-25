# Water loop driven by heat alone

**In short:** heated water rises, cooled water sinks, and the loop flows without a pump. TRANSFORM
calculates how much the water warms up in the heater within 1.2 K of the measured value in all 49 steady
states. The thermometers were good to 1.1 K each, and the rise itself is only 0.6 to 6.5 K. So the test shows that nothing is badly wrong,
**but it cannot confirm the flow to a few percent**.

![Four layouts of the loop, and the temperature rise over the heater against the heater power, measured and calculated](figure.svg)

## The experiment

A rectangular loop of glass tube, 2.2 m high and 1.4 m wide, with an inner diameter of 26.9 mm, was built at the
Bhabha Atomic Research Centre in India. A wire around the tube heats the water, and a water jacket cools it. The heater can be at the bottom or in the left leg,
the cooler at the top or in the right leg, which gives four layouts. For each one the report
lists the heater power, the mean temperature of the loop and the temperature rise over the heater, from 55 to 1015 W.

Nothing sets the flow in such a loop: it follows from the small difference in weight between the warm and the cold side, 6 to 44 Pa,
against friction and bends.

## The model

| Part | How it is calculated |
| --- | --- |
| Tube | `Fluid.Pipes.GenericPipe_MultiTransferSurface`, 5 volumes in each straight run |
| Friction | `SinglePhase_Developed_2Region_NumStable`: laminar, turbulent, and a transition between Reynolds numbers of 2300 and 4000 |
| Bends and tees | loss coefficients of the report: 0.9 for each of four bends, 0.4 for each of three tees, put at the bends |
| Heater | the measured power, given evenly to the water |
| Cooler | takes the heat out evenly, as much as keeps the mean temperature of the loop at the measured value |
| Water | `Modelica.Media.Water.StandardWater` |

The dimensions are those of Table 12 of the report. No value was fitted to the measured temperature rise.

## Results

| Layout (heater, cooler) | Steady states | Mean difference | Root mean square | Largest |
| --- | --- | --- | --- | --- |
| horizontal, horizontal | 6 | -0.09 K | 0.47 K | -0.67 K |
| horizontal, vertical | 6 | +0.54 K | 0.61 K | +1.10 K |
| vertical, horizontal | 19 | +0.27 K | 0.61 K | +1.11 K |
| vertical, vertical | 18 | -0.03 K | 0.51 K | -1.00 K |

The difference is TRANSFORM minus measurement. Compared with the measured rise itself it is 24 % (root mean square), and up to 90 % for the smallest rises. In the laminar range the model also agrees within 3 % with a hand calculation from the formula for laminar flow in a round tube.

**Above about 500 W** TRANSFORM is high in 20 of 23 states, by up to 1.1 K. The water is then at 50 to 70 °C, and the
heat that the loop loses to the room is not in the model, because the report does not give it. It would make the measured rise smaller. Whether it explains the
difference is not shown.

## What this comparison does not show

- Whether the friction is right in detail. A calculation with laminar friction alone, without any turbulence, done by hand, also stays within 1.2 K in all 49 states.
- The volumes are not infinitely small. With 10 instead of 5 per run, the first result changes by 0.002 K with a horizontal heater and
  cooler, and rises from 2.32 to 2.35 K with both vertical (about 2.39 K for very fine volumes). That is small against the thermometers.
- The report also lists flow rates, but they are not a second measurement: they were calculated from the power and the
  temperature rise. The tests lock the calculated flow rate and do not compare it with those numbers.
- Only steady states are compared. With heater and cooler both horizontal, the real loop starts to swing at higher
  powers; this is not tested.
- Losses well below 1 Pa in one flow segment are smoothed in TRANSFORM and come out too large. In a loop with such a small
  drive, put the loss of a bend at one place: spread evenly over the pipe, the same coefficients made the
  rise about 7 % larger at 100 W.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.WaterLoop_HHHC`, `WaterLoop_HHVC`, `WaterLoop_VHHC`, `WaterLoop_VHVC` | the temperature rise of every steady state against the measured one, within 1.2 K; the first letter pair is the heater, the second the cooler, H for horizontal and V for vertical |

## References

- P. K. Vijayan and others. *Investigations on the effect of heater and cooler orientation on the steady state, transient and
  stability behaviour of single-phase natural circulation in a rectangular loop.* Report BARC/2001/E/034, Bhabha Atomic Research
  Centre, 2001. [Free copy at OSTI](https://www.osti.gov/etdeweb/servlets/purl/20975221). Data: Appendix 3; dimensions: Table 12.
