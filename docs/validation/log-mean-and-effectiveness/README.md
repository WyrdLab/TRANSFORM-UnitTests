# Log mean temperature difference and effectiveness-NTU relations

This page covers the log mean temperature difference that `TRANSFORM.HeatExchangers` uses
(`Utilities.Functions.logMean`, `Utilities.Functions.LMTD`, `UAdT_lm` and the exchangers `LMTD_HX_*`),
the effectiveness of a shell and tube exchanger with several shell passes
(`EffectivenessNTU_Relations.ShellAndTube`), counter flow with equal heat capacity rates
(`EffectivenessNTU_Relations.ConcentricTube`), all arrangements when one fluid boils or condenses, and the
steady exchanger built on these relations (`EffectivenessNTU_HX`). It also has the test of the exchangers of
mixed volumes, `Simple_HX` and `Simple_HX_A`, without heat transfer.

## Equations

With the temperature differences $\Delta T_x$ and $\Delta T_y$ between the two fluids at the two ends:

$$\Delta T_{lm} = \frac{\Delta T_x - \Delta T_y}{\ln(\Delta T_x / \Delta T_y)}, \qquad Q = UA\, \Delta T_{lm}$$

- Both differences negative give a negative log mean, so the heat flows from side 2 to side 1.
- Equal differences give 0/0; the limit is the difference itself. `logMean` uses a series when the two
  are within 5 % of each other, `LMTD` and `UAdT_lm` the arithmetic mean when they are within a relative 1e-6.
- When one difference goes to zero the log mean goes to zero too, with an infinite slope. Below 0.01 K (1 % of
  `small_dT`, or 1 % of the other difference if that is less) `logMean` follows a cubic instead, with the value and the slope
  of the log mean at 0.01 K and zero at 0 K. In `LMTD_HX_Q` the end difference then differs from the exact one by less than 0.01 K. `LMTD_HX_UA` and
  `LMTD_HX_A` follow the log mean down to 1e-8 K.
- Crossed temperatures can appear while the solver of `LMTD_HX_Q` searches for the heat flow. There it uses a line below zero in place
  of the zero, which leads back to the solution; the solution never lies on it.
- Two differences of opposite sign mean that the temperatures of the fluids cross, which no exchanger can do. `logMean`
  and `LMTD` then give zero, `LMTD` with a warning. `LMTD_HX_A` and `LMTD_HX_UA` warn that `UA` has no meaning, and `UAdT_lm` stops with a message.

For $n$ shell passes in series, each with an even number of tube passes, with $C_r = C_{min}/C_{max}$:

$$\varepsilon_1 = \frac{2}{1 + C_r + \sqrt{1 + C_r^2}\,\dfrac{1 + e^{-NTU_1\sqrt{1 + C_r^2}}}{1 - e^{-NTU_1\sqrt{1 + C_r^2}}}}, \qquad NTU_1 = \frac{NTU}{n}$$

$$\varepsilon = \frac{F - 1}{F - C_r}, \qquad F = \left(\frac{1 - \varepsilon_1 C_r}{1 - \varepsilon_1}\right)^n$$

The formula for $\varepsilon_1$ is exact for two tube passes and is used for every even number. More passes give slightly less heat: for the exchanger of Example 11-9 below, eight passes give 38,364 W and two give 38,380 W.

For $C_r = 1$ this is 0/0; the limit is $\varepsilon = n\varepsilon_1/(1 + (n - 1)\varepsilon_1)$, and for
`ConcentricTube` in counter flow $\varepsilon = NTU/(1 + NTU)$. Both use the limit from $C_r = 1 - 10^{-6}$, so
that rates equal only up to rounding are handled too.

For a fluid that boils or condenses $C_r = 0$, and the formula of every arrangement gives $\varepsilon = 1 - e^{-NTU}$.
In cross flow with one stream mixed (`Crossflow`), $\varepsilon = (1 - e^{-C_r (1 - e^{-NTU})})/C_r$ if the larger rate is mixed and
$\varepsilon = 1 - e^{-(1 - e^{-C_r NTU})/C_r}$ if the smaller one is. With both unmixed it is
$\varepsilon = 1 - \exp\left(NTU^{0.22} (e^{-C_r NTU^{0.78}} - 1)/C_r\right)$. All of these are 0/0 at $C_r = 0$; `Crossflow` uses at least $C_r = 10^{-6}$ in them, where they are at the limit
within a relative 1e-6 up to $NTU$ = 4.

`LMTD_HX_A` finds the area for a given heat flow from $UA = A/(1/\alpha_1 + 1/\alpha_2)$. `Sizing.Sizing_EffectivenessNTU` solves

$$Q = C_1 (T_{1,in} - T_{1,out}) = C_2 (T_{2,out} - T_{2,in}) = \varepsilon\, C_{min} (T_{1,in} - T_{2,in}), \qquad NTU = \frac{UA}{C_{min}}$$

