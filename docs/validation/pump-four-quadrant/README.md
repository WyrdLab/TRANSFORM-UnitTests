# Four-quadrant pump (Pump_FourQuadrant)

`TRANSFORM.Fluid.Machines.Pump_FourQuadrant` gives a centrifugal pump's head and shaft torque at any
speed and flow, forward or reverse, from one map with no switch between regions: normal pumping, zero
flow, reverse flow, zero speed and reverse rotation. A tripped pump on a shaft can therefore coast down,
be driven backwards by the circuit and run as a turbine. The map is a reference set of Suter curves
(`PumpCharacteristics.NondimensionalCurves`, default `Radial`) scaled by the rated point, optionally
with the user's rated-speed curve joined into it. The body (ports, mass and energy balances, optional
volume `V`, `nParallel`) is `BaseClasses.PartialPump_Simple`.

## Ratios

With the rated values marked $R$ and the impeller diameter $D$ (exponent $n_D$ = 3 for `Similar`
scaling, 1 for `Trimmed`):

| Ratio | Meaning |
| --- | --- |
| $\alpha = \omega/\omega_R$ | speed |
| $v = \dot V / \big(\dot V_R\,(D/D_R)^{n_D}\big)$ | volume flow |
| $\gamma = \rho/\rho_R$ | density |
| $h = H/\big(H_R\,(D/D_R)^2\big)$ | head |
| $\beta = \tau_{hyd}/\big(\tau_R\,(D/D_R)^{n_D+2}\big)$ | hydraulic torque |

with $\tau_R = \Delta p_R\,\dot V_R/(\eta_R\,\omega_R)$ and $\Delta p = \rho\, g\, H$.

## Equations

**Suter map.** One head curve and one torque curve over the angle $\theta$:

$$\theta = \pi + \operatorname{atan2}(v, \alpha), \qquad h = (\alpha^2 + v^2)\, W_H(\theta), \qquad
\beta = \gamma\,(\alpha^2 + v^2)\, W_B(\theta)$$

No division and no switch: at $\alpha = v = 0$ both are 0 whatever $\theta$ is.

**Which data where.**

| Data given | User's data | Join | Reference set |
| --- | --- | --- | --- |
| Rated point only | scales the map | none | everywhere |
| Rated-speed curve (`use_curve`, flows $\ge 0$) | at rated speed, first to last point | from the curve's ends to zero speed, on both sides | at zero speed and beyond (reverse rotation, turbine) |
| Curve with reverse-flow points (shaft power required) | at rated speed, first (reverse) point to last | as above | as above |
| Own four-quadrant tables (redeclare `NonDimCurve`) | everywhere | none (with a curve: as above) | replaced by the user's tables |

**User curve.** At rated speed the points $(v_i, h_i)$ are joined by a cubic spline $h(v)$ (monotone
where the points are), and on the arc from $\theta_0 = \pi + \arctan v_1$ to $\theta_1 = \pi + \arctan v_n$

$$W_H^u(\theta) = \frac{h(v)}{1 + v^2}, \qquad W_B^u(\theta) = \frac{\beta(v)}{1 + v^2}, \qquad v = \tan(\theta - \pi).$$

The torque comes from shaft power, $\beta(v) = W(v)/(\tau_R\,\omega_R)$ splined directly, or from
efficiency, $\beta(v) = \eta_R\, h(v)\, v/\eta(v)$ with $\eta(v)$ a shape-preserving spline through the
efficiency points. Efficiency data say nothing about the torque at zero flow, so for efficiency data that
start at $v = 0$ the torque below $v_b = \min(v_2, 0.5)$ is the cubic Hermite polynomial that matches the
reference set's shut-off torque and slope at $v = 0$ and the efficiency torque and slope at $v_b$ (the
shut-off blend). Points below zero flow need shaft-power data, and the head there must not fall as the
reverse flow grows.

