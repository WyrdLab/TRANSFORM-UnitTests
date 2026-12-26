# Pump flow and head curves: past their ends, at zero speed, with a check valve

`TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve` and
`PerformanceCurve_table` give the volume flow rate of a pump from its head: a cubic spline through
given points, scaled by the affinity laws. `PerformanceCurve` is the default flow curve of
`Pump_Controlled` and the other pumps built on `BaseClasses.PartialPump_nom`. Its option
`checkValve = true` stops reverse flow. `CombiTableCurve` reads the same points from a
`Modelica.Blocks.Tables.CombiTable1Dv` (Akima interpolation) and has no check valve.
`Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve` is the default curve of `Pump` and `Pump_wShaft`: the head
from the flow. `Quadratic` in both families is a parabola through the shut-off head and the nominal point.

## Equations

With $r_Q$ the affinity factor for flow, $r_H$ the one for head, and $f$ the spline through the
points, the curve gives the flow

$$q = r_Q\, f\!\left(H / r_H\right), \qquad r_Q = r_N\, r_D^{\,n_D}, \qquad r_H = r_N^2\, r_D^2$$

with $r_N$ the speed and $r_D$ the impeller diameter over their nominal values, and $n_D$ the flow exponent of `impellerScaling` (3 or 1).

### Past the ends of the curve

By the affinity laws the slope of a straight line past the last point grows with $1/r_N$: a line alone would let a pump that stops pass any flow. So the
flow past an end is also held to what the resistance of the pump lets through. With $x$ the head past the end, $y$ the flow past it,
$s = |f'|\, r_Q/r_H$ the slope of the line and $k$ the resistance,

$$y = \begin{cases} s\,x & 2 k s^2 x < 1 \\ \sqrt{x/k - 1/(2 k s)^2} & \text{beyond} \end{cases} \qquad
k = r_D^{\,2 - 2 n_D}\, \frac{H_2 - H_1}{\dot V_1^2 - \dot V_2^2}$$

with $(H_1, \dot V_1)$ and $(H_2, \dot V_2)$ the two ends of the curve: $H_{shutoff} - k \dot V^2$ is the parabola through them. The two parts meet with the
same value and slope. Far from the curve $x = k y^2$ at any speed, so a stopped pump is a flow resistance in both directions. Below 5 % of nominal speed $s$ is held near its
value there. If the last point (the highest head) lies at a flow $\dot V_2 > 0$, the straight line goes on at least to zero flow: with $a = \max(1/(2ks), \dot V_2)$ the head past the end is
$x = y/s$ up to $y = a$ and $x = y/s + k (y - a)^2$ beyond, which is the law above for $a = 1/(2ks)$. A curve of one point is a constant head. `Head.PerformanceCurve` has the same law, solved for the head: $x = y/s$ up to $y = 1/(2ks)$, then
$x = k y^2 + 1/(4 k s^2)$. The functions are `flowPastEnds` and `headPastEnds` of `Fluid.ClosureRelations.PumpCharacteristics.Functions`.

With the default curve ($H/H_n$ = 2, 1, 0 at $\dot V/\dot V_n$ = 0, 1, 1.5) a stopped pump passes 1.06 times its nominal flow backward at its nominal head.
In the seven published four-quadrant sets of the library (`HomologousSets`) it is 0.68 (`Mixed`) to 1.20 (`Radial`) times.

### Quadratic

$$\frac{H}{H_n} = \frac{H_{shutoff}}{H_n}\, r_N |r_N|\, r_D^2 - \left(\frac{H_{shutoff}}{H_n} - 1\right) \frac{\dot V |\dot V|}{\dot V_n^2}\, r_D^{\,2 - 2 n_D}$$

with $\dot V|\dot V|$ made linear within `V_flow_small` of zero flow.

### Check valve

Without a check valve the pump's flow is $\dot V = q$.
With `checkValve = true` the model computes $s = |r_Q|\, f(H / r_H)$, with the same limits past the ends, which equals $q$ while the
shaft turns forward, and

