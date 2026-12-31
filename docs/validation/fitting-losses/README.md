# Friction, minor losses and buoyancy of the fittings

The fittings in `TRANSFORM.Fluid.FittingsAndResistances` give the pressure drop across a fitting from its
mass flow rate. This page covers the losses of bends, cones, orifices, tees and the `SharpEdgedAdaptor`, the friction of `PipeLoss` in round and other sections, the minor (form)
loss of `PipeLoss`, `Entrance` and `Exit`, the loss of a `SpacerGrid`, and the buoyancy-driven flow
of `Buoyancy_withFriction` and `Buoyancy_specifyFriction`.

## Equations

Friction of `PipeLoss`, with the flow area $A$ and the hydraulic diameter $D = 4A/P$ of the section:

$$\Delta p_f = k f \frac{L}{D} \frac{\dot m |\dot m|}{2 \rho A^2}, \qquad \mathrm{Re} = \frac{|\dot m| D}{A \mu}$$

$f$ is the friction factor of a round pipe: $64/\mathrm{Re}$, and Swamee-Jain when the flow is turbulent. The shape
factor $k$ (`ks`: laminar, turbulent) comes from the models in `PipeLossResistance`. For a `Rectangle`
it is read from a table over the ratio of the short to the long side; a `Trapezoid` is taken as the rectangle
with its mean width and its height; a `Triangle` has a table over the angle between height and side. The laminar factor of a concentric `Annulus` with the diameter ratio
$\kappa$ is exact: $(1 - \kappa)^2 / (1 + \kappa^2 + (1 - \kappa^2)/\ln\kappa)$, from 1 for a vanishing inner tube to 1.5 for a narrow gap.

A `PipeLoss` that rises by $\Delta z$ adds the static head $\rho g \Delta z$. Its density, as that of all fittings here, is the one of the fluid that enters, whichever end that is.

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
turbulent flow, above Re = 3500 for the expansion and 10,000 for the contraction, it is $(1 - A_0/A_1)^2$ and $0.5 (1 - A_0/A_1)^{0.75}$, joined to the tables over 200 and 1000 on either side.
Between Re = 2000 and 3000 a straight line between the two points of the expansion table falls faster than $\mathrm{Re}^{-2}$ for area ratios from about 0.15 to 0.26 and above 0.33, which would let the pressure drop fall while the flow rises; there $K$ follows $\mathrm{Re}^{-1.9}$ through the point at 3000 (up to 11 % below the line). Above a ratio of 0.5 the table itself falls that fast: $K$ is held above it, 0.231 instead of 0.20 at Re = 3000 and a ratio of 0.6, until it meets the turbulent equation near Re = 3600. Above an area ratio of 0.6 the last column of the table falls to
zero at equal areas with the same powers of $1 - A_0/A_1$. Below Re = 5 the loss is laminar, $K = 30/\mathrm{Re}$, joined to the table at Re = 10.
The join gives the contraction a dip: at half the area $K$ falls from 6 at Re = 5 to 4.50 at Re = 7.4 and rises to 5 at Re = 10.

`MassTranportCoefficient` is not a pressure loss: its flow is $\dot m = \alpha S (T_a - T_b)$ with the temperatures of the fluid at each side.

`GasKineticTheory` is the flow of vapor to or from a liquid surface $S$, of which the fraction $f$ of the striking molecules passes:

$$\dot m = f S \sqrt{\frac{M}{2 \pi R T_a}} (p_a - p_b)$$

$T_a$ is the temperature of the vapor in `port_a`: that of the side the flow comes from. `MinorLossEstimate` is a calculator without ports, $\Delta p = K \rho v^2/2$, positive in both directions.

Buoyancy: a vertical or inclined passage between two vessels, with height difference $\Delta z$ = height(`port_b`) - height(`port_a`)
carries the flow that balances the density difference $\Delta \rho = \rho_b - \rho_a$ of the fluid at
its two ends against friction and the loss coefficient $K$:

$$\left(f \frac{L}{D} + K\right) \frac{v^2}{2} = g\, \max\left(\Delta z \frac{\Delta \rho}{\rho},\ 0\right)$$

With $\Delta z\, \Delta \rho > 0$ the denser fluid is on top, and the fluid at `port_a`, whose density is $\rho$, flows to `port_b`: up if it is the lighter one below, down if it is the denser one above.
With the lighter fluid on top nothing flows: any flow would lift dense or sink light fluid and so need energy, and friction needs more. `Buoyancy_withFriction` takes the friction factor $f$ from the Reynolds number (laminar below
`Re_lam`, Swamee-Jain above `Re_turb`); `Buoyancy_specifyFriction` takes a fixed $f$.