**Join.** With $\theta_c$ the angle clamped to the arc, $s$ the distance beyond it as a fraction of its
band (the rest of the quadrant: to $\theta = \pi/2$ below the arc, to $3\pi/2$ above it), and
$w = 1 - s^2 (3 - 2 s)$:

$$W = W^{ref}(\theta) + w\,\Big[W^u(\theta_c) - W^{ref}(\theta_c) + \Delta W'\,(\theta - \theta_c)\Big]$$

for both $W_H$ and $W_B$, where $\Delta W'$ is the difference of the curve's and the reference set's slopes
$dW/d\theta$ at the arc end the angle lies beyond. On the arc $W = W^u$; at its ends value and slope match;
across the band the offset fades out with zero slope at both band ends.

**Shaft and friction.** With `use_shaft` the speed follows the flange:

$$\tau = J\,\dot\omega + \tau_{hyd} + \tau_f, \qquad
\tau_f = \tau_R\,(c_0 + c_1 \lvert\alpha\rvert + c_2 \alpha^2)\,\frac{\alpha}{\sqrt{\alpha^2 + \alpha_{small}^2}}$$

Friction is 0 by default ($c_0 = c_1 = c_2 = 0$): rated and curve data are total pump data and already
hold the bearing and seal losses. With `curveIncludesFriction` the friction at rated speed,
$f = (c_0 + c_1 + c_2)/\sqrt{1 + \alpha_{small}^2}$, is taken out of the curve's torque
($\beta \to \beta - f$ on the arc), so the shaft power at rated speed is the curve's. Without a shaft,
`controlType` holds the speed, the flow, the suction or discharge pressure, or the pressure rise, and the
map gives the rest. All shaft power, friction included, goes into the fluid: $W = \omega\,(\tau_{hyd} + \tau_f)$.

**Density.** The flow, the head-to-pressure conversion and $\gamma$ use the density at the discharge
pressure with the inlet's enthalpy and composition,

$$\rho = \rho\big(p_b,\ h_{in},\ X_{in}\big),$$

for liquids. The reported efficiency `eta_is` $= \Delta h_{ideal}/\Delta h$ is given only in normal
pumping (flow, pressure rise and enthalpy rise positive) and is 0 elsewhere.

**Check valve.** With `checkValve` (default off) one variable $s$ describes both states of an ideal
check valve inside the pump, as in `Modelica.Fluid.Machines.BaseClasses.PartialPump`:

$$v = \begin{cases} s & s > 0 \\ 0 & s \le 0 \end{cases}, \qquad
H = \big(h - \min(s, 0)\big)\, H_R\,(D/D_R)^2$$

with $h$ the map's head at that flow and speed. Open ($s > 0$), $s$ is the relative flow. Closed
($s \le 0$), the flow is 0 and $-s\,H_R\,(D/D_R)^2$ is the head the valve holds: the difference between
the outlet pressure and the pump's head at zero flow. The valve opens and closes at events where $s$
crosses 0; no equation changes. While it is closed the pump still takes the map's torque at zero flow,
and with a fluid volume `V` all of that power heats the fluid it holds. Without the option $s = 0$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_RatedPoint` | rated point only, against a loss through the origin; speed set point stepped 100 to 60 %, flow and discharge-pressure set points stepped to 60 % flow (the model also holds a suction-pressure and a pressure-rise set point; those two are not tracked) | rated point before the step; flow, head and shaft power 0.6, 0.36 and 0.216 times rated after it, and the solved speeds 0.6 times rated, each within 1e-6 of the closed form |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_Wylie` | the pump power failure of Wylie and Streeter (Fluid Transients, 1978, Appendix E): coast-down on the shaft inertia with the `Mixed` data, valve closing, bypass opening, no friction | relative speed within 0.001 and relative flow within 0.007 of the book's printed table (figure below) |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_ShutOff` | efficiency curve from zero flow, pump volume 10 L, valve closed to zero at rated speed | the flow passes the shut-off blend and stops; the shaft power at zero flow heats the held water |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_CurveSweep` | shaft-power curve with a reverse-flow point, rated speed, flow swept from -1.5 to 2 times rated | the given head and torque at the points; the joins continue them smoothly on both sides (second figure) |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_Efficiency` | efficiency curve 0.8 with friction $c_0 = 0.01$, `curveIncludesFriction` on and off, flow ramped from 0.1 to 1.4 times rated | above the shut-off blend the effective efficiency is 0.8 within 1e-6 with the option on; with it off the shaft power is the friction ($c_0\,\tau_R\,\omega_R$) higher |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_SetPoints` | pressure-rise set point (through the input port, in bar) and suction-pressure set point (through `p_input`), each ramped against a linear resistance, no shaft | the speeds the pump solves for each set point, and the flows they give |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_FallingEfficiency` | head and efficiency curves with a peak at rated flow, 100 bar rise in steam-table water, flow swept from 0.2 to 1.9 times rated, past the last curve point | head past the last point, shaft power and reported efficiency from the shape-preserving efficiency spline |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_TripFriction` | motor trip on a shaft with friction ($c_0$, $c_2$), flow reverses and the pump turns backwards | speed and flow in reverse rotation, where friction opposes the turning direction |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_ReverseFlow` | rated speed, no fluid volume, flow pushed backwards from 1.2 to 0.2 times rated | shaft power and the enthalpy rise of the reversed flow |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_NaturalCirculation` | closed loop with a heater below a cooler, riser and downcomer with mean properties (`useUpstreamScheme = false`); motor trip on a shaft, no friction, heater kept on | the flow settles into natural circulation through the pump, which the flow keeps turning forwards (third figure): loop flow, shaft speed, heater outlet temperature and discharge pressure, the same in Dymola and OpenModelica |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_CheckValve` | `checkValve`, no shaft, no fluid volume, efficiency curve from zero flow (head at zero flow $2\alpha^2$ times rated): at rated speed the outlet pressure ramps past the head at zero flow and back; a second pump's speed ramps to standby and back against a fixed outlet pressure | the valve closes and reopens where the head at zero flow equals the outlet pressure (twice the rated rise; half the rated speed); while closed $s = 2\alpha^2 - \Delta p/\Delta p_R$, and the flow stays 0 where without the valve it reverses (figure below) |
| `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_PumpingSystem` | `TRANSFORM.Fluid.Examples.MSLFluid.PumpingSystem` with this pump and `checkValve` in place of `Pump`, rated at its curve's middle point (0.25 m3/s, 60 m at 1200 rpm), with the 50 L fluid volume of `Modelica.Fluid.Examples.PumpingSystem`: an on-off controller starts and stops the pump that lifts water 50 m into a reservoir | at standby speed the valve holds the column; it opens and closes at each start and stop: discharge pressure, flow, shaft power and reservoir level |
| `TRANSFORM.Fluid.Machines.Examples.Pump_FourQuadrant_Trip` | motor trip on a shaft into a higher discharge tank | coast-down, flow reversal and reverse rotation to a steady turbine speed |

Not covered by a test: `checkValve` with a shaft or with `nParallel` above 1, natural circulation through a pump held at zero speed, impeller diameters other
than rated, `nParallel` above 1, own four-quadrant tables, the `Degradation` and `Monitoring` slots, set
points the map cannot meet, and published data with reverse flow or reverse rotation.

![Speed and flow after the power failure: the test against Wylie and Streeter's printed values](figure.svg)

![Head and torque at rated speed: the user's points, the curve between them and the joins beyond them](data.svg)

![Loop flow and pump speed after the motor trip: the flow settles into natural circulation through the freewheeling pump](natural-circulation.svg)

![Check valve: outlet pressure or speed (top) and s (bottom) of the two pumps; grey, valve closed](check-valve.svg)
