# Quadratic curves and pump efficiency curves

`TRANSFORM.Math.quadraticCurve` is the quadratic through three points, and straight lines beyond
them. It is used by the five quadratic efficiency characteristics (pump and turbine) and by the
power function `Fluid.ClosureRelations.PumpCharacteristics.Models.Power.power_quadraticCurve`; no
head or flow characteristic calls it. The five efficiency characteristics read it at the volume
flow, held inside the curve's data:

- `Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve` (used by `Pump`, `Pump_wShaft`)
- `Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve` and `QuadraticCurve_table` (used by `Pump_Controlled`, `Pump_Mechanical`)
- `Fluid.Machines.BaseClasses.TurbineCharacteristics.Efficiency.QuadraticCurve` and `QuadraticCurve_table`

`power_quadraticCurve` reads it at the volume flow itself, so outside the data the power continues
along the tangent line, and is not less than 0.

A pump with an efficiency characteristic (`use_powerCharacteristic = false`) takes its shaft power
from the efficiency, and asserts that the efficiency is above 0.

## Equations

Through the points $(x_1, y_1)$, $(x_2, y_2)$, $(x_3, y_3)$ the quadratic is

$$q(x) = c_1 + c_2 x + c_3 x^2$$

with $c$ from the three equations $q(x_i) = y_i$. With $x_{min}$ and $x_{max}$ the smallest and largest
$x_i$, the curve is

$$y(x) = \begin{cases} q(x_{min}) + (x - x_{min})\,q'(x_{min}) & x < x_{min} \\ q(x) & x_{min} \le x \le x_{max} \\ q(x_{max}) + (x - x_{max})\,q'(x_{max}) & x > x_{max} \end{cases}, \qquad q'(x) = c_2 + 2 c_3 x$$

so outside the data it continues along the tangent at the end it leaves, and has no jump in value or
slope there. Where the slope rises from the first to the last point (a convex curve), $y$ is not less
than 0.

An efficiency characteristic with points `V_flow_curve` and `eta_curve` reads the curve at the flow
held inside the data:

$$\eta = y\big(\min(\max(\dot V_s,\ \min V_{curve}),\ \max V_{curve})\big)$$

so outside the data $\eta$ holds its end value. $\dot V_s$ is the volume flow scaled by the affinity
laws: by speed and diameter in `Fluid.Machines.BaseClasses`,
$\dot V_s = \dot V/\big((N/N_{nominal})(D/D_{nominal})^{n_D}\big)$, and these classes also keep $\eta$
between 0 and 1. `Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve` does
the same; with `useSpeedScaling = false` it scales by the diameter only,
$\dot V_s = \dot V/(D/D_{nominal})^{n_D}$, and does not bound $\eta$. Below $10^{-6}$ of the nominal speed the relative speed counts as $10^{-6}$, for a pump at rest.

The default points are $\eta = \{0, 1, 0.75\}$ at $\{0, 1, 1.5\}\,\dot V_{nominal}$, on the parabola $1 - (1 - \dot V_s/\dot V_{nominal})^2$
with its highest point at the nominal flow. A parabola through other points can rise above all three of them:
through $\{0, 1, 0.5\}$ it reaches 1.0208 at $0.875\,\dot V_{nominal}$. A curve that rises above 1 gives a warning at the start of the run, with

$$\eta_{max} = \max\left(\eta_1, \eta_2, \eta_3, c_1 - \frac{c_2^2}{4 c_3}\right)$$

(`TRANSFORM.Math.quadraticCurveMaximum`; the last term only for $c_3 < 0$ with the vertex $-c_2/(2 c_3)$ inside the data).

`power_quadraticCurve` with points `V_flow_curve` and `W_curve` gives

$$W = \max\big(0,\ y(\dot V)\big)$$

and warns when the curve falls at all three flow points.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.QuadraticCurve_Ends` | `quadraticCurve` with $x$ ramped from -0.5 to 2.5 through $x = \{0, 1, 1.5\}$, for four sets of $y$: falling and concave $\{60, 50, 35\}$, concave with a maximum $\{0.1, 0.8, 0.5\}$, falling and convex $\{10, 4, 2.5\}$, rising and convex $\{1, 2, 4\}$ | each result follows the quadratic through its points and the tangent line beyond them, with no jump at $x = 0$ or $x = 1.5$ |
| `TRANSFORMTest.Fluid.Machines.QuadraticCurve_Maximum` | `quadraticCurveMaximum` with the vertex between the points, on the middle point and beyond the last one, for a parabola that opens upward, also with negative values, and with the points in falling order of $x$ | the highest value calculated by hand: 49/48, 1 and 25/24 for $\{0, 1, 0.5\}$, $\{0, 1, 0.75\}$ and $\{0, 1, 1\}$ |
| `TRANSFORMTest.Fluid.Machines.PumpEfficiency_CurveEnds` | the five efficiency characteristics with $\eta = \{0.1, 0.8, 0.5\}$ at $\{0, 1, 1.5\}\,\dot V_{nominal}$, at nominal speed and diameter, flow ramped from $-0.2$ to $2\,\dot V_{nominal}$ | all five agree; $\eta = 0.1$ in reverse flow and $0.5$ past $1.5\,\dot V_{nominal}$ |
| `TRANSFORMTest.Fluid.Machines.PumpPower_QuadraticEnds` | `power_quadraticCurve` with the flow ramped from -0.5 to 2.5 m3/s through $\{0, 1, 1.5\}$ m3/s, for a rising concave curve $W = \{0.6, 1.25, 1.5\}$ W and a rising convex one $\{0.2, 0.5, 1.2\}$ W | each power follows the quadratic through its points and the tangent line beyond them, with no jump at 0 or 1.5 m3/s |
| `TRANSFORMTest.Fluid.Machines.PumpCurve_Options` | `Pump`'s `Efficiency.QuadraticCurve` with `useSpeedScaling = true` and `Pump_Controlled`'s with the same inputs: speed 0.3 to 1.2 of nominal, flow 0 to 1.6 of nominal, impeller 0.9 of nominal, $\eta = \{0, 1, 0.5\}$, whose quadratic rises above 1 between its points | the two agree within 1e-9; $\eta$ is held at 1 where the quadratic is above 1; with `useSpeedScaling = false` the efficiency is tracked against its baseline |
| `TRANSFORMTest.Fluid.Machines.PumpEfficiency_LowSpeed` | the three efficiency curves of the pumps with $\eta = \{0.3, 0.9, 0.7\}$ while speed and flow fall together to zero, a constant flow driven through a pump that slows down, and speed and flow both backwards | the efficiency stays at 0.88667, at rest it is that of the first point, and past the curve that of the last; within 1e-6 of the affinity laws by hand |
| `TRANSFORMTest.Fluid.Machines.Pump_DefaultPower` | the default points of the three efficiency characteristics of the pumps, flow from 0.1 to 1.4 of nominal | each gives $1 - (1 - \dot V_s/\dot V_{nominal})^2$, with 1 as the highest value, at the nominal flow |

Not covered by a test: speed and impeller diameter other than nominal in the efficiency
characteristics other than the two `QuadraticCurve` classes of the pumps, `x_curve` not in rising order, the pump's assert (a run that stops is not a
regression test).

![Efficiency against flow for the five classes, quadraticCurve for four sets of data, and power_quadraticCurve for two](figure.svg)
