# Valve for liquids that may flash

`TRANSFORM.Fluid.Valves.ValveVaporizing` gives the flow of a liquid through a valve, and limits it when the liquid
flashes at the narrowest point of the jet.

## Equations

With the flow coefficient $A_v$ (from `Av`, `Kv` or `Cv`), the characteristic $\phi$ of the opening, and pressure and density
at the inlet:

$$\dot m = \phi A_v \sqrt{\rho_1 \, \Delta p_{eff}}, \qquad \Delta p_{eff} = \min\left(p_1 - p_2,\ F_l^2 (p_1 - F_f \, p_{sat})\right), \qquad F_f = 0.96 - 0.28 \sqrt{p_{sat}/p_{crit}}$$

A run stops with a message when the coefficient that `CvData` asks for is not given.

$F_l$ is the pressure recovery factor `Fl_nominal`, $p_{sat}$ the saturation pressure at the inlet temperature.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Valves.ValveVaporizing_Choking` | water at 20 bar and 450 K through two valves open to 75 %, while the outlet pressure falls from 15 to 2 bar: one with `Av` = 1.2e-4 m2 and the default `CvData`, one with `Kv` = 5 m3/h and $F_l$ = 0.8 | the flows match the equations above with IAPWS properties, 1.8997 and 2.1987 kg/s at 15 bar, 2.6027 and 2.6777 kg/s choked, within 5e-4 and 3e-3 (the library rounds the conversion of `Kv` by 0.3 %) |

Not covered by a test: reversed flow, for which choking is not calculated, and the stop without a flow coefficient.
