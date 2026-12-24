# Checks of a run, plot maps, Grashof number, mass fraction sensor

- `TRANSFORM.Utilities.ErrorAnalysis.UnitTests` with `errorCalcs = true` compares `x` with `x_reference`.
  `allPassed` is false once the root mean square of the errors is not below `errorExpected` at any time from
  `t_check` on, the first moment included, and then stays false.
- `TRANSFORM.Utilities.Visualizers.PlotMap` places a dot at a fraction of the length of each axis. On a
  logarithmic axis from $a$ to $b$ the fraction is $\log(x/a)/\log(b/a)$. An x-axis that starts at 0 has no
  logarithm there and uses $\log(x + 1)/\log(b + 1)$.
- `TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy` is
  $Gr = g\,|\beta\,\Delta T|\,L^3 \rho^2/\mu^2$.
- `TRANSFORM.Fluid.Sensors.MassFractionsTwoPort` gives the mass fraction of one substance on the side the
  fluid comes from. The substance is one of the independent mass fractions `Xi` of the medium; in a medium
  where these are reduced by one, the last substance cannot be chosen.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Utilities.UnitTests_PlotMap_Grashof` | `allPassed` for an error that is there all the time, one before `t_check` only and one that comes for a while; two dots on logarithmic axes and one on an axis from 0; a wall in air | verdicts as defined; positions and Grashof number by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Sensors.MassFractionsTwoPort_Substance` | moist air and a flue gas of six components, flow in both directions | the mass fraction of the boundary the fluid comes from, within 1e-6 |

Not covered by a test: how the maps look on the screen.
