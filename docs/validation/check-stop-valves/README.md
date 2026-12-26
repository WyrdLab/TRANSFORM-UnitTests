# Check valve, stop valve, on-off valve and valve characteristics

`TRANSFORM.Fluid.Valves.CheckValve` is a linear resistance that can block reverse flow.
`TRANSFORM.Fluid.Valves.StopValve` opens or closes a flow path for the whole run; open, it has no
resistance.

## Equations

`CheckValve`, with $\Delta p$ = `port_a.p - port_b.p`, and the resistance $R$:

$$\dot m = \begin{cases} \max(\Delta p/R,\ 0) & \texttt{checkValve = true} \\ \Delta p/R & \texttt{checkValve = false} \end{cases}$$

so with the check function on, the valve passes flow from `port_a` to `port_b` only, with no leakage
when closed. It is written with a path parameter $s$, the flow while open and $\Delta p$ over a fixed resistance while closed, so that it can be solved with $R$ close to zero. `StopValve` sets $\dot m = 0$ when closed (`stopValve = true`) and $\Delta p = 0$ when open.

Both carry enthalpy, composition and trace substances across unchanged in the direction of the flow.
Both allow reverse flow by default (`allowFlowReversal = true`, the setting that tells the tool a port's
flow may change sign), so where a valve's port meets two or more other ports, the fluid coming back
through the valve takes part in the mixing there.

`ValveDiscrete` is in proportion to the pressure drop, with the leakage `opening_min` when closed:

$$\dot m = \frac{\dot m_{nom}}{\Delta p_{nom}} \Delta p \cdot \begin{cases} 1 & \texttt{open = true} \\ \texttt{opening\_min} & \texttt{open = false} \end{cases}$$

The characteristics in `Valves.BaseClasses.ValveCharacteristics` give the share $r$ of the flow coefficient at the opening $y$, so that
$\dot m = r A_v \sqrt{\rho \Delta p}$ in `ValveIncompressible`: `linear` $r = y$, `quadratic` $r = y^2$, `one` $r = 1$, and
`equalPercentage` with the rangeability $R$

$$r = R^{\,y - 1} \;\; (y > \delta), \qquad r = \frac{y}{\delta} R^{\,\delta - 1} \;\; (y \le \delta)$$

`ValveLinear` passes a flow in proportion to the opening $y$ and the pressure drop, $\dot m = y\, \dot m_{nom}\, \Delta p/\Delta p_{nom}$. `BoundaryConditions.FixedBoundary` with
`use_p = false` sets the density; its pressure follows from the density and the temperature or the enthalpy.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Valves.CheckStopValve_Reversal` | the pressure at the far end is a sine of 1 bar about the source pressure, so the flow reverses every half period. Three paths with a square-law loss in series ($\Delta p_{nom}$ = 10 kPa at 1 kg/s): a check valve with the check function off ($R$ = 1e4), one with it on, and an open stop valve. Two paths where an open valve's `port_a` meets sources at 300 K and 320 K, with the far end at 350 K | the flows at 1 bar match the hand solutions of $R \dot m + \Delta p_{nom} \dot m |\dot m| / \dot m_{nom}^2 = \Delta p$ (2.70156 kg/s) and $\Delta p_{nom} (\dot m / \dot m_{nom})^2 = \Delta p$ (3.16228 kg/s) within 1e-3; the blocked check valve passes no reverse flow; the junction temperature is 350 K while the flow is reversed and 310 K forward, the mixing rule of the fluid ports, within 0.1 K |
| `TRANSFORMTest.Fluid.Valves.CheckValve_SmallResistance` | two check valves with the default $R$, close to zero, before linear resistances of 40 and 50 kPa/(kg/s); the pressure difference swings by 80 kPa, one valve starts closed and one open | the flow (0 or 2 kg/s at the peaks) by hand within 1e-4, the water that has passed (0.955 and 0.764 kg) within 1e-3 |
| `TRANSFORMTest.Fluid.Valves.Characteristics_OnOff` | water at 5 bar through three valves to 1 bar, opened from 0 to 1, with `equalPercentage` ($R$ = 30, $\delta$ = 0.1), `quadratic` and `one`; two on-off valves, one with a leakage of 5 %, open from 3 to 7 s while the flow reverses | all flows by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Valves.ValveLinear_Boundaries` | `ValveLinear` closing from 90 to 10 % between boundaries: air of given density and temperature against 1 to 4 bar, so that the flow turns, and wet steam of given density and enthalpy against 6 bar | pressure of the `FixedBoundary` from the ideal gas law by hand and from IAPWS-IF97 outside Modelica, flow in proportion to pressure drop and opening, trace substance of the side the air comes from; within 1e-5, for the steam 1e-4 |

Not covered by a test: two-phase or compressible flow, and a stop valve closed during a run (it is fixed
for the whole run by design).

![Left: the flows through the three series paths; right: the junction temperatures](figure.svg)
