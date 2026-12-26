# Valves whose flow can choke: liquids that may flash, gases and steam

`TRANSFORM.Fluid.Valves.ValveVaporizing` gives the flow of a liquid through a valve, and limits it when the liquid
flashes at the narrowest point of the jet.

## Equations

With the flow coefficient $A_v$ (from `Av`, `Kv` or `Cv`), the characteristic $\phi$ of the opening, and pressure and density
at the inlet:

$$\dot m = \phi A_v \sqrt{\rho_1 \, \Delta p_{eff}}, \qquad \Delta p_{eff} = \min\left(p_1 - p_2,\ F_l^2 (p_1 - F_f \, p_{sat})\right), \qquad F_f = 0.96 - 0.28 \sqrt{p_{sat}/p_{crit}}$$

A warning is given when `CvData` asks for `Kv` or `Cv` and it is zero or not given, and `ValveVaporizing` stops without a flow coefficient; the other valves then size `Av` for the nominal operating point.
The fluid at the inlet must be liquid: for steam a warning is given.

$F_l$ is the pressure recovery factor `Fl_nominal`, $p_{sat}$ the saturation pressure at the inlet temperature.

`TRANSFORM.Fluid.Valves.ValveCompressible` is for a gas or steam, with the pressure drop ratio $x = (p_1 - p_2)/p_1$ and its critical value $F_{xt}$ (`Fxt_full` times `xtCharacteristic`):

$$\dot m = \phi A_v\, Y \sqrt{\rho_1 p_1 \min(x, F_{xt})}, \qquad Y = 1 - \frac{\min(x, F_{xt})}{3 F_{xt}}$$

The flow does not rise further once $x$ exceeds $F_{xt}$. In reversed flow the inlet is the other side.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Valves.ValveVaporizing_Choking` | water at 20 bar and 450 K through two valves open to 75 %, while the outlet pressure falls from 15 to 2 bar: one with `Av` = 1.2e-4 m2 and the default `CvData`, one with `Kv` = 5 m3/h and $F_l$ = 0.8 | the flows match the equations above with IAPWS properties, 1.8997 and 2.1987 kg/s at 15 bar, 2.6027 and 2.6777 kg/s choked, within 5e-4 and 3e-3 (the library rounds the conversion of `Kv` by 0.3 %) |
| `TRANSFORMTest.Fluid.Valves.Valves_Closing` | valves that close, stay closed and open again: air through a `ValveCompressible` whose $F_{xt}$ falls to zero with the opening, water through a `ValveVaporizing` with `use_Re = true` and through a `ValveIncompressible` sized without `Av` from an operating point at an opening of 0.4 | 0.0751, 0.5955 and 2.866 kg/s open by hand within 2e-4, half open within 2e-3, none closed |
| `TRANSFORMTest.Fluid.Valves.Valves_NoCoefficient` | `ValveIncompressible` in water and `ValveCompressible` in air with `use_Re = true`: without a value for the `Kv` or `Cv` that `CvData` asks for, and with one | no flow without, with a warning; 0.5506 and 0.06071 kg/s with one by hand, within 1e-3 |
| `TRANSFORMTest.Fluid.Valves.ValveCompressible_Choking` | air of 6 bar and 360 K through three valves against 1 to 8 bar: one with `Av`, one with `Kv`, a critical ratio that falls with the opening and `checkValve = true`, one sized from an operating point with choked flow and a quadratic characteristic | the flows match the equations above by hand within 1e-4: 0.1157 kg/s choked, 0 at equal pressures and -0.1409 kg/s backward for the first valve |

Not covered by a test: reversed flow in `ValveVaporizing`, for which choking is not calculated, and the messages.
