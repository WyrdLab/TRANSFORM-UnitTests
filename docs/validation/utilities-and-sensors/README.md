# Checks of a run, plot maps, Grashof number, molar masses, sensors

- `TRANSFORM.Utilities.ErrorAnalysis.UnitTests` with `errorCalcs = true` compares `x` with `x_reference`.
  `allPassed` is false once the root mean square of the errors is not below `errorExpected` at any time from
  `t_check` on (by default the whole run), the first moment included, and then stays false.
- `TRANSFORM.Utilities.Visualizers.PlotMap` places a dot at a fraction of the length of each axis. On a
  logarithmic axis from $a$ to $b$ the fraction is $\log(x/a)/\log(b/a)$. An x-axis that starts at 0 has no
  logarithm there and uses $\log(x + 1)/\log(b + 1)$.
- The other displays of `TRANSFORM.Utilities.Visualizers` show a value at its fraction of an axis, $(u - u_{min})/(u_{max} - u_{min})$ (`Outputs.Bar`, `PolyLine`, `SpatialPlot`,
  `SpatialPlot2`), as a number (`displayReal`) or as the color in row $1 + \lfloor (n - 1)(u - u_{min})/(u_{max} - u_{min}) \rfloor$ of a map of $n$ colors (`IconColorMap_1D`), where a value outside the
  range takes the color of the nearer end.
- `DynamicGraph` and the traces of `PlotMap_2D_withTrace` and `PlotMap_2D_2points_withTrace` have points at $t_{start} + (i - 1)\,\Delta t$ up to $t_{end}$. Point $i$ holds the value of its time;
  points whose time has not come hold the value at the last one. The solver stops at every point, so these three take more steps and move the results of a model within its tolerance; the other displays do not.
- `TRANSFORM.Utilities.printToFile` adds the line "time,value" to a file at time 0 and every `dtime` after it.
- `TRANSFORM.Utilities.Diagnostics.AssertInequality` stops the run unless $u_1 > u_2 -$ `threshold`, from `startTime` after the start on. `Strings.concatenate` joins strings with a delimiter between
  them and, if chosen, at one or both ends.
- `Diagnostics.AssertEquality` stops the run unless $|u_1 - u_2| <$ `threshold`; `CheckEquality` gives $u_2 - u_1$, or 0 while the difference is below `threshold`.
- `TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy` is
  $Gr = g\,|\beta\,\Delta T|\,L^3 \rho^2/\mu^2$.
- `TRANSFORM.Fluid.Sensors.MassFractionsTwoPort` gives the mass fraction of one substance on the side the
  fluid comes from. The substance is one of the independent mass fractions `Xi` of the medium; in a medium
  where these are reduced by one, the last substance cannot be chosen.
- `TRANSFORM.Fluid.BoundaryConditions.Boundary_px` and `MassFlowSource_x` give off fluid of the specific enthalpy $h_{liq}(p) + x\,(h_{vap}(p) - h_{liq}(p))$ for a vapor quality $x$, with the values of the
  saturation at the pressure of their port. The equation also holds for $x$ below 0 and above 1.
- `TRANSFORM.HeatAndMassTransfer.Sensors.HeatFlowRate` sits in the path of a heat flow and passes it on unchanged, at one temperature.
  `RelativeTemperature` gives $T_a - T_b$ and takes no heat. The sensor of the same name in `TRANSFORM.Fluid.Sensors` does this for the fluids that arrive at two connections,
  or $T_b - T_a$ with `refPort_a = false`. All these differences may be negative.
- `TRANSFORM.PeriodicTable.CalculateMolarMass_MoleFractionBased` gives $\sum_i x_i M_i$, with the molar masses $M_i$ from the chemical formulas and the atomic
  weights. The fractions $x_i$ must add up to 1 within $10^{-10}$.
- A two port sensor of `TRANSFORM.Fluid.Sensors` shows the fluid that passes; within `m_flow_small` of zero flow it goes over from one side to the other with the cubic
  $\frac{y_a + y_b}{2} + \frac{y_a - y_b}{4} (3 x - x^3)$, $x = \dot m/\dot m_{small}$. A one port sensor shows the mixture of all fluid that arrives at its connection.
  One port and relative sensors take no fluid and leave what other components see unchanged; at rest they show a mixture of the streams that can arrive. The shares of the streams in it are then not defined
  and may differ between tools; only if all streams have the same state is the reading certain.
