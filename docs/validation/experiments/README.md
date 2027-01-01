# TRANSFORM against published experiments

Eight published experiments, rebuilt with the library and compared with what was measured. Each page says what was done, how close TRANSFORM comes, and what that means for your own model.

**The short version:** the flow of two oil loops driven by heat comes out within 9 %; a water loop agrees too, but its thermometers were too coarse for a close check. The pressure of a small pressurizer follows the measurement within a sixth of its rise while water flows, and within a third afterwards. Delayed neutrons that drift are off by a third to a half in size, because the kinetics model
does not weight where a neutron is born, but the change over time after a pump stop is right. **Four things work only with the right choice** (steam at low flow in a rod bundle, rods after dryout, a pressurizer, bubbles in water that is
still too cold to boil), and **one needs a measured number**: the speed at which a thin metal wall takes up gas at low pressure.

| Experiment | How close | Verdict |
| --- | --- | --- |
| [Water loop driven by heat](water-loop/README.md) | temperature rise within 1.2 K in 49 states; the rise is only 0.6 to 6.5 K, and the thermometers were good to 1.1 K | ✅ agrees, but the test is coarse |
| [Two coupled oil loops driven by heat](coupled-loops/README.md) | upper flow within 2.5 %, lower flow within 7.4 %, in 25 states; other data for the oil move the result by 2 % | ✅ agrees |
| [Pressurizer: water pushed in and drawn off](pressurizer/README.md) | within 0.024 MPa of a rise of 0.153, and 0.007 MPa of a fall of 0.052, while water flows; later up to 0.045 MPa | ✅ agrees, **if** the wall can take heat and the exchange at the water surface is off |
| [Molten salt reactor: delayed neutrons that drift](molten-salt-pump/README.md) | lost reactivity 0.28 % or 0.12 %, depending on what counts as core, and 0.26 to 0.29 % with the whole vessel weighted by its flux; measured 0.21 %. The decay after a pump stop agrees; after a start the model is seconds too fast | 🟡 brackets the measurement |
| [Rod bundle cooled by steam alone](rod-bundle-steam/README.md) | standard choice: within about 130 K at higher flow, 255 to 620 K too hot at low flow. Formula of the report with radiation switched on: within 130 K at all flows | 🟡 use the formula on the page |
| [Rod bundle after dryout](rod-bundle-film-boiling/README.md) | up to a steam quality of 1: the default after dryout gives 53 to 106 % of the measured coefficient, Groeneveld's formula 63 to 107 %, steam as hot as the drops 1.4 to 2.8 times; from 1 to 1.2 the default gives 1.17 times on average | 🟡 set where dryout is; most rods come out too hot |
| [Steam that condenses in a tube](condensing-tube/README.md) | heat flux 16 % off on average over 363 places of 58 runs, 86 % of them within 30 %; total steam condensed 0.87 to 1.07 times the measured amount | ✅ agrees; the inlet at high heat flux (0.73 times) and the last part of the tube are less certain |
| [Steam bubbles in water that is too cold to boil](subcooled-boiling/README.md) | pipe model: no steam where 16 to 38 % was measured. With two functions that you call yourself: within 0.11, at 3 MPa within 0.20 | 🟡 use the functions on the page; pressure loss and density do not know this steam |
| [Deuterium through a palladium membrane](deuterium-palladium/README.md) | same as the code TMAP8 with the same uptake law; with textbook data 3 to 8 times too high in the range of the data, up to 90 times below it. With a speed of the surface set from the lowest pressures: -3 to +52 % at the others | 🟡 the speed has to be measured for each surface |

The rod bundle counts as one experiment with two kinds of test, so there are nine pages.

## What to take from this for a model

| If your model has | then |
| --- | --- |
| natural circulation | expect the flow within about 5 to 10 %, once the pressure losses of the fittings are right. Check which flow area each loss coefficient belongs to, and compare the viscosity of your fluid with a second source |
| a pressurizer or another tank with steam above water | connect the wall in the steam to a wall with heat capacity |
| liquid fuel that circulates | give the kinetics model the moderated core only; the lost reactivity is then about a third too high |
| steam between rods, above all at a Reynolds number below about 4000 | use the formula with the steam properties at the rod, set `lambda` too, and switch on `use_RadHT`. Below a Reynolds number at the rod of 2000 it is outside its published range, though it came close here |
| steam that condenses in a tube | the boiling models do it by themselves at a wall colder than saturation. Expect the total heat flow within about 15 % and local values within about 30 %; pure steam only, and not above about 97 bar |
| tubes or rods after dryout | use one of the boiling models `Alphas_TwoPhase_3Region`, `_4Region` or `_5Region`, and set `x_CHF` to the steam quality at dryout less `dx_CHF` |
| boiling where the first bubbles matter | the library is not enough yet |
| thin metal walls in hydrogen, deuterium or tritium at low pressure | use `SolubilityInterface_finiteRate` with a speed measured on a similar surface; in equilibrium at the surface the flow comes out far too high |

## How the comparison was made

- **Published data only.** Every page names its report. Where a value was read from a figure, the page says so.
- **Nothing was fitted here to the measurement that is compared.** One curve on the palladium page uses an uptake law that others had fitted to that experiment; the page says so; for another curve there, the speed of the surface was set from the lowest pressures and compared only at the others. Where a model takes a measured value as input (a loss coefficient, a heat loss, a rod temperature, an uptake law), the page lists it.
- **An independent calculation.** The flow loops, the drifting neutrons, the steam share and the membrane were also calculated by hand or in a short script, and TRANSFORM agrees with that.
- **An independent check.** Every page was checked by a separate review (an AI session that had not written it) and corrected. It recalculated the tables from the results and compared the inputs with the reports. Two things it could not check: values read from pictures, and the original papers behind the palladium and boiling data, which are used here as others quote them.
- **They stay checked.** Each experiment is a test in `TRANSFORMTest.Experiments`, run in Dymola and OpenModelica on Linux and Windows. A change of the library that moves a result shows up there.
  Not every test claims agreement with the measurement: its description says what it is checked against.
