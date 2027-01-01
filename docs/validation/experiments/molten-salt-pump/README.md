# Molten salt reactor: delayed neutrons that drift out of the core

**In short:** in a reactor with liquid fuel, part of the delayed neutrons is lost, because the salt carries their precursors out of the core. In the Molten Salt
Reactor Experiment this cost 0.212 % of reactivity. TRANSFORM gives **0.28 % when only the graphite channels count as core, and 0.12 % when the two plenums count fully as well**:
the measurement lies between. With every part of the vessel weighted by its neutron flux it gives 0.25 % for a flux that is flat along the channels; the exact calculation gives 0.26 to 0.29 %, depending on that shape. After the pump stops, the loss dies away as measured, from 5 s on within 8 % of its start value. **After the pump starts, the calculated loss comes too early.**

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
| Core, choice 2 | lower plenum (3 % of the fissions), channels (91 %), upper plenum (6 %). The source gives 88 % for the channels and 3 % for the downcomer; the two are added here |
| Core, choice 3 | as choice 2, but a neutron counts as much as the flux where it is born (`SF_importance`): the share of the fissions over the time in each part, 0.066, 1.09 and 0.14 of the mean |
| Flow | follows the measured speed of the pump |
| Measured loss | from the position of the control rod: 0.212 % is the change from pump off to pump on, and every inch in between counts the same |

**Unless it is told otherwise, the kinetics model counts a delayed neutron the same wherever it is born in the volumes given to it.** In the real reactor, one from a plenum is worth less than one from
the middle of the core. That is why the first two choices bracket the measurement. Choice 3 takes the worth to be proportional to the flux. It uses the published shares and times only, and takes the flux as flat along the channels.

## Results

| | Measured | Channels only | With plenums | Plenums by their flux |
| --- | --- | --- | --- | --- |
| Lost reactivity, pump running | 0.212 % | 0.284 % | 0.117 % | 0.247 % |
| 5 s after the start | 0.05 % | 0.22 % | 0.06 % | 0.19 % |
| Highest value after the start | 0.28 % after 13 s | 0.33 % after 12.5 s | 0.16 % after 12.5 s | 0.29 % after 13 s |
| Left 2 s after the stop, as a share | 1.00 | 0.90 | 0.91 | 0.90 |
| Left 10 s after the stop, as a share | 0.49 | 0.50 | 0.52 | 0.51 |
| Left 30 s after the stop, as a share | 0.23 | 0.20 | 0.22 | 0.21 |

- **The peak** comes when the first salt that left the core returns to it with its precursors. In an exact calculation for salt that flows
  without mixing, the loss with channels only stays at its highest value, 0.34 %, from 10 to 17 s; with plenums it peaks at 0.20 % after 13 s. The volumes of the model mix the salt a little and
  make both lower: 0.33 % and 0.16 %. In the real loop, the salt mixes too.
- **The start is too fast** in the model: the measured loss begins about 3 s later. The salt flow was not measured. The model lets it follow the pump speed at once, but the
  salt has to be set in motion first.
- **The flux along the channels matters** for choice 3. The exact calculation, for the same shares:

  | Flux along the channels | Lost reactivity |
  | --- | --- |
  | flat | 0.256 % |
  | half a sine wave, 20 % longer than the channels at each end | 0.257 % |
  | the same, 13 % longer, the shape in ORNL-TM-0380 | 0.263 % |
  | the same, 10 % longer | 0.266 % |
  | the same, zero at the ends | 0.291 % |

  All are above the measurement, by 21 to 37 %. The flat case with the five mixed volumes per part of the test gives 0.247 %.
- **For comparison:** the report's own calculation gives 0.30 % with the channels only, and 0.222 % with the plenums weighted by how much a neutron born there is worth, from a calculation of the fast adjoint flux. Weights from the fission shares are only a first estimate.

The exact calculation gives 0.290 %, 0.118 % and 0.256 % with the pump running, and for the first two the same decay after the stop within 0.005.

## What this means for a model

- Give the kinetics model the whole vessel, with the worth of a neutron in each part (`SF_importance`). Take the worth from the adjoint flux of a neutronics code. Weights from the fission shares gave a loss that is 21 to 37 % too high, not clearly better than the channels alone.
- Without an adjoint flux, give it the graphite region only. The loss is then about a third too high.
- Do not add the plenums at full weight: that hides almost half of the loss.
- When the flow stops, the change over time is good with either choice. When it starts, the calculated loss comes seconds too early. Setting the salt in motion slowly explains only part of that: a hand calculation
  with a time constant of 3 s still gives 0.14 % after 5 s, against 0.05 % measured.
- A short peak is flattened by the volumes. Use more of them if the peak matters.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.MoltenSalt_PumpStartStop` | the share of the loss that is left 5 to 70 s after the pump stops against the measurement, within 0.05; the loss with the pump running against the exact calculation, within 3 %; with weights, against the same mixed volumes solved separately, within 0.1 % |

## References

- B. E. Prince, S. J. Ball, J. R. Engel, P. N. Haubenreich, T. W. Kerlin. *Zero-Power Physics Experiments on the Molten-Salt Reactor Experiment.* ORNL-4233, Oak Ridge National Laboratory, 1968.
  Loss: section 3.6. Precursor data: Table 2. Pump and rod over time: Figures 22 to 24, read from the figures.
- P. N. Haubenreich. *Prediction of Effective Yields of Delayed Neutrons in MSRE.* ORNL-TM-0380, Oak Ridge National Laboratory, 1962. Shape of the flux along the channels.
- S. J. Ball, T. W. Kerlin. *Stability Analysis of the Molten-Salt Reactor Experiment.* ORNL-TM-1070, Oak Ridge National Laboratory, 1965. Times in the circuit.
- E. L. Compere. *Fission Product Behavior in the Molten Salt Reactor Experiment.* ORNL-4865, Oak Ridge National Laboratory, 1975. Volumes and fission shares of the plenums, as cited in
  D. de Wet, M. S. Greenwood, *Status Report on the MSRE TRANSFORM Model*, ORNL/TM-2019/1359.