for the outlet temperatures of a known exchanger (`Option1`) or for its area (`Option2`); this is for stream 1 as the hot one. If stream 2 is, with `hotStream1 = false`, the streams change places. The difference of the outlet temperatures is $1 - \varepsilon (1 + C_r)$ times that of the inlets, so it is never larger in size. An assertion checks this and that the difference of the inlets, hot minus cold, is not negative.
For $\varepsilon (1 + C_r) > 1$ it has the other sign: the hot stream leaves colder than the cold one leaves.

`EffectivenessNTU_HX` is a steady exchanger with fluid ports. For each side $C = |\dot m| c_p$, with $c_p$ of the arriving fluid unless another value is given, and

$$NTU = \frac{UA}{C_{min}}, \qquad Q = \varepsilon\left(NTU, \tfrac{C_{min}}{C_{max}}\right) C_{min} (T_{1,in} - T_{2,in}), \qquad h_{out} = h_{in} \mp \frac{Q}{|\dot m|}$$

- With $c_p$ at the inlets everything follows from the inlets without iteration. For the stream with the smaller rate $Q/|\dot m|$ is $\varepsilon c_p (T_{1,in} - T_{2,in})$, so that nothing is divided by its flow and it may come to rest: $Q$ is then 0.
- The inlet is the port at which the fluid arrives. If one of the two streams reverses, counter flow becomes parallel flow and the reverse; cross flow and one shell pass keep their relation.
- A fluid that boils or condenses from inlet to outlet is given a very large $c_p$, so that $C_r = 0$. If the mean heat capacity between inlet and outlet, $\Delta h/\Delta T$, is more than about a factor of 2 from the one used, a warning says that the method does not hold, for example because the fluid starts to boil inside.

