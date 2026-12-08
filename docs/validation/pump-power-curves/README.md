# Pump power curves

A pump with `use_powerCharacteristic = true` takes its shaft power from a power curve: a cubic spline
through the points (`V_flow_curve`, `W_curve`) of one pump at `N_nominal` and `diameter_nominal`
(`TRANSFORM.Math.PerformanceCurve`), scaled by the affinity laws. Both pump families have one, of the
same name:

- `Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve` (used by `Pump`, `Pump_wShaft`)
- `Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve` (used by `Pump_Controlled`, `Pump_Mechanical`)

## Equations

With $r_N = N/N_{nominal}$, $r_D = D/D_{nominal}$ and $n_D$ the flow exponent of `impellerScaling`
(3 for `Similar`, 1 for `Trimmed`), the curve $f$ is read at the flow of the similar point at
nominal speed and diameter, and the power scaled back:

$$W = \frac{\rho}{\rho_{nominal}}\, r_N^3\, r_D^{\,n_D+2}\; f\!\left(\frac{\dot V}{r_N\, r_D^{\,n_D}}\right)$$

with $\rho$ the density of the pump's fluid state and $\rho_{nominal}$ = `d_nominal`.

- `Pump_Controlled`'s curve always includes the density ratio. With `useHomotopy = true` it is written
  as `homotopy(W, W_start)` with
  $W_{start} = r_N\,(\dot V/\dot V_{start})\, f(\dot V_{start}/r_N)$, a power linear in flow, used only
  by a tool that initializes by homotopy. It needs `V_flow_start` other than 0.
- `Pump`'s curve includes the density ratio only with `useDensityScaling = true` (default: the ratio is
  1). It is always written with `homotopy` and the same $W_{start}$, which has no density ratio. In
  $f$ the speed ratio is bounded below near zero speed ($r_N < 0.05$) by `Math.PerformanceCurve`.

With `useDensityScaling = true`, `Pump`'s curve gives the same power as `Pump_Controlled`'s for the
same inputs, for $r_N > 0.05$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.PumpCurve_Options` | both curves with the same inputs: speed 0.3 to 1.2 of nominal, flow 0 to 1.6 of nominal, water 20 to 90 °C, impeller 0.9 of nominal; `Pump`'s with `useDensityScaling = true`, `Pump_Controlled`'s with and without `useHomotopy` | the three powers agree within 1e-9 of `W_nominal` |
| `TRANSFORMTest.Fluid.Machines.Pump_PowerCurveOptions` | `Pump` with and without `useDensityScaling`, `Pump_Controlled` with `useHomotopy = true`, each at 6 kg/s with the inlet warming from 20 to 80 °C | `Pump`'s power with the option over its power without equals $\rho/\rho_{nominal}$ within 1e-5; `Pump_Controlled` starts and runs |
| `TRANSFORMTest.Fluid.Machines.Pump_SpeedAffinity` | `Pump_Controlled` at half speed and the similar flow | power ratio $r_N^3$ within 1e-3 |
| `TRANSFORMTest.Fluid.Machines.Pump_DiameterAffinity` | `Pump` with a 1.2 times larger impeller at the similar flow | power ratio $r_D^5$ within 1e-4 |

Also run with a power curve, against their baselines: `Pump_ImpellerTrim`, `Pump_SpeedToZero`,
`Pump_ZeroFlow`, `Pump_Controlled_NoNominal`, `Pump_Controlled_ZeroFlow`.

Not covered by a test: `Pump_Controlled`'s curve below 5 % of nominal speed, where it divides the flow
by $r_N$ without a bound; `useDensityScaling` in `Pump_wShaft`.

![Power against flow for both curves with the same inputs, and shaft power of three pumps as the water warms](figure.svg)