A resistance built on `BaseClasses.PartialResistance_wHeat` heats the passing fluid, whichever way it flows:

$$h_{out} = h_{in} + \frac{\dot Q}{\max(|\dot m|, \dot m_{small})}$$

It stores nothing. Below $\dot m_{small}$ the fluid takes up the share $|\dot m|/\dot m_{small}$ of the heat, and none at rest; the rest is lost from the balance. The heat port has the temperature of the leaving fluid, as in a mixed volume, so a wall of temperature $T_w$ behind a conductance $G$ gives $\dot Q = G (T_w - T_{out})$ in both directions, and the fluid does not pass the temperature of the wall.

### Bends, cones, orifices

All of these use $\Delta p = K \dot m |\dot m|/(2 \rho A^2)$ with the density of the fluid that enters and the area $A$ of the pipe, for a cone that of its narrow end.
$f$ is the friction factor of the pipe ($64/\mathrm{Re}$, or Swamee-Jain).

| Fitting | $K$ |
| --- | --- |
| Smooth bend (`Elbow`), angle $\alpha$, radius $R$ of the center line | $f \alpha \frac{R}{D} + (0.10 + 2.4 f) \sin\frac{\alpha}{2} + \frac{6.6 f (\sqrt{\sin(\alpha/2)} + \sin(\alpha/2))}{(R/D)^{4\alpha/\pi}}$ |
| `MiterBend`, angle $\alpha$ | $0.42 \sin\frac{\alpha}{2} + 2.56 \sin^3\frac{\alpha}{2}$ |
| Thin `Orifice` and `PerforatedPlate`, open share $a$ of the area | $\left(\frac{1 + 0.707 \sqrt{1 - a} - a}{a}\right)^2$ |
| Contraction in a cone (`SmoothAdaptor`), angle $\alpha$ between its sides, $\beta = d/D$ | $\frac{f (1 - \beta^4)}{8 \sin(\alpha/2)} + 0.0696 \sin\frac{\alpha}{2} (1 - \beta^5) \lambda^2 + (\lambda - 1)^2$, with $\lambda = 1 + 0.622 \left(\frac{\alpha}{\pi}\right)^{0.8} (1 - 0.215 \beta^2 - 0.785 \beta^5)$ |
| Expansion in a cone up to 20° | $8.3 \tan^{1.75}\frac{\alpha}{2}\, (1 - \beta^2)^2 + \frac{f (1 - \beta^4)}{8 \sin(\alpha/2)}$; above 20° other fits of the same source |

### Tees and wyes

`TeeJunctionVolumeLoss` refers the losses of the straight leg and of the branch to the velocity of the combined flow. With the share $q$ of the branch in the flow, $\beta$ = diameter of the
branch over that of the pipe and the angle $\theta$ of the branch:

| Loss | $K$ |
| --- | --- |
| Branch, dividing flow | $G \left(1 + H (q/\beta^2)^2 - J (q/\beta^2) \cos\theta\right)$ |
| Branch, combining flow | $C \left(1 + (q/\beta^2)^2 - 2 (1 - q)^2 - F q^2/\beta^2\right)$ |
| Straight leg, dividing flow | $M q^2$ |
| Straight leg, combining flow | $1 - (1 - q)^2 - F q^2/\beta^2$; from 75° on $1.55 q - q^2$ |

$C$, $F$, $G$, $H$, $J$ and $M$ come from the tables of the source. For the branch of a tee in dividing flow the source, as the `fluids` library for Python quotes it, gives $H$ = 0.3 and $J$ = 0 for equal
diameters only and $H$ = 1, $J$ = 2 otherwise. `K_branchDiverging_Crane` uses the first pair from $\beta$ = 2/3 on and for all angles of 75° and more. The source has wyes up to 60° and tees of 90°, nothing between. With 90 % of the flow in the
branch this gives $K$ = 2.01 instead of 4.37 for $\beta$ = 0.7 and 1.70 instead of 2.78 for 0.9; with 10 %, 1.012 instead of 1.042 and 1.008 instead of 1.018. `TeeJunctionVolume_withResistances` takes a resistance for each leg instead.

### Sector and ellipse