$$\dot V = \begin{cases} s & s > 0 \\ 0 & s \le 0 \end{cases}$$

so the valve closes when the head rises above the shut-off head and opens again when it falls below
it. $s$ stays defined while the valve is closed, as the variable of the same name in the check valve
of `Modelica.Fluid.Machines.BaseClasses.PartialPump` does. The absolute value keeps a shaft that
turns backwards from opening the valve against a head above the shut-off head; the curves are not
meant for reverse rotation (`Pump_FourQuadrant` is).

With the check valve the ports of the pump allow flow in one direction only. Where the pump meets other
components, the stream it could give is then left out of the mixing, also at zero flow, so the fluid in
front of the closed valve has the temperature of the suction side.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_CheckValve` | three `Pump_Controlled` at 0.8 of design speed on the default curve (zero flow at twice the design head, 1.28 times it at this speed): `PerformanceCurve` and `PerformanceCurve_table` with a check valve, `PerformanceCurve` without one; the pressure rise is raised from its design value to 2.5 times it and lowered back | with the valve open, the flow equals that of the pump without a check valve; closed, it is zero; within 1e-5 kg/s of a flow of 18.6 kg/s |
| `TRANSFORMTest.Fluid.Machines.Pump_ClosedCheckValve_Inlet` | `Pump_Controlled` and `Pump_FourQuadrant` with a start flow of 6 kg/s, closed by the back pressure of water at 350 K, while the supply rises from 300 to 320 K | temperature in front of the pumps equal to that of the supply |
| `TRANSFORMTest.Fluid.Machines.Pump_FlowPastCurve` | `Pump_Controlled` with `PerformanceCurve`, `PerformanceCurve_table` and `CombiTableCurve`, and `Pump` with `Head.PerformanceCurve`; a curve on a straight line, similar and trimmed impellers of 0.9 to 1.1 times the nominal diameter; the speed falls from nominal to zero with 8 to 20 m of head against the pump, 8 and 9 m with it, and none | flow by the equations above, calculated outside the library, within 0.005 L/s of 14 to 50 L/s |
| `TRANSFORMTest.Fluid.Machines.Pump_CurveForms` | a curve that starts at 0.8 times the nominal flow, at 1.1 times the nominal speed: `Pump` and `Pump_Controlled` with a check valve, `PerformanceCurve_table` without; the back pressure up to 32 m and down to -28 m; `Pump` with a curve of one point at four times its flow | flow by the equations above within 0.01 L/s of 49 L/s, the check valve closed above 27.83 m on both ways; the speed of the pump with one point, 1320 1/min, within 0.05 |
| `TRANSFORMTest.Fluid.Machines.Pump_CombiTableCurve` | `Pump_Controlled` with `CombiTableCurve` at nominal and at half speed, the head rising past the shut-off head | the flows of the table at its points, half of them at half speed and a quarter of the head, within 2e-6 m³/s of 0.0145 m³/s; past the shut-off head locked only |
| `TRANSFORMTest.Fluid.Machines.Pump_ZeroSpeed` | `Quadratic` of both families at nominal speed, half speed and at rest: 0.5 bar against and with a pump of 2 bar, an impeller of 1.2 times the diameter, a check valve | flow over nominal flow by hand within 1e-3: $\sqrt{1.75}$, 0.5 and -0.5 against 0.5 bar; 1.5, $\sqrt{0.75}$ and 0.5 with it; 0 with a closed check valve |
| `TRANSFORMTest.Fluid.Machines.PumpCurve_SplineExample` | the library's example of `PerformanceCurve`: pressure rise up to twice, speed up to four times and impeller diameter up to three times the nominal value | cubic through the three points and affinity laws by hand, within 1e-5 |

Not covered by a test: a shaft turning backwards, a start
with the valve closed, the power while the valve is closed.

![Left: flow of the two pumps with a check valve and of the pump without one. Right: the imposed pressure rise and the shut-off head](figure.svg)
