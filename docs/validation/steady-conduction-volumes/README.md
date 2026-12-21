# Heat-conduction volumes with a steady energy balance

The heat-conduction volumes of `TRANSFORM.HeatAndMassTransfer` (`DiscritizedModels.Conduction_1D/2D/3D`
through `BaseClasses.Dimensions_*.PartialDistributedVolume`, `HMTransfer_*`, the cylinder finite-difference
models through `ClassicalMethod.Cylindrical.BaseClasses.Partial_FDCond_Cylinder`, and `Volumes.UnitVolume*`)
choose their energy balance with `energyDynamics` (and their trace substance balance with `traceDynamics`).

## Equations

For each volume with temperature $T$, mass $m$ and specific heat $c_p$, and the heat flows $Q_i$ into it:

| `energyDynamics` | Balance | Temperature as a state |
| --- | --- | --- |
| `DynamicFreeInitial`, `FixedInitial`, `SteadyStateInitial` | $m \, c_p \, \frac{dT}{dt} = \sum_i Q_i$ | preferred (`StateSelect.prefer`) |
| `SteadyState` | $0 = \sum_i Q_i$ | left to the tool (`StateSelect.default`) |

With a steady balance $T$ has no derivative, so it cannot be a state; the tool takes the states of the
dynamic parts connected to the volume, such as a fluid's pressure and enthalpy, and it chooses them once,
at translation. The start values of a steady volume are only guesses for the solver. The trace substance
concentrations follow the same rule with `traceDynamics`. This is the rule of
`Modelica.Fluid.Interfaces.PartialLumpedVolume` (`preferredMediumStates`).

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.SteadyWall_States` | a water pipe (`Fluid.Pipes.GenericPipe_withWall`, 10 volumes, wall of 3 radial volumes) with a steady wall that starts at 600 K and a dynamic fluid that starts free at 500 K; 100 kW into the wall, 1 kg/s, inlet stepped from 500 K to 520 K at 60 s | the outlet starts at the fluid's start value, 500 K; at 55 s the outlet enthalpy is the inlet enthalpy plus $Q/\dot m$ = 100 kJ/kg, with the inlet enthalpy from IAPWS-IF97 (975987.4 to 975989.7 J/kg at 5.00 to 5.01 MPa), within 5 J/kg; the wall passes 100 kW to the fluid at every time; the outer wall temperature is compared with its baseline |

Not covered by a test: the test uses `Conduction_2D` (the pipe wall) only. A steady `Conduction_1D`,
`Conduction_3D`, cylinder finite-difference model or `UnitVolume*` beside a dynamic part is not tested. The
steady trace substance balance is on its own page, [Steady trace substance balances](../steady-trace-balances/README.md).

![Left: the outlet temperature of the fluid and of the outer wall; right: the outlet enthalpy against the steady energy balance](figure.svg)