For two streams the reference of the tests is the solution of $C_1 T_1' = -UA (T_1 - T_2)$, $\pm C_2 T_2' = UA (T_1 - T_2)$ along the exchanger; a shell with two tube passes has three such equations, and in cross flow each strip of the unmixed stream has its own.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatExchangers.LogMean_Signs` | `logMean` with two negative differences of which one passes the other, with one difference that changes sign (both signs of the other), and with one difference equal to `small_dT` | matches the exact log mean within 1e-6, and zero where the temperatures cross |
| `TRANSFORMTest.HeatExchangers.LogMean_Derivative` | `logMean_der`, the derivative of `logMean`, on each branch | matches the derivative of the exact log mean within 1e-4 |
| `TRANSFORMTest.HeatExchangers.LogMean_SmallEnds` | `logMean`, its derivative and `LMTD` while one difference falls from 0.6 K through zero and the other is 70 K, and with two negative differences exactly 5 % apart | matches the exact log mean within 1e-6 and its derivative within 1e-4 down to 0.0105 K; zero once the temperatures cross |
| `TRANSFORMTest.HeatExchangers.LMTD_HX_SmallEnds` | `LMTD_HX_Q` with 1 to 30 transfer units in counter flow, with both streams reversed and with one reversed (parallel flow, also with the hot fluid on side 2 and 30 transfer units at the start), and `LMTD_HX_UA` for 60 to 99.9 % of the largest possible heat flow, all from the default start values | matches the effectiveness relations within 1e-4, `UA` within 1e-5 |
| `TRANSFORMTest.HeatExchangers.LMTD_HX_SizeSmallEnds` | `LMTD_HX_UA` in counter and parallel flow and `LMTD_HX_A` in counter flow with the hot fluid on side 2, for 99.99 to 99.999 % of the largest possible heat flow, with 0.0005 to 0.006 K left at one end | `UA` and the area match the numbers of transfer units of the effectiveness relations within 1e-5 |
| `TRANSFORMTest.HeatExchangers.LMTD_HX_VaryingInputs` | `LMTD_HX_Q` in parallel flow with 32 to 190 transfer units at the start, flows and `UA0` that change with time, once with both streams reversed, from the default start values | matches the effectiveness of parallel flow within 1e-3 |
| `TRANSFORMTest.HeatExchangers.LMTD_HX_BalancedStreams` | `LMTD_HX_Q` in counter flow with equal heat capacity rates (helium, 1 kg/s on each side), hot fluid on side 1 and on side 2 | heat flow rate and outlet temperature match $\varepsilon = NTU/(1 + NTU)$ within 1e-4 |
| `TRANSFORMTest.HeatExchangers.LogMean_EqualEnds` | `LMTD` and `UAdT_lm` with the same temperature difference at both ends, `LMTD` with unequal ones, and both with ends of 1e-5 to 9e-5 K, where in `LMTD` one falls through zero | the log mean is that difference, or the log mean by hand, within 1e-6; zero once the temperatures cross |
| `TRANSFORMTest.HeatExchangers.ShellAndTube_ShellPasses` | two and three shell passes, $C_r$ 0.7 and 1 (also up to rounding), NTU 0.3 to 5, and NTU from the effectiveness | matches the temperature equations of one shell with two tube passes, solved outside Modelica, with the shells joined in counter flow, within 1e-6 |
| `TRANSFORMTest.HeatExchangers.ConcentricTube_EqualRates` | counter flow with heat capacity rates equal up to rounding, both directions | matches $NTU/(1 + NTU)$ and its inverse within 1e-5 |
| `TRANSFORMTest.HeatExchangers.EffectivenessNTU_PhaseChange` | $C_r = 0$ in a concentric tube and with two and three shell passes, effectiveness from NTU and NTU from effectiveness; cross flow with $C_r = 0$ in all its forms, once from an infinite rate, and with $C_r = 0.02$, each stream mixed once; $C_r$ of 0.004 to 0.006 in parallel flow, in both directions, and with one shell pass | matches $1 - e^{-NTU}$ and its inverse, the heat balance of the cross flow integrated outside Modelica, and the temperature equations of parallel flow and of one shell with two tube passes, within 1e-6 (cross flow with $C_r = 0$: 1e-5) |
| `HeatExchangers.Examples.IncroperaAndDeWitt.Example_11_1_*`, `TRANSFORMTest.HeatExchangers.LMTD_HX_parallelFlow` | the exchangers with unequal end differences, counter and parallel flow | match the book's answers and the exact parallel-flow solution |
| `TRANSFORMTest.HeatExchangers.Sizing_AreaAndConductance` | `LMTD_HX_A` in counter flow with unequal coefficients, 8 to 17 kW; `LMTD_HX_UA` in parallel flow with side 2 as the hot side; `Sizing_EffectivenessNTU` with a known area in counter flow, where $\varepsilon (1 + C_r)$ = 0.77, and with known temperatures in parallel flow | matches the temperature equations of both streams along the exchanger, integrated outside Modelica, within 1e-6 |
| `TRANSFORMTest.HeatExchangers.Sizing_InletTemperatures` | `Sizing_EffectivenessNTU` in counter flow with a known area and $\varepsilon (1 + C_r)$ = 1.04; stream 2 as the hot one (`hotStream1 = false`) with given inlets, with given outlets and with four given temperatures | matches the same equations within 1e-6 |
| `TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_WorkedExamples` | `EffectivenessNTU_HX` with three textbook exchangers of known area: a double pipe in counter flow (Cengel, Example 11-8; the book: 80 °C at the outlet), one shell pass with eight tube passes (Example 11-9; the book, with an effectiveness from a chart: 66.7 and 88.9 °C) and cross flow with both streams unmixed (data of Incropera, Example 11.4) | 79.8 °C; 65.9 and 89.9 °C; effectiveness 0.845; matches the temperature equations (those of two tube passes for Example 11-9; eight passes give 0.02 K less at the water outlet and 0.03 K more at the oil outlet), or the formula for cross flow, within 1e-6 |
| `TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_Arrangements` | counter flow with the hot fluid on either side, parallel flow, one and two shell passes and cross flow in its three forms, while the rates change places ($C_r$ from 0.6 through 1 to 0.63, NTU 1.4 to 2.3; with a mixed stream $C_r$ 0.3 to 0.8) | matches the temperature equations of the streams, solved outside Modelica, within 1e-6. The formula for both streams unmixed is an approximation: a temperature field on a grid gives up to 1 % less or 0.6 % more |
| `TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_RestAndReversal` | one stream stops and reverses, on either side, in counter and parallel flow and with one shell pass; both reversed; the other fluid becomes the hotter one; wet steam that evaporates | zero at rest and at equal inlets; heat flow and the temperature from the enthalpy at the port where the fluid leaves match the temperature equations of the actual direction within 1e-6; the wet steam within 1e-4 |
| `TRANSFORMTest.HeatExchangers.EffectivenessNTU_HX_PressureLoss` | outlet temperature of wet steam that loses 3 bar in `EffectivenessNTU_HX`, on side 1 and on side 2, in both flow directions | saturation temperature at the outlet pressure (IAPWS-IF97) within 0.01 K |
| `TRANSFORMTest.HeatExchangers.SimpleHX_NoHeatTransfer` | `Simple_HX` with a conductance and `Simple_HX_A` with heat transfer coefficients that are zero at the start and then constant; counter flow, three volumes each | no heat flow at the start; the steady one matches the balances of the volumes, solved outside Modelica, within 1e-5 |
| `HeatExchangers.Examples.EffectivenessNTU_HX_Test` | the oil cooler of Incropera, Example 11.1, with a rising oil flow, by `EffectivenessNTU_HX` and `LMTD_HX_Q` | both give the same heat flow rate; at the start 8523 W and 60.0 and 40.2 °C (the book: 8524 W, 60 and 40.2 °C) |

Not covered by a test: the warning for a fluid that boils or condenses in a part of the exchanger, more than two tube passes in a shell, one reversed stream with several shell passes, and flow that passes zero during a run in the `LMTD_HX_*` models.

![Left: the log mean against the second difference with the first held at 20 K and at -20 K; right: effectiveness against NTU for one, two and three shell passes with the reference points](figure.svg)
