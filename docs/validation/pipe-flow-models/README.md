# Pipe flow models: friction and static head between volumes

The flow models of `TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D` give the
pressure difference between two neighbouring volumes $i$ and $i+1$ of a pipe (`Fluid.Pipes`) as
friction plus static head:

$$p_i - p_{i+1} = \Delta p_{fric}(\dot m_i;\ \rho,\ \mu) + g\,\Delta z_i\,\rho$$

with $\Delta z_i$ the rise in height from volume $i$ to $i+1$ (`dheights`) and $\Delta p_{fric}$ the
model's friction correlation over the two half volumes. This page covers which density $\rho$ and
viscosity $\mu$ enter, set by the parameter `useUpstreamScheme` (Advanced tab) of
`SinglePhase_Developed_2Region_NumStable` (the pipes' default), `SinglePhase_ReynoldsRelation_NumStable`,
`SinglePhase_Turbulent_MSL`, `TwoPhase_Developed_2Region_NumStable` and
`TwoPhase_Developed_2Region_NumStable_alternate`.

## Upstream properties (`useUpstreamScheme = true`, the default)

Friction and static head use the density and viscosity of the volume the fluid comes from. Because
these switch when the flow reverses, the pressure difference jumps at zero flow by
$g\,\Delta z_i\,(\rho_i - \rho_{i+1})$ when the two volumes differ. The `_staticHead` functions of
the correlations join the two directions smoothly over a small flow band near zero.

## Mean properties (`useUpstreamScheme = false`)

Friction and static head use the mean of the two volumes, whatever the flow direction:

$$\bar\rho_i = \tfrac12(\rho_i + \rho_{i+1}), \qquad \bar\mu_i = \tfrac12(\mu_i + \mu_{i+1})$$

$$p_i - p_{i+1} = \Delta p_{fric}(\dot m_i;\ \bar\rho_i,\ \bar\mu_i) + g\,\Delta z_i\,\bar\rho_i$$

The pressure difference is then a smooth function of the flow through zero, with no switch and no
band; use it for natural circulation and for low or reversing flow with a static head. In both
two-phase models the mean is that of the mixture viscosities of the two volumes (below).
`allowFlowReversal` does not change the choice between the two settings.

A tool may begin its search for the start from simpler equations (`homotopy`), the same in both settings:

$$p_i - p_{i+1} = \frac{\Delta p_{nom}}{n}\,\frac{\dot m_i}{\dot m_{nom}} + g\,\Delta z_i\,\rho_{nom}$$

$\Delta p_{nom}$ is the friction loss of the pipe at `m_flow_nominal`, at least `dp_small`, and $n$ the number of flow
segments. Where only one steady flow fits the boundaries, the start does not depend on these equations. A boiling riser between two
pressures can have several; the simplified equations then decide which one the tool finds, and it may be a downward flow. With
`noHomotopyOnFirstTry` OpenModelica begins from the start values instead.
`HighRiser_Start` and `Pump_FourQuadrant_NaturalCirculation` start from the simplified equations in OpenModelica.

## Flow close to rest

With upstream properties, the functions `dp_MFLOW_staticHead` and `dp_DP_staticHead` replace the friction law near rest by a smooth curve: where the pressure drop is within $\Delta p_s$ of the static
heads of the two directions, or the flow within $\dot m_s$ of zero. $\Delta p_s$ is `dp_small` divided by the number of flow segments and $\dot m_s$ is `m_flow_small`. The curve has the values and slopes of the law at both
edges and passes through $\dot m = 0$ at the mean of the two static heads $\Delta p_0$; its slope there is one that the cubic polynomial between the edges has in between. Each half of it is made by `regFun3`
([Mathematical functions](../mathematical-functions/README.md)). In a level pipe with laminar flow and the same fluid at both ends the curve is the law of Hagen and Poiseuille:

$$\dot m = \frac{\pi D^4 \rho}{128\,\mu L}\,\Delta p$$

If the ends differ a little, it stays between the laminar laws of the two ends. Where the flow at the edges is turbulent, the curve follows neither the laminar nor the turbulent law in between; a
smaller `dp_small` or `m_flow_small` narrows the range.

## Two-phase friction

Both two-phase models use the homogeneous model: the friction of a single phase with the density and viscosity of the
mixture. For a quality $0 < x < 1$ the viscosity is that of `Functions.Utilities.homogeneousViscosity` (the form of McAdams, in Collier and Thome, *Convective Boiling and Condensation*, Chapter 2), and
`TwoPhase_Developed_2Region_NumStable_alternate` gives the same results as `TwoPhase_Developed_2Region_NumStable`:

$$\frac{1}{\rho} = \frac{x}{\rho_v} + \frac{1-x}{\rho_l}, \qquad \frac{1}{\mu} = \frac{x}{\mu_v} + \frac{1-x}{\mu_l}$$

The friction joins that of the liquid at $x = 0$ and of the steam at $x = 1$ without a step; its slope changes there, as that of the density does.
Outside the two-phase region the viscosity is that of the medium. For turbulent flow in a smooth
pipe (friction factor $\sim Re^{-1/4}$) it is the friction of the whole flow as liquid times the multiplier of the homogeneous model
(`TwoPhaseFrictionMultiplier`):

$$\phi^2 = \left(1 + x\,\frac{\rho_l - \rho_v}{\rho_v}\right)\left(1 + x\,\frac{\mu_l - \mu_v}{\mu_v}\right)^{-1/4}$$

The density is the one the model finds with its void fraction, which is the $\rho$ above without slip between the phases, the default.

![Friction of water at 70 bar against the quality, and the pressure drop of the test pipes](two-phase-friction.svg)

## Friction functions

`fRe2_Laminar_Local_Developed_MultipleShapes` gives $f \mathrm{Re}^2$ of laminar flow in sections of several shapes. $f \mathrm{Re}$ is constant:
64 for a circle; for a rectangle with the ratio $r$ of the short to the long side, and for an ellipse with the ratio $r$ of its axes,

$$f \mathrm{Re} = \frac{96}{(1+r)^2 \left(1 - \frac{192 r}{\pi^5} \sum_{n=1,3,...} \frac{\tanh(n \pi / 2r)}{n^5}\right)}, \qquad f \mathrm{Re} = 8 (1 + r^2) \left(\frac{\pi}{E(1 - r^2)}\right)^2$$

with the complete elliptic integral $E$ of the second kind; for an isosceles triangle a table over the angle between the equal sides.
`fRe2_Turbulent_Local_Developed_Serghides` is the explicit formula of Serghides for the friction factor of Colebrook.
In `LaminarAndQuadraticTurbulent_MSL` friction is quadratic above `Re_turbulent`, for the pressure drop from the flow and for the
flow from the pressure drop. The quadratic law starts later in smooth pipes, at the lowest Reynolds number from which on the loss rises
with the flow over the whole transition: 6238 at a relative roughness of 1e-6, and `Re_turbulent` = 4000 from 7.4e-5 on.
Its friction factor is that of an infinite Reynolds number; `LaminarTurbulent_MSLDetailed` follows the
Reynolds number, with the equation of Swamee and Jain for the pressure drop from the flow and that of Colebrook for the flow from the pressure drop.

## Rod bundles with wire spacers

`SinglePhase_WireWrappedRodBundle` is for the flow along the rods of a hexagonal bundle with a wire wound around each rod (Cheng and Todreas, form of 2018).
With $\psi = \log(Re/Re_l)/\log(Re_t/Re_l)$ between laminar ($Re_l = 320 \cdot 10^{P/D-1}$) and turbulent flow ($Re_t = 10^4 \cdot 10^{0.7(P/D-1)}$):

$$f = \frac{C_l}{Re}\ (Re \le Re_l), \qquad f = \frac{C_t}{Re^{0.18}}\ (Re \ge Re_t), \qquad f = \frac{C_l}{Re}(1-\psi)^{1/3}(1-\psi^7) + \frac{C_t}{Re^{0.18}}\psi^{1/3}$$

$C_l$ and $C_t$ of an interior, edge or corner channel come from the bare channel and the drag and the swirl of the wire. In a bundle all channels have the same pressure drop.
$\psi^{1/3}$ is computed as $\psi^2\,((1+10^{-4})/(\psi^2+10^{-4}))^{5/6}$, because its infinite slope at $Re_l$ stops solvers. In the tested bundle $f$ is at most 5 % lower for that close to $Re_l$, 1 % at 1.1 $Re_l$ and 0.1 % at 1.5 $Re_l$. With wide gaps and a short lead ($P/D$ = 1.4, lead of 8 diameters) it is up to 40 % lower close to $Re_l$ and 6 % at 1.1 $Re_l$.

## Loss coefficients (`Ks_ab`, `Ks_ba`)

Every flow segment $i$ can have a loss coefficient for each direction, zero by default. Its pressure drop
(`dps_K`) adds to friction and static head in the momentum balance:

$$\Delta p_{K,i} = \frac{K_{ab,i}}{4\rho_i A_i^2}\left(\dot m_i\sqrt{\dot m_i^2 + b_{ab,i}} + \dot m_i^2\right) + \frac{K_{ba,i}}{4\rho_{i+1} A_{i+1}^2}\left(\dot m_i\sqrt{\dot m_i^2 + b_{ba,i}} - \dot m_i^2\right)$$

$$b_{ab,i} = \frac{\rho_i A_i^2\,\Delta p_s}{|K_{ab,i}| + 0.01}, \qquad b_{ba,i} = \frac{\rho_{i+1} A_{i+1}^2\,\Delta p_s}{|K_{ba,i}| + 0.01}, \qquad \Delta p_s = 1\ \mathrm{Pa}$$

This is $K\dot m^2/(2\rho A^2)$ with the coefficient, density and area of the side the fluid comes from, made
smooth through zero flow. The smoothing adds at most $\Delta p_s/4$ = 0.25 Pa per segment, for any fluid, pipe
size and coefficients. With equal coefficients the loss is 41 % larger than the formula where the formula gives
0.5 Pa, 2 % at 12.5 Pa and 0.5 % at 50 Pa. It matters only where a few Pa drive the flow, such as slow natural
circulation of a gas.

The losses act at once, so a steady-state start includes them. Coefficients left at their default of zero drop
out of the equations.

When the loss of a segment is about 1000 times its friction or more, the simulation can stall with the default
`from_dp = true`; set `from_dp = false` in the flow model. When it stalls as the flow comes to rest or
turns around, as it can in a boiling pipe, choose the solver Esdirk45a in Dymola; in OpenModelica a tolerance of 1e-6 or less can help.

![The minor loss near zero flow, and MinorLoss_Law and MinorLoss_SteadyStart against their hand values in Dymola and OpenModelica](minor-loss.svg)

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORM.Fluid.Examples.NaturalCirculation` | a closed water loop (riser and downcomer of 10 volumes, mean properties, expansion tank) heated in the riser, then left to stagnate, then heated in the downcomer so the flow reverses, then left to stagnate again. Tracks the riser bottom pressure, the downcomer bottom temperature, the tank level and the loop flow | the loop flow passes through zero three times without a solver stop, in Dymola and OpenModelica, which agree (figure) |
| `TRANSFORMTest.Fluid.Pipes.HighRiser_Start` | six vertical water pipes of 100 m between 12 bar and 2 bar, then 13 bar, in each form of the flow equation of `SinglePhase_Developed_2Region_NumStable`; OpenModelica starts from the simplified equations | 1.979 kg/s at the start and 4.922 kg/s at the end by hand calculation with Colebrook, within 0.3 % |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_NaturalCirculation` | the same loop with 40 volumes per pipe and the mean-property setting given in the test itself. Tracks the loop flow, the riser top and downcomer bottom temperatures and the riser bottom pressure | runs to 1000 s through both stagnations and the reversal; loop flow 0.0230 kg/s with the riser heated (300 s), -0.0226 kg/s with the downcomer heated (700 s); Dymola and OpenModelica agree within a normalised RMS difference of 1.6e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_TwoPhaseForced` | `TwoPhase_Developed_2Region_NumStable` with mean properties in two heated vertical pipes (2 m, 1 cm, 10 and 20 volumes), water at 70 bar entering 19 K subcooled; the heat ramps to 15 kW, so the upper part boils, then the flow falls from 0.05 to 0.02 kg/s. Tracks the inlet pressure and outlet density of each pipe | pressure drop over the pipe 15.2 kPa subcooled (100 s), 5.9 kPa at the end; outlet density falls from 775 to 208 kg/m³ with boiling and to 79 kg/m³ at the low flow; the 10- and 20-volume pipes differ by at most 0.34 kPa and 1.0 kg/m³; Dymola and OpenModelica agree within 8e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_DynamicMomentum` | `SinglePhase_Developed_2Region_NumStable` with mean properties, dynamic momentum and `from_dp = false` (pressure difference computed from the flow) in two heated vertical pipes (2 m, 1 cm, 5 and 10 volumes), water at 5 bar entering at 300 K; the heat ramps to 5 kW, then the flow falls from 0.05 to 0.02 kg/s. Tracks the inlet pressure and the pressure of a middle volume of each pipe | pressure drop over the pipe 21.06 kPa cold (5 s), 20.90 kPa heated (45 s), 19.53 kPa at the low flow (100 s); the 5- and 10-volume pipes differ by at most 19 Pa; Dymola and OpenModelica agree within 6e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_SectionShapes` | $f \mathrm{Re}$ of a rectangle and an ellipse from 1:1 to 8:1 and of a triangle from 10 to 150 deg and with its default angle, 10 deg; `dp_DP` with `Re_turbulent` = 2300 in 10 m of a 50 mm pipe, forward and backward | rectangle 56.91 to 82.34 and ellipse 64 to 76.58 within 1e-4 of the exact values; triangle 49.90, 53.25, 52.99, 50.82 and 49.07 at 10, 52, 80, 122 and 150 deg within 3e-3 of finite elements; the pressure drops match the quadratic law from a Reynolds number of 3056 on within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_Serghides` | relative roughness of 0, 1e-4 and 1e-2, Reynolds number from 1e4 to 1e7 | within 1e-4 of Colebrook's equation solved by iteration |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_GivenFactor` | `SinglePhase_Developed_2Region_Simple` with a fluoride salt at 900 K in pipes of 20 mm that are 2.5 m long and rise by 1.2 m, the flow from 3 to -3 kg/s: the Blasius friction factor given as the input `fRe2`, with 2 and 7 volumes, and the default friction factor; the default at 0.15 to -0.15 kg/s (laminar) | pressure differences of 95.6 to -49.2 kPa and 109.9 to -63.4 kPa match friction plus static head by hand within 1e-3 for Reynolds numbers above 14,000, and 23.6 to 22.9 kPa in laminar flow within 1e-4; the reference takes one density for the whole pipe |
| `TRANSFORMTest.Fluid.ClosureRelations.VoidFraction_SlipRatio` | the void fraction that the two-phase flow models use, with water at 2 m/s and steam at 2 to 8 m/s and a mass flow quality of 0.02 to 0.32 | slip ratio and void fraction match the flow areas $\dot m_k/(\rho_k v_k)$ of the two phases by hand within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_TurbulentMSL` | the same two pipes with `SinglePhase_Turbulent_MSL`, mean properties and steady momentum (`from_dp = true`). Tracks the same pressures | pressure drop 20.56 kPa cold, 20.47 kPa heated, 19.43 kPa at the low flow; the 5- and 10-volume pipes differ by at most 20 Pa; Dymola and OpenModelica agree within 5e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_TwoPhaseAlternate` | `TwoPhase_Developed_2Region_NumStable_alternate` with mean properties in the pipes of `UpstreamScheme_TwoPhaseForced` at 10 bar, entering at 440 K (13 K subcooled). Tracks the inlet pressure and outlet density of each pipe | pressure drop 18.9 kPa subcooled (100 s), 16.5 kPa boiling (500 s), 7.3 kPa at the low flow (1000 s), outlet density 901, 41 and 14.8 kg/m³; the 10- and 20-volume pipes differ by at most 0.5 kPa at these times; regression-locked only |
| `TRANSFORMTest.Fluid.ClosureRelations.TwoPhaseFriction_Homogeneous` | the friction functions of `TwoPhase_Developed_2Region_NumStable_alternate` for a quality of 0 to 1, forward and reversed, pressure drop from flow and flow from pressure drop; the model in a pipe at 70 bar with boiling water in reversed flow and with superheated steam and mean properties, 1000 kg/(m²·s) in 12 mm | the functions match the equations written out outside Modelica within 1e-7; the pipes give 11.5 and 34.8 kPa per metre, within 1 % of the hand calculation with other water properties (CoolProp) |
| `TRANSFORMTest.Fluid.ClosureRelations.TwoPhaseFriction_StartOfBoiling` | `TwoPhase_Developed_2Region_NumStable` between two states with a given pressure drop: 1 bar, 500 Pa in 0.8 m of a 12 mm pipe from liquid to a quality of 0.02; 70 bar, reversed flow, mean properties, 2 kPa in 1.3 m of a 9 mm pipe from liquid to superheated steam | flow rate within 3e-4 and Reynolds number within 4e-3 of Colebrook's friction factor with the density and viscosity above and the water properties of CoolProp |
| `TRANSFORMTest.Fluid.Pipes.Friction_DefaultFlowModel` | `SinglePhase_Developed_2Region_NumStable` as the default of `GenericPipe_MultiTransferSurface`: water in horizontal pipes of 20 mm, 10 m and a roughness of 25 µm, Reynolds numbers 955 and 19,000 each way, 6,400 and 64,000 forward; 4 volumes, and 7 volumes with the pressure states inside | within 0.1 % of Hagen-Poiseuille and of Colebrook's equation by hand |
| `TRANSFORMTest.Fluid.Pipes.MinorLoss_Law` | water pipes at 3 kg/s each way: four whose coefficients add up to 20 (a to b) and 50 (b to a), on every segment, on one segment of 4 parallel pipes, with a two-phase flow model, and in `GenericPipe`; one that widens and fills with hot water after the reversal; and 1 mm channels with 1e-4 kg/s each | the minor loss is within 0.1 % of $\sum K\,\dot m^2/(2\rho A^2)$ in both directions, within 5 Pa in the widening pipe and within 1.5 Pa in the channels (the smoothing may add 1.25 Pa in both) |
| `TRANSFORMTest.Fluid.Pipes.MinorLoss_SteadyStart` | two water pipes with coefficients 50 and 80 on each of 11 segments between two pressures, with steady and dynamic momentum, started in steady state; then the pressures swap and the flow reverses | flow at the start and after the reversal within 0.3 % of a hand calculation with the Colebrook friction factor |
| `TRANSFORMTest.Fluid.Pipes.MinorLoss_Rest` | two wide pipes (0.3 m), one with air and one with water, with coefficients 2 and 5 on every segment; the flow goes forward, reverses and comes to rest | the solvers reach the end, where the flow is zero; the minor loss exceeds the hand formula by at most the 1.25 Pa the smoothing may add |
| `TRANSFORMTest.Fluid.Pipes.Boiling_FlowThroughRest` | a vertical boiling tube (water at 70 bar, 8 m of 10 mm, 5 volumes, 27 kW/m²) with `TwoPhase_Developed_2Region_NumStable`, whose flow falls from 1000 kg/(m²·s) upward through zero to 500 kg/(m²·s) downward, with Esdirk45a in Dymola and a tolerance of 1e-6. Tracks the enthalpy taken up at both ends, flow and wall temperature in the middle and the pressure at the bottom | the solvers pass zero flow; in steady flow the water takes up $\dot Q/\dot m - gL$ upward (86.32 kJ/kg) and $\dot Q/\dot m + gL$ downward (172.88 kJ/kg), within 0.04 kJ/kg; otherwise regression-locked |
| `TRANSFORMTest.Fluid.Pipes.Condensing_BoilingLine` | a cooled vertical tube (steam at 70 bar and 700 K, 8 m of 10 mm, 10 volumes, 300 kg/(m²·s), up to 200 kW/m²) with `TwoPhase_Developed_2Region_NumStable`, `useUpstreamScheme = false` and the medium `StandardWater(smoothModel=true)`, at a tolerance of 1e-4. The volumes pass from steam to the mixture and to water. Tracks the enthalpy given up, the flow at both ends, two wall temperatures and the pressure drop | the run passes the boiling line; at the end the steam has given up $\dot Q/\dot m + gL$ (2133.41 kJ/kg) within 0.05 kJ/kg, as much flows out as in, and the wall is $q/\alpha$ = 100 K colder than the fluid (CoolProp) within 0.1 K |
| `TRANSFORMTest.Fluid.Pipes.Boiling_BoilingLine_R134a` | the same tube, 4 m long and heated with up to 15 kW/m², with R134a of 8 bar that enters at 290 K and the medium `R134a_ph`. The volumes pass from liquid to the mixture. Tracks the same values | the run passes the boiling line at 1e-4 without events. In steady flow the enthalpy taken up is $\dot Q/\dot m - gL$ (79.961 kJ/kg) within 0.005 kJ/kg, as much flows out as in, and the wall is $q/\alpha$ = 7.5 K warmer than the saturation temperature of CoolProp within 0.05 K |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_StaticHead` | the functions with static head of `LaminarAndQuadraticTurbulent_MSL` (water in a rough pipe that rises by 3 m, laminar oil that falls by 2 m) and `LaminarTurbulent_ReynoldsRelation` (Blasius friction and a form loss); other density and viscosity at each end; pressure drop from the flow and flow from the pressure drop, forward and backward; the derivative of `Re_of_fLDplusK_Re2`, at rest too | the laws of Hagen-Poiseuille, of fully rough pipes and of Blasius plus the weight of the fluid that enters, by hand, within 1e-6; the derivatives within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_LaminarNearRest` | the functions with static head of four friction laws (`LaminarTurbulent_MSLDetailed` for one and two phases, `LaminarAndQuadraticTurbulent_MSL`, `LaminarTurbulent_ReynoldsRelation`) inside the smooth range, in level pipes whose ends differ by up to 1 % in viscosity: flow of a liquid at 2 to 18 % of `dp_small`, also where the edges pass the end of laminar flow, pressure drop of a gas at -90 to 90 % of `m_flow_small`, and both with ends that are equal up to rounding | the law of Hagen and Poiseuille at the edges, with the start of the transition for `LaminarAndQuadraticTurbulent_MSL`, and cubic polynomials between them, by hand, within 1e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_QuadraticSmoothPipe` | `LaminarAndQuadraticTurbulent_MSL` at a relative roughness of 1e-6 and 1e-3: loss from the flow and flow from the loss for Reynolds numbers from 1000 to 8000 | the laws of Hagen and Poiseuille and of fully rough pipes, and the lowest cubic polynomial between them that rises everywhere, outside Modelica, within 1e-6; the loss never falls |
| `TRANSFORMTest.Fluid.Pipes.UpwardFlow_WarmBelow` | 0.05 kg/s of water up a pipe of 8 m with 6 volumes and `continuousFlowReversal`, the inlet temperature swinging by 5 K, so that the lighter water is below half of the time | the simulation finishes; pressure drop and temperatures match six stirred volumes solved outside Modelica, within 2 Pa and 0.03 K from 100 s on |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_WarmBelow` | `Friction_ColdAndWarmEnd` with the warm water below, from 0.4 kg/s up to 0.35 kg/s down | as there; the pressure drop falls by the difference of the two heads, 1.3 kPa, within `m_flow_small` at rest |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_FlowFromPressure` | the same pipe with `from_dp = true`, the cold water below: the pressure drop falls from 45 to 33 kPa; the five flow models | flow up and down by hand with the friction factor of Colebrook, within 2e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_ColdAndWarmEnd` | a pipe that rises by 4 m from water at 20 °C to water at 90 °C, the flow from 0.2 kg/s up to 0.16 kg/s down: the five flow models with upstream properties and `continuousFlowReversal`, and `SinglePhase_Developed_2Region_Simple` | friction and static head of the water that flows, by hand with properties of IAPWS-IF97: within 1e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_JoinedLaws` | flow from the pressure drop in `LaminarTurbulent_MSLDetailed` across the end of the transition, both ways; Serghides' formula where its three estimates agree | no step, and the cubic transition and Colebrook's equation solved outside Modelica: within 1e-6 (with 0.27 for 1/3.7 as the function has it, which changes the Reynolds number by 1e-4); the friction factor within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.Friction_WireWrappedRodBundle` | friction factor of an interior, an edge and a corner channel and of a bundle of 61 rods (EBR-II, assembly XX09) at Reynolds numbers of 100 to 100 000, the pressure drop of the bundle with sodium in all three regimes, and the friction factor of a bundle of bare rods with a pitch of 1.05 diameters | matches the equations written out outside Modelica within 1e-5; the subchannel module of MOOSE gives the same laminar factors (0.8511, 0.9949 and 0.9596 at a Reynolds number of 100) |

The `MinorLoss`, `Friction` and `TwoPhaseFriction` tests, `VoidFraction_SlipRatio` and the steady parts of `Boiling_FlowThroughRest`, `Condensing_BoilingLine` and `Boiling_BoilingLine_R134a` have an outside reference or a hand calculation; `NaturalCirculation` and the `UpstreamScheme` tests are regression-locked: no outside reference. The mean-property setting of
`SinglePhase_ReynoldsRelation_NumStable` is checked against Hagen-Poiseuille and Blasius flow by
`TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_Pipe` ([Reynolds relation friction](../reynolds-relation/README.md)).
Reversing two-phase flow is covered by `Boiling_FlowThroughRest` only, and its pressure drop is regression-locked there: no outside reference.

![Loop mass flow of NaturalCirculation with mean properties, Dymola and OpenModelica](figure.svg)