The laminar factor of an `Ellipse` with the axes $a \ge b$ and the perimeter $P$ is exact: $f \mathrm{Re}/64 = (a^2 + b^2) \left(\pi / P\right)^2 / 2$. That of a `CircleSector` is a table over its angle.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_MinorLoss` | water at 300 K, the flow set to $\sin(\pi t)$ kg/s, through a `PipeLoss` (D = 0.05 m, `K_ab` = 1, `K_ba` = 2), an `Exit` (`K` = 2) and an `Entrance` (`K` = 1), both 0.05 m; the coefficients of `Exit` and `Entrance` are written as whole numbers | at 1 kg/s forward and backward the three drops match the equation above with the IAPWS-IF97 density (130.139, -260.278, 260.278, -260.278, 130.139 and -130.139 Pa) within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_Shapes` | the laminar factors of a rectangle 2:1, a trapezoid 40/50 x 10 mm and a triangle of 88°; water at 300 K, forward and backward, through 1.5 m of a slot of 20 x 2 mm at 0.01 kg/s (laminar) and 0.2 kg/s (turbulent), and of a round pipe of 20 mm | laminar factors against the exact solution of the flow in the section (Fourier series for rectangles, finite elements for the others): rectangle 0.980 (exact 0.972), triangle 0.752 (0.750), trapezoid 1.18 (1.134). Slot, laminar: 1039 Pa (exact 1026 Pa). Slot, turbulent, against Colebrook times the tabulated factor 1.08, and round pipe against Colebrook: within 1.3 % and 0.4 % |
| `TRANSFORMTest.Fluid.FittingsAndResistances.SuddenChange_Limits` | water, the flow a sine of 0.01 kg/s, from a slot of 100 x 2 mm to a duct of 10 x 10 mm (Re = 1000) and from 9.5 to 10 mm; the coefficients for Re from 1 to 1000 and for area ratios from 0.6 to 1 | the pressure drops (1.507 and -4.520 Pa, 0.336 and -0.726 Pa) and the velocities match the tabulated coefficients by hand; the coefficients are 30 at Re = 1, follow the joining function at Re = 6.7 and 7.9 (4.614 and 4.559 for the contraction), and are 0 at equal areas; all within 1e-3 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_Reversal` | water of 350 K forward and 300 K backward, 0.4 kg/s, through a `PipeLoss` that rises by 4 m and an `ElevationChange` with `use_arrivingFluid = true` that falls by 6 m; a `NominalLoss` between water of 440 K at 15 to 5 bar and at 10 bar | pressure drops (38,532 and 38,670 Pa; -57,296 and -58,640 Pa), the static head of the pipe and the flow (4.384 and -4.383 kg/s) by hand with IAPWS-IF97 properties of the fluid that enters, within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Fittings_MoistAir` | air of 310 K with 20 g/kg of water on one side and of 290 K with 5 g/kg on the other, pressure difference from 100 to -100 Pa: a `NominalLoss`, a `SpecifiedResistance`, and a volume between two of these | the flow (0.0962 kg/s forward, 0.0999 kg/s backward) and the density of the arriving air (1.1114 and 1.1976 kg/m³) by hand within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.ElevationChange_BetweenVolumes` | three `ElevationChange` (3 m down, 3 m down, 1.5 m up) that join a tank with water of 2 bar and 72 °C directly to a heated volume with a steady start; a valve leads on; the flow of the second one is reversed; a fourth one, 3 m down, with helium-xenon of 20 bar and 700 K | at the start the flows (34.118, -21.882 and 10.941 kg/s; 0.03927 kg/s of gas by the ideal gas law) and the enthalpies of the volumes by hand with IAPWS-IF97 properties, within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_ZeroFlow` | water of 300 K 5 m below water of 350 K, the pressure at the bottom from above the head of the cold water to below that of the warm water; an `ElevationChange` with `use_arrivingFluid = true` in series with a `NominalLoss`, a `SpecifiedResistance` and a valve, and a `PipeLoss` of 2 mm and of 500 mm | the flow passes zero twice without a stop and is zero between the two heads; flows on both sides by hand with IAPWS-IF97 properties within 1e-4, in the narrow pipe (laminar) within 2e-3 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.StaticHead_WarmBelow` | two `PipeLoss` that rise by 5 m with the warm water below the cold, 1 m bore with upward flow and 40 mm with downward flow; one with a height of 3 m, minor losses and no length, whose flow reverses | flows by hand with IAPWS-IF97 properties within 1e-4 (1e-3 near the reversal) |
| `TRANSFORMTest.Fluid.FittingsAndResistances.SuddenChange_Turbulent` | coefficients of expansions to 1/0.3 and 1/0.6 of the area for Re from 2000 to 4000 and of a contraction to 0.1 for Re from 6000 to 12,000; rows of rising flows for area ratios from 0.05 to 0.9, also for the laminar part of the expansion alone and with a turbulent correction factor below the laminar one; water from 20 mm to 2.5 times the area and back in turbulent flow | the coefficients at the nodes of the tables and in turbulent flow, and the pressure drops (659.5 and -624.4 Pa) by hand within 1e-4; no loss falls while the flow rises |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Bends_Wye_Angles` | a `MiterBend` of -0.7 rad and an `Elbow` of -1.3 rad with `Re_lam` = `Re_turb`, water forward and backward; wyes of 60° with a branch as wide as the run and of 80 % of it; a volume behind a `MultiPort` without `ports_b` | pressure drops by the equations above within 1e-4, coefficients within 1e-6; the pressure of the closed volume stays |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeSections_Factors` | laminar factor of an annulus with a diameter ratio of 0.001 to 0.79; turbulent factor of a triangle and a sector from 60 to 90°; a trapezoid without given angles and one with one angle; NPS 8, schedule 30, and NPS 12, schedule 40 | the exact factor and the sides of the sections by hand within 1e-5; the turbulent factor 0.99 at 80°, read from the curve of the source; the diameters of ASME B36.10M within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Annulus_OffCenter` | an annulus of 12 and 30 mm whose inner tube lies off center by -7 to 7 mm | the factors by hand within 1e-5, the same on both sides |
| `TRANSFORMTest.Fluid.FittingsAndResistances.MassTransportCoefficient_Directions` | 0.003 kg/(s.K) between water at 340 K and at 300 to 380 K | 0.12 to -0.12 kg/s, and the enthalpy flow with the temperature of the side the fluid comes from, within 1e-6 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.SpacerGrid_Blockage` | water through three grids with a blockage of 0.2, 0.3 and 0.45, the Reynolds number from 10,000 to 100,000 | the loss coefficients match the equation above by hand within 1e-3, from 0.405, 0.911 and 2 (the limit) to 0.280, 0.630 and 1.418 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.VaporFlux_MinorLoss` | steam through 0.3 m² with $f$ = 0.04, from 1.3 to 0.7 bar at 400 K against 1 bar at 500 K; a loss coefficient of 2.5 at a density of 900 kg/m³ and a velocity from 3 to -3 m/s | flows of 0.3343 to -0.2990 kg/s match the equation above with the temperature of the steam that arrives within 1e-4; pressure losses of 10,125 Pa at both ends and 0 between within 1e-5 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Buoyancy_Reversal` | water, the near end at 325 K and the far end at $325 + 25 \sin(\pi t)$ K, both at 1 bar. A rising passage (`Buoyancy_withFriction`, +90°, D = 0.05 m, L = 1 m, K = 1) and a falling one (`Buoyancy_specifyFriction`, -90°, f = 0.02, K = 1) | with the denser water on top the flows match hand solutions of the equation above with IAPWS-IF97 properties (0.68522 kg/s rising at t = 1.5 s, 0.84711 kg/s falling at 0.5 s) within 5e-4; with the lighter water on top, and at equal densities, nothing flows |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Bends_Cones_Plates` | a smooth bend of 75°, a mitered bend of 60°, an orifice, two perforated plates and a cone of 12° in a line of 30 mm, water at 300 K forward (1.2 kg/s) and at 350 K backward (0.8 kg/s); expansions to 2 and 9 times the area and a contraction to half of it for cones of 10 to 170° | the pressure drops match the equations above, calculated outside Modelica with IAPWS-IF97 properties, within 2e-4 (from -139 to 318 Pa for the smooth bend); the coefficients of the cones within 1e-6 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Tees_Coefficients` | tees and wyes with a branch of 100, 90, 70 or 50 % of the diameter at 90° or 40°, which takes 10 to 90 % of the flow, dividing and combining; the branch of the tee in dividing flow has equal diameters | the equations above within 1e-6 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Tees_Losses` | `TeeJunctionVolumeLoss` and `TeeJunctionVolume_withResistances` with water; a dividing flow of 4 kg/s turns into a combining flow of 2.5 kg/s with water of 360 K from the branch | pressure differences and coefficients by the equations above within 1e-3; temperature of the mixture by its heat balance within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Tee_StartLowPressure` | a wye at 3 bar starts with all default values while 3 and 1 kg/s are drawn from its legs | loss coefficients of the straight leg and the branch within 1e-4 of the equations of Crane for dividing flow, by hand |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Tee_SteadyStart` | a dividing and a combining tee of 90 degrees with steady balances and water between two pressures; the pressure of the supply rises from 1.2 to 1.6 bar | flows within 1e-5 and temperature of the mixture within 0.02 K of a hand calculation with the equations of Crane and the water properties of CoolProp |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_OtherShapes` | laminar factor and hydraulic diameter of a sector of 20 to 180° and of an ellipse from 1:1 to 5:1; laminar pressure drop, forward and reversed, in a sector, an ellipse and a section with given sizes and factors | exact laminar solution: the table of the sector within 1.5 %, the factor of the ellipse within 1e-5, the pressure drops within 0.5 % |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Links_WithoutStorage` | links between components: `Pipes.parallelFlow` with 3.5 streams, `Machines.Pump_PressureBooster`, `Machines.ReverseVapourEnthalpy` and `MultiPort` with two streams of 2 and 0.5 kg/s; forward, then backward | flow rates, specific enthalpies and a trace substance by hand: balances where streams split or join, within 1e-6; saturated steam behind `ReverseVapourEnthalpy` in backward flow within 1e-5 |
| `TRANSFORMTest.Fluid.Machines.PressureBooster_Rise` | four `Machines.Pump_PressureBooster`, each with a resistance: a set pressure rise with a changing inlet pressure, a rise from an input that goes through zero, the same in a closed loop with a volume, and a set outlet pressure | flow rates by hand from pressure difference over resistance, at the start and the end within 1e-4 kg/s |
| `TRANSFORMTest.Fluid.FittingsAndResistances.HeatedResistance_Reversal` | a linear resistance on `PartialResistance_wHeat` with 20 kW generated and one with 12 kW taken away, partly through the heat port; the water flow goes from 0.5 through 0 to -0.5 kg/s; one with 0.3 W in a flow of 1e-5 to -1e-5 kg/s and the default `m_flow_small` of 1e-6 kg/s; one with a wall of 350 K connected through 100 W/K, water of 300 K from one side and of 370 K from the other | temperature of the leaving water and the enthalpy flow that the two boundaries receive (20 kW in both directions, 8 kW at 40 % of `m_flow_small`, none at rest) match the energy balance by hand within 1e-6 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.HeatedResistance_Wall` | two resistances on `PartialResistance_wHeat` whose flow stops and reverses; a wall of 320 K behind three times the heat capacity flow of 0.2 kg/s of water; a wall of 500 K behind 1000 W/K that boils 0.1 kg/s of water at 10 bar | temperature of the leaving water and of the heat port by hand within 1e-6 (315 K at full forward flow); boiling point or steam temperature at the heat port within 1e-4 and enthalpy of the leaving fluid within 3e-4 of the heat balance solved with CoolProp |

Not covered by a test: the branch of a tee in dividing flow with 67 to 99 % of the diameter, for which the sources differ (see above), the way the coefficient of a sudden change falls to zero between an area ratio of 0.6 and 1, for which no data are at hand, the turbulent shape factors, which come from a handbook table without a
second source (those of a circle sector are the same numbers as those of a triangle), two-phase or compressible flow, and the property state of the buoyancy fittings when the two ends are at different pressures.

## References

- Rennels, D. C. and Hudson, H. M. *Pipe Flow: A Practical and Comprehensive Guide*. Wiley, 2012 (bends and cones).
- Crane Co. *Flow of Fluids Through Valves, Fittings, and Pipe*. Technical Paper No. 410, 2009 (tees and wyes).
- Idelchik, I. E. *Handbook of Hydraulic Resistance: Coefficients of Local Resistance and of Friction*. AEC-tr-6630, U.S. Atomic Energy Commission, 1966, p. 139 (thin orifice). The third
  edition, 1994, diagram 4-14, has $(1 - a)^{0.375}$ in place of the square root: $K$ = 8.76 instead of 8.23 for an open share $a$ of 0.4.

![Left: the three minor losses against time; right: the two buoyancy flows](figure.svg)
