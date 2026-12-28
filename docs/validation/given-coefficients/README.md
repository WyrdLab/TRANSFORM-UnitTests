# Convection with given coefficients, joined and closed ports

This page covers parts of `TRANSFORM.HeatAndMassTransfer`: the resistances `Resistances.Mass.Convection`, `Resistances.Heat.ConvectionMediaSimple`, `ConvectionMedia_singleNode` and `SemiInfinitePlane`; the closure models
`HeatTransfer.Models.Ideal` and `MassTransfer.Models.AlphasM`; and the boundaries `BoundaryConditions.Heat.Collector` and `Mass.AdiabaticMass_multi`.

## Equations

From a surface $s$ to a fluid $f$, for the wetted area $A$ and each substance $k$:

$$\dot Q = \alpha A (T_s - T_f), \qquad \dot n_k = \alpha_{M,k} A (C_{s,k} - C_{f,k}), \qquad Sh_k = \frac{\alpha_{M,k} d}{D_k}$$

- `Ideal` has no resistance: $T_s = T_f$, and the connected components set the heat flow.
- `Collector` joins ports: one temperature, and the sum of the heat flow rates.
- `AdiabaticMass_multi` closes ports: $\dot n_k = 0$, so a component behind a resistance keeps the concentration of its other side.
- A pipe has $A = \pi d L$ and the flow area $\pi d^2/4$ by default; with the flow area and the perimeter $P$ given, $A = P L$.

`SemiInfinitePlane`: after a step of its surface temperature by $\Delta T$ at $t = 0$, a thick solid takes the heat flow

$$\dot Q = \frac{\lambda A\, \Delta T}{\sqrt{\pi a t}}$$

It is infinite at $t = 0$; the default time of the model starts at `t_0` instead.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.Resistances`.

| Test | What it checks | Result |
| --- | --- | --- |
| `Convection_GivenCoefficients` | two substances through a film in opposite directions, a closed port, the second of two segments with `AlphasM`, three heat sources joined by `Collector`, and a wall with `Ideal` | the resistances by hand within 1e-6 |
| `SemiInfinitePlane_Start` | a step of 100 K, from the first instant | the equation above at 50.001 and 100.001 s after the step within 1e-6 (the elapsed time starts at `t_0` = 1 ms); finite at the start |
| `ConvectionMedia_Defaults` | default areas of `ConvectionMedia`, `ConvectionMedia_singleNode` and `Mass.ConvectionMedia` for 2 m of pipe and of a square duct | by hand within 1e-6; the velocity is compared with the baseline only |
| `ConvectionMedia_Water` | `ConvectionMediaSimple` and `ConvectionMedia_singleNode` with water | the first by hand within 1e-6; the second, turbulent flow in a smooth pipe, the equation of [single-phase-nusselt](../single-phase-nusselt/README.md) with IAPWS-IF97 properties within 1e-3 |
| `ConvectionMedia_R134a` | `ConvectionMedia`, `ConvectionMedia_singleNode` and `ConvectionMediaSimple` with R134a that warms up through its boiling point, where the medium gives no state within 1 K | density of the fluid state against CoolProp, 1.001 K from saturation where it is closer, within 1 %; the heat flow rate by hand within 1e-3; the time derivative of the shifted temperature against the slope of the saturation curve within 1 % |
