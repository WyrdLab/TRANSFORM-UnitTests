# Friction, minor losses and buoyancy of the fittings

The fittings in `TRANSFORM.Fluid.FittingsAndResistances` give the pressure drop across a fitting from its
mass flow rate. This page covers the loss of a `SharpEdgedAdaptor`, the friction of `PipeLoss` in round and other sections, the minor (form)
loss of `PipeLoss`, `Entrance` and `Exit`, the loss of a `SpacerGrid`, and the buoyancy-driven flow
of `Buoyancy_withFriction` and `Buoyancy_specifyFriction`.

## Equations

Friction of `PipeLoss`, with the flow area $A$ and the hydraulic diameter $D = 4A/P$ of the section:

$$\Delta p_f = k f \frac{L}{D} \frac{\dot m |\dot m|}{2 \rho A^2}, \qquad \mathrm{Re} = \frac{|\dot m| D}{A \mu}$$

$f$ is the friction factor of a round pipe: $64/\mathrm{Re}$, and Swamee-Jain when the flow is turbulent. The shape
factor $k$ (`ks`: laminar, turbulent) comes from the models in `PipeLossResistance`. For a `Rectangle`
it is read from a table over the ratio of the short to the long side; a `Trapezoid` is taken as the rectangle
with its mean width and its height; a `Triangle` has a table over the angle between height and side.

Spacer grid with the blockage $\varepsilon$ (projected area of the grid over the flow area $A$ of the bundle):

$$\Delta p = K \frac{\dot m |\dot m|}{2 \rho A^2}, \qquad K = \min\left(C_v \varepsilon^2,\ 2\right), \qquad C_v = 3.5 + \frac{73.14}{\mathrm{Re}^{0.264}} + \frac{2.79 \cdot 10^{10}}{\mathrm{Re}^{2.79}}$$

Minor loss, with the flow area $A$ of the pipe and the density $\rho$ of the fluid in the fitting:

$$\Delta p_K = K \frac{\dot m |\dot m|}{2 \rho A^2}$$

`PipeLoss` uses `K_ab` while the flow runs from `port_a` to `port_b` and `K_ba` the other way;
`Entrance`, `Exit` and the other fittings with one coefficient use the same `K` both ways. The
coefficient's sign follows the flow direction, with no event at zero flow.

Sudden change of area in a `SharpEdgedAdaptor`, with the smaller area $A_0$ and its hydraulic diameter $D_0$, and the larger area $A_1$:

$$\Delta p = K \frac{\dot m |\dot m|}{2 \rho A_0^2}, \qquad \mathrm{Re} = \frac{|\dot m| D_0}{A_0 \mu}$$

$K$ is read from handbook tables over $A_0/A_1$ (0.1 to 0.6) and Re, one for the expansion and one for the contraction. In
turbulent flow it is $(1 - A_0/A_1)^2$ and $0.5 (1 - A_0/A_1)^{0.75}$. Above an area ratio of 0.6 the last column of the table falls to
zero at equal areas with the same powers of $1 - A_0/A_1$. Below Re = 5 the loss is laminar, $K = 30/\mathrm{Re}$, joined to the table at Re = 10.
The join gives the contraction a dip: at half the area $K$ falls from 6 at Re = 5 to 4.50 at Re = 7.4 and rises to 5 at Re = 10.

`MassTranportCoefficient` is not a pressure loss: its flow is $\dot m = \alpha S (T_a - T_b)$ with the temperatures of the fluid at each side.

`GasKineticTheory` is the flow of vapor to or from a liquid surface $S$, of which the fraction $f$ of the striking molecules passes:

$$\dot m = f S \sqrt{\frac{M}{2 \pi R T_a}} (p_a - p_b)$$

$T_a$ is the temperature of the vapor in `port_a`: that of the side the flow comes from. `MinorLossEstimate` is a calculator without ports, $\Delta p = K \rho v^2/2$, positive in both directions.

Buoyancy: a vertical or inclined passage with height difference $\Delta z$ = height(`port_b`) - height(`port_a`)
carries the flow that balances the density difference $\Delta \rho = \rho_b - \rho_a$ of the fluid at
its two ends against friction and the loss coefficient $K$:

$$\left(f \frac{L}{D} + K\right) \frac{v |v|}{2} = g\, \Delta z \frac{\Delta \rho}{\rho}$$