- Sensors, fittings, turbines, compressors, pumps without storage, the ports of walls and the wall side of a pipe hold no fluid or solid. They give the enthalpy, pressure or temperature at their ports no start value, because it is the state of the volume beside them: the start value of that volume counts.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Utilities.UnitTests_PlotMap_Grashof` | `allPassed` for an error that is there all the time, one before `t_check` only, one that comes for a while and one that is already there at `t_check`; two dots on logarithmic axes and one on an axis from 0; a wall in air, warmer and colder; the obsolete `GrashofNumber`, a Jakob number | verdicts as defined; positions and Grashof number by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Sensors.MassFractionsTwoPort_Substance` | moist air and a flue gas of six components, flow in both directions; a medium whose last substance has the name of the first | the mass fraction of the boundary the fluid comes from, within 1e-6 |
| `TRANSFORMTest.HeatAndMassTransfer.Sensors_HeatAndTemperature` | a heat flow through a resistance that turns, with a second path that the sensor must not see; a temperature difference that changes its sign (see below) | temperature difference over resistance by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Sensors.RelativeTemperature_Signs` | water of 290 to 330 K beside water of 310 K, both directions of the difference (see below) | by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Boundaries.Boundaries_VaporQuality` | the two boundaries with a vapor quality, water and R134a: quality from -0.2 to 1.2 at a fixed pressure, and 0.3 while the pressure rises to 43 and 23 bar; two vessels that they fill with R134a | IAPWS-IF97 and the equation of state of R134a in CoolProp, within 1e-5; balances of the vessels, within 1e-4 |
| `TRANSFORMTest.Utilities.MolarMass_Mixtures` | seven gases, in equal parts at the start, and a salt of LiF, NaF and KF; sums that are not exactly 1 as rounded numbers | standard atomic weights by hand within 1e-4 |
| `TRANSFORMTest.PeriodicTable.MolarMass_Formulas` | formulas with a number before Eu and Er and with numbers of two digits; zinc and lead; a formula with spaces between its parts | standard atomic weights by hand within 2e-6 |
| `TRANSFORMTest.Utilities.Visualizers.Displays_Limits` | dots whose values fall to zero or below on logarithmic axes; a color scale that is upside down and one with equal ends; names with running numbers from `Strings.fillNumString` | by hand within 1e-5 |
| `TRANSFORMTest.Utilities.Visualizers.Displays_Values` | two bars, two numbers, curves with one and two pairs of axes, a gray that follows a value and one above its range, two dots with their own axes; also a bar whose value leaves its scale, scales with equal ends (they count as 0), axes that are upside down, a single point and a second curve on the axes of the first | by hand within 1e-6 |
| `TRANSFORMTest.Utilities.Visualizers.Traces_Points` | a graph of 11 points that begins below its scale, a graph and a map of 8 points from 0.3 s to 1 s, a trace of 11 points; during and after the time of the curve | sum of the points, each times its place, by hand within 1e-6 |
| `TRANSFORMTest.Utilities.Visualizers.PlotMap_ExampleMaps` | `PlotMap_2D_Example` and `PlotMap_2D_2points_Example`, whose axes lie between 10 and 80 in the image | by hand within 1e-6. `Inputs.NumericInputIO` has no test: Dymola ignores a number that the model gives it, and OpenModelica needs one |
| `TRANSFORMTest.Utilities.PrintToFile_Lines` | a line every 0.3 s with an output point every 0.25 s, read back from the file during the run | number of all lines, sums of their times and values by hand within 1e-6 |
| `TRANSFORMTest.Utilities.Checks_Strings` | a check that begins late and one with a threshold, which must not stop the run; four choices of the outer delimiter and a single string | the run reaches its end; strings by hand |
| `TRANSFORMTest.Fluid.Sensors.Sensors_WaterWithTraces` | water with two trace substances, 350 K forward and 420 K backward: `PressureTemperatureTwoPort`, `SpecificEnthalpyTwoPort`, `SpecificEntropyTwoPort`, `TraceSubstancesTwoPort`, `TraceSubstancesTwoPort_multi` with a wide `m_flow_small`, `RelativePressure`, `Density`, `SpecificEnthalpy` | the state of the boundary the water comes from, IAPWS-IF97 outside Modelica, within 1e-5 to 2e-4; the cubic between both sides in the band of small flow within 1e-5 |
| `TRANSFORMTest.Fluid.Sensors.Sensors_GasMixture` | a flue gas of six components that joins another stream, forward and backward: `MassFlowRate`, `MassFractionsTwoPort_multi`, and at the junction `MassFractions`, `Density`, `PressureTemperature` | balances of mass, substances and energy and the ideal gas law by hand within 1e-5 |
| `TRANSFORMTest.Fluid.Sensors.Sensors_ZeroFlow` | water that flows forward, rests for 1 s and flows back; at rest all streams of a node have the same state, which differs from the default state of the sensors: `SpecificEnthalpy` and `TraceSubstances` together beside a source, `Temperature` at a node of three streams, `RelativeTemperature` between two nodes, two port sensors beside them, and a node of four streams that never stops | balances of energy and of the trace substance at each node, by hand with IAPWS-IF97 outside Modelica, within 1e-5, temperatures within 1e-4 and the difference within 0.05 K |
| `TRANSFORMTest.Fluid.Sensors.StartTemperature_BesideSensor` | volumes that are part of another model, with guessed start values, beside `TemperatureTwoPort`, `MassFlowRate`, `Elbow` and `Turbine_SinglePhase_Stodola` | at time 0 the start temperature of each volume, within 0.01 K; after that regression only |
| `TRANSFORMTest.Fluid.Machines.StartValues_BesideMachines` | the same beside `SteamTurbine`, `Turbine_SinglePhase_Stodola`, a compressor on `PartialCompressor` and `Pump_Controlled`: the pressure after each, and the temperature before `SteamTurbine` and the compressor | at time 0 the start values of each volume, within 0.01 K and 0.01 %; after that regression only |
| `TRANSFORMTest.HeatExchangers.StartValues_BesideParts` | the same beside `EffectivenessNTU_HX` and at the liquid port of `Separator`: pressure; solids beside `SimpleWall`, `SimpleWall_Cylinder` and `SimpleWall_noMedia`: temperature | at time 0 the start values of each volume and solid, within 0.01 K and 0.01 %; after that regression only |
| `TRANSFORMTest.HeatExchangers.StartValues_BesideSecondPorts` | the same for the other ports: side 2 of `EffectivenessNTU_HX`, the liquid ports of `MoistureSeparator` and `Separator_2phaseOnly`, and `port_b` of the three walls | at time 0 the start values of each volume and solid, within 0.01 K and 0.01 %; after that regression only. A start value at side 2 of the exchanger is seen in OpenModelica only: Dymola takes that of the volume |
| `TRANSFORMTest.Fluid.Pipes.StartTemperature_WallBesidePipe` | solids of 500 K at the heat ports of `GenericPipe` and `GenericPipe_MultiTransferSurface` with water of 360 K, and the inner layer of the wall in `GenericPipe_withWall` | at time 0 the start temperature of each solid, within 0.02 K; after that regression only |
| `TRANSFORMTest.Blocks.Hold_Decay` | `CheckEquality` of two signals that come near each other; two `AssertEquality` that must not stop the run | by hand within 1e-5 |

`Sensors_HeatAndTemperature` and `RelativeTemperature_Signs` hold the sign of the signal. They do not prove the correction of its declaration, a lower limit of zero and degC as display unit: with these,
Dymola and OpenModelica gave the same values, and OpenModelica warned at the negative ones.

Not covered by a test: the stop of `CalculateMolarMass` at a number after a space, that `AssertInequality` and `AssertEquality` stop a run, the filter of `DynamicGraph`, a run that starts before time 0, the message for a substance that the medium does not have, and how the maps and graphs look on the screen.
