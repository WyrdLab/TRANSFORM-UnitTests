# Molten salt reactor: delayed neutrons that drift out of the core

**In short:** in a reactor with liquid fuel, part of the delayed neutrons is lost, because the salt carries their precursors out of the core. In the Molten Salt
Reactor Experiment this cost 0.212 % of reactivity. TRANSFORM gives **0.28 % when only the graphite channels count as core, and 0.12 % when the two plenums count fully as well**:
the measurement lies between. After the pump stops, the loss dies away as measured, within 7 % of its start value.

![Reactivity over time after the pump starts and after it stops, measured and calculated](figure.svg)

## The experiment

Oak Ridge, 1965, at almost zero power, so that no temperature changes. The fuel pump was started, and in another run stopped. A controller moved a control rod
so that the power stayed the same. The movement of the rod shows how much reactivity the moving salt takes away.

| | |
| --- | --- |
| Fuel flow | 1200 gallons per minute (0.0757 m³/s) |
| Time in the graphite channels | 8.46 s |
| Time in the rest of the circuit | 16.73 s |
| Lost reactivity, measured | 0.212 ± 0.004 % |

## The model

| Part | How it is calculated |
| --- | --- |
| Power and precursors | `PointKinetics_L1_atomBased_external`, six groups with the values of the report |
| Salt | two pipes in a circle; the precursors are trace substances that flow along and decay |
| Core, choice 1 | the graphite channels only |
| Core, choice 2 | lower plenum (3 % of the fissions), channels (91 %), upper plenum (6 %) |
| Flow | follows the measured speed of the pump |

**The kinetics model counts a delayed neutron the same wherever it is born in the volumes given to it.** In the real reactor, one from a plenum is worth less than one from
the middle of the core. That is why the two choices bracket the measurement.

## Results

| | Measured | Channels only | With plenums |
| --- | --- | --- | --- |
| Lost reactivity, pump running | 0.212 % | 0.284 % | 0.117 % |
| Highest value after the start | 0.28 % after 13 s | 0.33 % after 12.5 s | 0.16 % after 12.5 s |
| Left 10 s after the stop, as a share | 0.49 | 0.50 | 0.52 |
| Left 30 s after the stop, as a share | 0.23 | 0.20 | 0.22 |

- **The peak** comes when the first salt that left the core returns to it with its precursors. The model gives the right moment.
- **The start is too fast** in the model: the measured loss begins about 3 s later. The salt flow was not measured. The model lets it follow the pump speed at once, but the
  salt has to be set in motion first.
- **For comparison:** the report's own calculation gives 0.30 % with the channels only, and 0.222 % with the plenums weighted by how much a neutron born there is worth.

With more volumes the loss with channels only goes from 0.284 % to 0.289 %.

## What this means for a model

- Give the kinetics model the graphite region only. The lost reactivity is then about a third too high.
- Do not add the plenums at full weight: that hides almost half of the loss.
- What happens over time, after the flow changes, is good with either choice.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.MoltenSalt_PumpStartStop` | the share of the loss that is left 5 to 70 s after the pump stops against the measurement, within 0.05; the loss itself stays as calculated here |

## References

- B. E. Prince, S. J. Ball, J. R. Engel, P. N. Haubenreich, T. W. Kerlin. *Zero-Power Physics Experiments on the Molten-Salt Reactor Experiment.* ORNL-4233, Oak Ridge National Laboratory, 1968.
  Loss: section 3.6. Precursor data: Table 2. Pump and rod over time: Figures 22 to 24, read from the figures.
- S. J. Ball, T. W. Kerlin. *Stability Analysis of the Molten-Salt Reactor Experiment.* ORNL-TM-1070, Oak Ridge National Laboratory, 1965. Times in the circuit.
- E. L. Compere. *Fission Product Behavior in the Molten Salt Reactor Experiment.* ORNL-4865, Oak Ridge National Laboratory, 1975. Volumes and fission shares of the plenums, as cited in
  D. de Wet, M. S. Greenwood, *Status Report on the MSRE TRANSFORM Model*, ORNL/TM-2019/1359.
