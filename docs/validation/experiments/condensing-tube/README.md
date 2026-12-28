# Steam that condenses in a tube

**In short:** steam flows down a cooled tube and becomes water. **Over all 58 published runs TRANSFORM's heat flux is 16 % off on average; 86 % of the 363 measured places are within 30 %.** The steam condensed over the measured length is 0.87 to 1.07 times the measured amount.
The two ends are less certain: at the inlet the heat flux is 0.49 to 2.74 times the measured one (mean 0.89), and at the last place, where little steam is left, 0.19 to 1.52 times.

![Heat flux to the wall along the tube, measured and calculated, for four runs](figure.svg)

![Calculated against measured heat flux at all 363 places, with lines at 30 % above and below](all-runs.svg)

## The experiment

Measured by Goodykoontz and Dorsch at NASA. Steam flows down a copper tube that is cooled by water from outside. The heat flux, the pressure and the temperature of the wall are given along the tube.

| | |
| --- | --- |
| Tube | vertical, 7.4 mm (0.293 inch) inside |
| Steam at the inlet | 0.9 to 2.6 bar, quality 0.96 to 1.00 |
| Pressure along the tube | 0.24 to 2.62 bar |
| Mass flow per area | 88 to 456 kg/(m² s) |
| Heat flux | 0.17 to 2.2 MW/m² |
| Wall below saturation | 6 to 66 K |

All 58 runs of table I of the report are used, with the 367 rows for which it gives a heat transfer coefficient. The rows after them, at the end of condensation, have none and are not compared. Four of the 367 rows are left out because their numbers contradict each other: run 166 at 2.25 ft and run 185 at 5.48 ft (heat flux, temperature difference and coefficient), run 178 at 5.98 ft and run 209 at 2.50 ft (saturation temperature against the wall temperature or the pressure).

## The model

`Alphas_TwoPhase_4Region` and `Alphas_TwoPhase_5Region` with their defaults, one segment that moves along the tube. The measured pressure, wall temperature and mass flow are given. The quality follows from the calculated heat flux, so an
error at the inlet acts on what comes after it. Nothing was fitted to the measurement.

At a wall colder than saturation both models use Shah's correlation of 1979 ([equations](../../wall-heat-transfer-models/README.md#boiling-dryout-and-condensation-in-a-channel)). The data behind the correlation include steam in tubes; whether these runs are among them was not checked.

## Results

Heat flux, calculated over measured, by how much of the steam has condensed at that place:

| Condensed so far (measured) | Places | Mean | Mean deviation | Smallest and largest |
| --- | --- | --- | --- | --- |
| less than a quarter | 80 | 0.95 | 21 % | 0.49 to 2.74 |
| a quarter to a half | 64 | 0.99 | 11 % | 0.62 to 1.27 |
| a half to three quarters | 81 | 1.02 | 8 % | 0.78 to 1.30 |
| three quarters to 90 % | 71 | 0.93 | 15 % | 0.35 to 1.61 |
| more than 90 % | 67 | 0.84 | 25 % | 0.19 to 1.52 |

- **At the inlet** the calculated value is too low where the wall takes much heat: with more than 1.4 MW/m² measured it is 0.73 times the measured one on average (25 runs), below that 1.01 times (33 runs).
- **The largest value, 2.74,** belongs to run 175, whose measured heat flux at the inlet is the smallest of all: 0.17 MW/m². A comparable run (164) has 0.55.
- **The two models give the same** here: the flow is turbulent everywhere.
- **The formula alone,** with the quality from the measured heat flux, gives on average 0.92 times the measured coefficient above a quality of 0.8, 1.01 and 1.02 times between 0.8 and 0.2, and 0.87 times below 0.2 (single values there 0.13 to 1.71).

## What this means for a model

- **Fine:** the total heat flow and the length that a condensing tube needs, for steam at about 1 to 2 bar.
- **Rough:** the first part of a tube that is cooled hard, and the last part, where the flow is nearly all water.
- **Not covered:** higher pressure, wider tubes, superheated steam, slow flow, steam with air in it, and the pressure loss.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.CondensingTube_Steam` | ten of the 58 runs, 124 to 378 kg/(m² s), taken before the others were looked at and without a rule. The heat flux of runs 165, 178, 185 and 212 with 4 regions and of run 187 with 5 regions against the measurement at the start and at 25, 50 and 75 % of the measured length, within 35 %; the steam condensed so far over the measured amount, mean of the ten runs, 0.9 to 1.2. The other 48 runs were calculated once with the same model for the table and the figure above |

## Sources

- Goodykoontz, J. H. and Dorsch, R. G. *Local heat-transfer coefficients and static pressures for condensation of high-velocity steam within a tube.* NASA TN D-3953, 1967, table I. https://ntrs.nasa.gov/citations/19670015131
- Shah, M. M. *Int. J. Heat Mass Transfer* 22, 547-556, 1979; printed as equation 1 in *Inventions* 7(4), 114, 2022. https://doi.org/10.3390/inventions7040114