The flow runs from `port_a` to `port_b` when $\Delta z\, \Delta \rho > 0$ and the other way when it is
negative. `Buoyancy_withFriction` takes the friction factor $f$ from the Reynolds number (laminar below
`Re_lam`, Swamee-Jain above `Re_turb`); `Buoyancy_specifyFriction` takes a fixed $f$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_MinorLoss` | water at 300 K, the flow set to $\sin(\pi t)$ kg/s, through a `PipeLoss` (D = 0.05 m, `K_ab` = 1, `K_ba` = 2), an `Exit` (`K` = 2) and an `Entrance` (`K` = 1), both 0.05 m; the coefficients of `Exit` and `Entrance` are written as whole numbers | at 1 kg/s forward and backward the three drops match the equation above with the IAPWS-IF97 density (130.139, -260.278, 260.278, -260.278, 130.139 and -130.139 Pa) within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes` | the laminar factors of a rectangle 2:1, a trapezoid 40/50 x 10 mm and a triangle of 88°; water at 300 K, forward and backward, through 1.5 m of a slot of 20 x 2 mm at 0.01 kg/s (laminar) and 0.2 kg/s (turbulent), and of a round pipe of 20 mm | laminar factors against the exact solution of the flow in the section (Fourier series for rectangles, finite elements for the others): rectangle 0.980 (exact 0.972), triangle 0.752 (0.750), trapezoid 1.18 (1.134). Slot, laminar: 1039 Pa (exact 1026 Pa). Slot, turbulent, against Colebrook times the tabulated factor 1.08, and round pipe against Colebrook: within 1.3 % and 0.4 % |
| `TRANSFORMTest.Fluid.FittingsAndResistances.SuddenChange_Limits` | water, the flow a sine of 0.01 kg/s, from a slot of 100 x 2 mm to a duct of 10 x 10 mm (Re = 1000) and from 9.5 to 10 mm; the coefficients for Re from 1 to 1000 and for area ratios from 0.6 to 1 | the pressure drops (1.507 and -4.520 Pa, 0.336 and -0.726 Pa) and the velocities match the tabulated coefficients by hand; the coefficients are 30 at Re = 1, follow the joining function at Re = 6.7 and 7.9 (4.614 and 4.559 for the contraction), and are 0 at equal areas; all within 1e-3 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.MassTransportCoefficient_Directions` | 0.003 kg/(s.K) between water at 340 K and at 300 to 380 K | 0.12 to -0.12 kg/s, and the enthalpy flow with the temperature of the side the fluid comes from, within 1e-6 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.SpacerGrid_Blockage` | water through three grids with a blockage of 0.2, 0.3 and 0.45, the Reynolds number from 10,000 to 100,000 | the loss coefficients match the equation above by hand within 1e-3, from 0.405, 0.911 and 2 (the limit) to 0.280, 0.630 and 1.418 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.VaporFlux_MinorLoss` | steam through 0.3 m² with $f$ = 0.04, from 1.3 to 0.7 bar at 400 K against 1 bar at 500 K; a loss coefficient of 2.5 at a density of 900 kg/m³ and a velocity from 3 to -3 m/s | flows of 0.3343 to -0.2991 kg/s match the equation above with IAPWS-IF97 temperatures within 1e-4; pressure losses of 10,125 Pa at both ends and 0 between within 1e-5 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Buoyancy_Reversal` | water, the near end at 325 K and the far end at $325 + 25 \sin(\pi t)$ K, both at 1 bar. A rising passage (`Buoyancy_withFriction`, +90°, D = 0.05 m, L = 1 m, K = 1) and a falling one (`Buoyancy_specifyFriction`, -90°, f = 0.02, K = 1) | the flows match hand solutions of the equation above with IAPWS-IF97 properties (-0.82826 and 0.68197 kg/s rising, 0.84441 and -0.70825 kg/s falling, at t = 0.5 and 1.5 s) within 2e-3, and pass through zero at t = 1 s |

Not covered by a test: the way the coefficient of a sudden change falls to zero between an area ratio of 0.6 and 1, for which no data are at hand, the turbulent shape factors, which come from a handbook table without a
second source, two-phase or compressible flow, and the property state of the buoyancy fittings when the two ends are at different pressures.

![Left: the three minor losses against time; right: the two buoyancy flows](figure.svg)
