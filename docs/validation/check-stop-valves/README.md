# Check valve and stop valve

`TRANSFORM.Fluid.Valves.CheckValve` is a linear resistance that can block reverse flow.
`TRANSFORM.Fluid.Valves.StopValve` opens or closes a flow path for the whole run; open, it has no
resistance.

## Equations

`CheckValve`, with $\Delta p$ = `port_a.p - port_b.p`, the resistance $R$ and an internal variable $s$:

$$s R = \Delta p, \qquad \dot m = \begin{cases} \max(s, 0) & \texttt{checkValve = true} \\ s & \texttt{checkValve = false} \end{cases}$$

so with the check function on, the valve passes flow from `port_a` to `port_b` only, with no leakage
when closed. `StopValve` sets $\dot m = 0$ when closed (`stopValve = true`) and $\Delta p = 0$ when open.

Both carry enthalpy, composition and trace substances across unchanged in the direction of the flow.
Both allow reverse flow by default (`allowFlowReversal = true`, the setting that tells the tool a port's
flow may change sign), so where a valve's port meets two or more other ports, the fluid coming back
through the valve takes part in the mixing there.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Valves.CheckStopValve_Reversal` | the pressure at the far end is a sine of 1 bar about the source pressure, so the flow reverses every half period. Three paths with a square-law loss in series ($\Delta p_{nom}$ = 10 kPa at 1 kg/s): a check valve with the check function off ($R$ = 1e4), one with it on, and an open stop valve. Two paths where an open valve's `port_a` meets sources at 300 K and 320 K, with the far end at 350 K | the flows at 1 bar match the hand solutions of $R \dot m + \Delta p_{nom} \dot m |\dot m| / \dot m_{nom}^2 = \Delta p$ (2.70156 kg/s) and $\Delta p_{nom} (\dot m / \dot m_{nom})^2 = \Delta p$ (3.16228 kg/s) within 1e-3; the blocked check valve passes no reverse flow; the junction temperature is 350 K while the flow is reversed and 310 K forward, the mixing rule of the fluid ports, within 0.1 K |

Not covered by a test: two-phase or compressible flow, and a stop valve closed during a run (it is fixed
for the whole run by design).

![Left: the flows through the three series paths; right: the junction temperatures](figure.svg)
