# TRANSFORM against published experiments

Seven published experiments, rebuilt with the library and compared with what was measured. Each page says what was done, how close TRANSFORM comes, and what that means for your own model.

**The short version:** flow driven by heat, heat exchangers in slow flow, a pressurizer and drifting delayed neutrons come out well, with nothing fitted to these measurements.
**Four things do not, or only with the right choice:** steam at low flow in a rod bundle, rods after dryout, bubbles in water that is still too cold to boil, and gas entering thin metal at low pressure.

| Experiment | How close | Verdict |
| --- | --- | --- |
| [Water loop driven by heat](water-loop/README.md) | temperature rise within 1.2 K in 49 states; the thermometers were good to 1.1 K | ✅ agrees |
| [Two coupled oil loops driven by heat](coupled-loops/README.md) | upper flow within 1.7 % in 25 states, lower flow within 8 % in 24 | ✅ agrees |
| [Pressurizer: water pushed in and drawn off](pressurizer/README.md) | pressure within 0.024 MPa and 0.007 MPa of about 0.8 while water flows | ✅ agrees, **if** the wall can take heat and the exchange at the water surface is off |
| [Molten salt reactor: delayed neutrons that drift](molten-salt-pump/README.md) | lost reactivity 0.28 % or 0.12 %, depending on what counts as core; measured 0.21 % | 🟡 brackets the measurement; the change over time agrees |
| [Rod bundle cooled by steam alone](rod-bundle-steam/README.md) | rods within about 130 K at higher flow, 255 to 620 K too hot at low flow | 🟡 needs another heat transfer choice at low flow |
| [Rod bundle after dryout](rod-bundle-film-boiling/README.md) | 4-region model 63 to 107 % of the measured coefficient, 5-region model 1.4 to 2.7 times | 🟡 use the 4-region model |
| [Steam bubbles in water that is too cold to boil](subcooled-boiling/README.md) | no steam where 16 to 38 % was measured; agrees on average once well into boiling | 🔴 effect is missing |
| [Deuterium through a palladium membrane](deuterium-palladium/README.md) | same as the code TMAP8 with the same uptake law; 3 to 90 times too high with textbook data | 🔴 surface speed is missing |

The rod bundle counts as one experiment with two kinds of test, so there are eight pages.

## What to take from this for a model

| If your model has | then |
| --- | --- |
| natural circulation | trust it to a few percent, once the pressure losses of the fittings are right. Check which flow area each loss coefficient belongs to |
| a pressurizer or another tank with steam above water | connect the wall in the steam to a wall with heat capacity |
| liquid fuel that circulates | give the kinetics model the moderated core only; the lost reactivity is then about a third too high |
| steam between rods at a Reynolds number below about 4000 | do not use the standard heat transfer choice |
| tubes or rods after dryout | use `Alphas_TwoPhase_4Region` |
| boiling where the first bubbles matter | the library is not enough yet |
| thin metal walls in hydrogen, deuterium or tritium at low pressure | expect a flow that is far too high |

## How the comparison was made

- **Published data only.** Every page names its report. Where a value was read from a figure, the page says so.
- **Nothing is fitted to the measurement that is compared.** Where a model takes a measured value as input (a loss coefficient, a heat loss, a rod temperature, an uptake law), the page lists it.
- **An independent calculation.** The flow loops, the drifting neutrons, the steam share and the membrane were also calculated by hand or in a short script, and TRANSFORM agrees with that.
- **They stay checked.** Each experiment is a test in `TRANSFORMTest.Experiments`, run in Dymola and OpenModelica on Linux and Windows. A change of the library that moves a result shows up there.
  Not every test claims agreement with the measurement: its description says what it is checked against.
