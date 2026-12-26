# Nominal loss

`TRANSFORM.Fluid.FittingsAndResistances.NominalLoss` is a pressure loss that grows with the square of
the flow through one known operating point: a pressure drop $\Delta p_{nom}$ at the flow
$\dot m_{nom}$ and the density $\rho_{nom}$, such as a measured or rated drop of a component.

## Equations

With the density $\rho$ of the fluid that enters, at the pressure and the enthalpy of the side it comes from, the loss is

$$\Delta p = \Delta p_{nom} \, \frac{\dot m \, |\dot m|}{\dot m_{nom}^2} \, \frac{\rho_{nom}}{\rho}$$

with $\Delta p$ = `port_a.p - port_b.p`, so the drop always has the sign of the flow. The parameter
`from_dp` chooses which way the equation is written:

| `from_dp` | Equation | Near zero flow |
| --- | --- | --- |
| `false` | $\Delta p$ from $\dot m$, as above | exact; the slope of $\Delta p$ is zero at $\dot m = 0$ |
| `true` (default) | $\dot m = \dot m_{nom} \, \mathrm{sign}(x) \sqrt{|x|}$ with $x = \frac{\Delta p}{\Delta p_{nom}} \frac{\rho}{\rho_{nom}}$ | for $|x|$ below `deltax` (0.01) the root is replaced by the odd cubic with the same value and slope at `deltax`, so the slope stays finite, $\frac54$ `deltax`$^{-1/2}$ at zero |

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.FittingsAndResistances.NominalLoss_Reversal` | four losses with $\Delta p_{nom}$ = 10 kPa at 2 kg/s, water at 350 K (lighter than at the nominal 298.15 K): the flow set as a sine of 2.4 kg/s, and the pressure difference set as a sine of 6 kPa, each with `from_dp = false` and `true`, through zero in both directions | with `from_dp = false` the drop (flow set) and the flow (pressures set) follow the square law of a loss with a fixed coefficient, $\Delta p = K \dot m |\dot m| / (2 \rho A^2)$, taken through the nominal point, within 1e-6 of the nominal values; the drop with the flow set and the flow with the pressures set with `from_dp = true`, and the drop with the flow set with `from_dp = false`, are compared with their baselines |
| `TRANSFORMTest.Fluid.FittingsAndResistances.NominalLoss_FromRest` | `from_dp = true`, the flow given and rising from zero at a constant rate; the pressure drop and its rate of change | the square law, and below 1 % of $\Delta p_{nom}$ the cubic with the same value and slope there, solved outside Modelica, within 1e-6 |

Which side's density is used is checked by `TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_Reversal`, with water that would boil at the pressure of the
other side ([fitting losses](../fitting-losses/README.md)). Not covered by a test: two-phase or compressible flow.

![Left: the pressure drop with the flow set; right: the flow with the pressures set; both settings of from_dp](figure.svg)
