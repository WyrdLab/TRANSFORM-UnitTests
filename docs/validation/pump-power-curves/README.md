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

### Default curve

By default the curve is a straight line that touches the hydraulic power $\dot V H$ of the family's default head curve at the
nominal point and lies above it at every other flow. With $q = \dot V/\dot V_{nominal}$ and $W_n$ = `W_nominal`, the nominal
hydraulic power:

$$W_{Pump} = W_n\,(1.5 - 0.5\,q), \qquad W_{Pump\_Controlled} = W_n\,(4 - q)/3$$

The slope is that of $q\,h(q)$ at $q = 1$, $1 + h'(1)$: the head spline of `Pump` through $h = 2, 1, 0$ at $q = 0, 1, 1.5$ has
$h'(1) = -1.5$, the flow spline of `Pump_Controlled` through the same points $h'(1) = -4/3$. So the efficiency
$q\,h/(W/W_n)$ is 1 at the nominal point, 0 at zero flow and at zero head, and below 1 everywhere else, for these head curves and a fluid at
`d_nominal`. The efficiency rises above 1 in two cases:

- with another head curve, whose hydraulic power the line can cross: up to 1.021 at $q = 0.91$ for `Pump` with `Head.Quadratic`, and
  up to 1.037 at $q = 0.88$ for `Pump_Controlled` with `Flow.Quadratic`;
- in `Pump` with a fluid denser than `d_nominal`, by the density ratio, unless `useDensityScaling = true`.

A pump warns where its power characteristic gives an efficiency above 1.01 in normal running. A power of 0 W, the default of
`Power.Constant`, is left out.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.PumpCurve_Options` | both curves with the same inputs: speed 0.3 to 1.2 of nominal, flow 0 to 1.6 of nominal, water 20 to 90 °C, impeller 0.9 of nominal; `Pump`'s with `useDensityScaling = true`, `Pump_Controlled`'s with and without `useHomotopy` | the three powers agree within 1e-9 of `W_nominal` |
| `TRANSFORMTest.Fluid.Machines.Pump_PowerCurveOptions` | `Pump` with and without `useDensityScaling`, `Pump_Controlled` with `useHomotopy = true`, each at 6 kg/s with the inlet warming from 20 to 80 °C | `Pump`'s power with the option over its power without equals $\rho/\rho_{nominal}$ within 1e-5; `Pump_Controlled` starts and runs |
| `TRANSFORMTest.Fluid.Machines.Pump_DefaultPower` | `Pump` and `Pump_Controlled` with their default head and power curves at 0.8 of nominal speed, flow from 0.1 to 1.4 of the flow similar to the nominal one | shaft power equal to the two lines; efficiency 1 at the nominal flow and below 1 at the others, equal to the values calculated outside the library |
| `TRANSFORMTest.Fluid.Machines.Pump_SpeedAffinity` | `Pump_Controlled` at half speed and the similar flow | power ratio $r_N^3$ within 1e-3 |
| `TRANSFORMTest.Fluid.Machines.Pump_DiameterAffinity` | `Pump` with a 1.2 times larger impeller at the similar flow | power ratio $r_D^5$ within 1e-4 |
| `TRANSFORMTest.Fluid.Machines.Pump_ImpellerTrim_Curves` | pumps with an impeller trimmed to 0.9 of the diameter at 0.9 of the flow: `Pump` with `Head.Quadratic` or a check valve, `Pump_Controlled` with `Efficiency.QuadraticCurve` or with `Flow.Quadratic` and a check valve | head ratio $r_D^2$, power ratio $r_D^3$ and equal efficiency within 1e-4 |

Also run with a power curve, against their baselines: `Pump_ImpellerTrim`, `Pump_SpeedToZero`,
`Pump_ZeroFlow`, `Pump_Controlled_NoNominal`, `Pump_Controlled_ZeroFlow`.

Not covered by a test: `Pump_Controlled`'s curve below 5 % of nominal speed, where it divides the flow
by $r_N$ without a bound; `useDensityScaling` in `Pump_wShaft`.

![Power against flow for both curves with the same inputs, and shaft power of three pumps as the water warms](figure.svg)
