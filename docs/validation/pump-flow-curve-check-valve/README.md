# Check valve of the spline pump flow curves

`TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve` and
`PerformanceCurve_table` give the volume flow rate of a pump from its head: a cubic spline through
given points, scaled by the affinity laws. `PerformanceCurve` is the default flow curve of
`Pump_Controlled` and the other pumps built on `BaseClasses.PartialPump_nom`. Its option
`checkValve = true` stops reverse flow.

## Equations

With $r_Q$ the affinity factor for flow, $r_H$ the one for head, and $f$ the spline through the
points, the curve gives the flow

$$q = r_Q\, f\!\left(H / r_H\right)$$

Beyond the last point the spline goes on as a straight line, so above the shut-off head $q$ is
negative (zero if the curve ends flat). Without a check valve the pump's flow is $\dot V = q$.
With `checkValve = true` the model computes $s = |r_Q|\, f(H / r_H)$, which equals $q$ while the
shaft turns forward, and

$$\dot V = \begin{cases} s & s > 0 \\ 0 & s \le 0 \end{cases}$$

so the valve closes when the head rises above the shut-off head and opens again when it falls below
it. $s$ stays defined while the valve is closed, as the variable of the same name in the check valve
of `Modelica.Fluid.Machines.BaseClasses.PartialPump` does. The absolute value keeps a shaft that
turns backwards from opening the valve against a head above the shut-off head; the curves are not
meant for reverse rotation (`Pump_FourQuadrant` is).

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_CheckValve` | three `Pump_Controlled` at 0.8 of design speed on the default curve (zero flow at twice the design head, 1.28 times it at this speed): `PerformanceCurve` and `PerformanceCurve_table` with a check valve, `PerformanceCurve` without one; the pressure rise is raised from its design value to 2.5 times it and lowered back | with the valve open, the flow equals that of the pump without a check valve; closed, it is zero; within 1e-5 kg/s of a flow of 18.6 kg/s |

Not covered by a test: a speed that changes, other diameters, a shaft turning backwards, a start
with the valve closed, the power while the valve is closed.

![Left: flow of the two pumps with a check valve and of the pump without one. Right: the imposed pressure rise and the shut-off head](figure.svg)
