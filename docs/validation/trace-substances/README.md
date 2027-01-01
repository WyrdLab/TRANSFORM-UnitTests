# Trace substances in volumes, pipes, tanks and pumps

A trace substance (tritium, boron, a fission product) is carried by the fluid as a concentration $C$, an
amount per kg of fluid. This page covers how a volume that holds fluid follows it.

## Equations

A volume is perfectly mixed: fluid leaves with the concentration inside. The amount held is $m C$ and
its balance is $d(mC)/dt = \dot{mC}_b$, with $\dot{mC}_b$ everything that enters less what leaves,
sources and decay included. It is solved for the concentration:

$$m \frac{dC}{dt} + C \frac{dm}{dt} = \dot{mC}_b$$

A pipe does this in each of its volumes, the boiler drum, `Pressurizer` and `Pressurizer_withWall` in their liquid and their vapor; what evaporates or condenses
carries the concentration of the region it leaves. `Pressurizer_Simple` and `IdealCondenser` mix the substance evenly over liquid and vapor. When `traceDynamics` and
`massDynamics` are both `SteadyState`, and in a pump that holds no fluid (`V = 0`), nothing is stored and
$\dot{mC}_b = 0$. This balance is right only for a constant mass: with inflow $\dot m_1$ and outflow $\dot m_2$ it gives
$C = C_{in} \dot m_1 / \dot m_2$, while a volume that fills stays between $C_{start}$ and $C_{in}$. While the mass can change, the trace substance is therefore stored
also with `traceDynamics = SteadyState`. Solids with trace substances (`HMTransfer_1D`, `_2D`, `_3D`, `UnitVolume_wTraceMass`)
exchange them only by diffusion, not with a mass flow, so their steady balance is right alone. With `massDynamics = SteadyState` as much fluid leaves as enters, but $m$ still follows the
density; the balance is the same, written for the amount $m C$.

- **Start value:** `C_start` (`Cs_start` in pipes, `C_liquid_start` and `C_vapor_start` in `Pressurizer`) is the start value of the concentration. It is
  used also when no initial condition is fixed (`DynamicFreeInitial`, the default). Where the balance is
  written for an amount over a nominal value (volumes and pipes with `massDynamics = SteadyState`, fission products
  in the fuel, solids with trace substances) a tool can take this scaled amount as state, so it has the
  same start value. One exception: `DumpTank` with `massDynamics = SteadyState` and `DynamicFreeInitial` can start
  from a concentration of 0; set `traceDynamics = FixedInitial` there.
- **States:** with a dynamic trace balance the concentration is preferred as a state. Where the balance
  stores nothing (`traceDynamics` and `massDynamics = SteadyState`, and a pump with `massDynamics = SteadyState`) it has no
  derivative, so it is not asked for, and the tool takes the states of the parts that store the trace
  substances.
- **Accuracy:** the concentration has the nominal value `min(1, Medium.C_nominal)`, which the solver
  multiplies by its tolerance. A medium with small concentrations should set `C_nominal` to their size.
  `C_nominal` does not change the equations.

## Separators

`SimpleSeparator` and `TraceSeparator` take the share $\eta$ of a substance out of the fluid that passes with $\dot m$, so it goes on with $C (1 - s \eta)$. The second gives what it took to a carrier with the flow
$\dot m_c$, which leaves with $C_c + s\,\dot m \sum \eta_i C_i / \dot m_c$. Without carrier flow nothing can go over: $s = 1$ from the small flow $\dot m_s$ (`m_flow_small_carrier`) on, and below it

$$s = x^2 (3 - 2x), \qquad x = \frac{\dot m_c}{\dot m_s}, \qquad \frac{s}{\dot m_c} = \frac{x (3 - 2x)}{\dot m_s}$$

so that both fluids together always hold what came in. In `SimpleSeparator` $s = 1$.

The shares may depend on other variables. In the library example `ColdTrap_Test` each one is a smooth step around the trapping temperature of its substance, and a volume that takes `mC_flows_sep` as its source
`mC_gen` holds what was removed.

## Tests

A step of the concentration entering, through steady flow of 1 kg/s: one volume of mass $m$ and a pipe of
$n$ equal volumes have the exact answers

$$\frac{C}{C_{in}} = 1 - (1 - y_0) e^{-t/\tau}, \qquad \frac{C_n}{C_{in}} = 1 - (1 - y_0) e^{-t/\tau} \sum_{k=0}^{n-1} \frac{(t/\tau)^k}{k!}, \qquad \tau = \frac{m}{\dot m}$$

with $y_0 = C_{start}/C_{in}$. A volume that only fills holds what it had and what came in:
$m C = m_0 C_{start} + (m - m_0) C_{in}$. With a constant inflow $\dot m_1$ and outflow $\dot m_2$

$$\frac{C - C_{in}}{C_{start} - C_{in}} = \left(1 + \frac{(\dot m_1 - \dot m_2)\,t}{m_0}\right)^{-\dot m_1/(\dot m_1 - \dot m_2)}$$

| Test (`TRANSFORMTest.Fluid.TraceSubstances`) | What it checks | Limit |
| --- | --- | --- |
| `Trace_Step` | step to 1e-6 per kg: `SimpleVolume`, `MixingVolume`, `TeeJunctionVolume`, with the default dynamics | within 1e-5 of the exact answer, over $C_{in}$ |
| `Trace_Step_Pipe` | the same step: the last volume of a pipe of 5 | within 1e-5 of the exact answer, over $C_{in}$ |
| `Trace_Filling` | `ExpansionTank`, `ExpansionTank_1Port` and `DumpTank` that fill with water, `SimpleVolume` and a closed pipe that fill with air | within 1e-5 of the exact answer, over $C_{in}$ |
| `Trace_Filling_Deaerator` | a `Deaerator` that fills with steam | within 1e-5 of the exact answer, over $C_{in}$ |
| `Trace_SteadyMass` | `SimpleVolume` and a pipe with `massDynamics = SteadyState`, while the water warms up and gets lighter | what they hold, within 1e-4 of what they held plus what came in less what left |
| `Trace_SteadyBalance` | `SimpleVolume` and a pipe with steady balances, while the concentration entering ramps up | within 1e-6 of the one entering, over $C_{in}$ |
| `Trace_SteadyChangingMass` | `traceDynamics = SteadyState` with a changing mass: `SimpleVolume`, a pipe, the four base classes with a level and the three tanks, filled or emptied; at `ExpansionTank` the flow of one port reverses | within 1e-4 (relative) of the answer above, solved outside Modelica for the pipe |
| `Trace_SteadyStates` | a `SimpleVolume` with steady balances and a `Pump_Controlled` holding fluid with `massDynamics = SteadyState`, each after a volume that stores two trace substances, while the temperature entering swings 330 &plusmn; 20 K | at t = 0, the start pressure and the concentration of the storing volume, within 1e-6 (relative) |
| `Trace_SteadyStates_Pipe` | a pipe with steady balances before a volume that stores the trace substance, while the temperature and the concentration entering swing smoothly | at t = 0, the volume's start values, within 1e-6 (relative); the pipe within 1e-6 of the concentration entering, over $C_{in}$ |
| `Trace_FreeStart` | start values without a fixed initial condition where the balance is written for a scaled amount: xenon-135 after a shutdown and at constant power (`FissionProducts`, `PointKinetics_L1_powerBased`), closed walls (`HMTransfer_1D`, `HMTransfer_2D`, `HMTransfer_3D`) and lumped volumes with a constant source, and with `massDynamics = SteadyState` a pipe of air, `SimpleVolume` and vessels on the four base classes with a level (air or water) | at t = 0 and later, within 1e-6 of the exact answer, the pipe and the vessels within 2e-5 (relative) |
| `Trace_PumpNoVolume` | `Pump` with `V = 0`, while the concentration entering ramps up | within 1e-6 of the one entering, over $C_{in}$ |
| `Trace_PumpNoVolume_Joined` | a `Pump` with `V = 0` into a volume and a `Pump_wShaft` with `V = 0` into a pipe, while the concentration entering ramps up; the shaft pump takes up more of the substance through its port | within 1e-6 of the one entering plus what the port adds, over $C_{in}$ |
| `Separators_Fractions` | `SimpleSeparator` and `TraceSeparator`: water with three substances, 2 to 4 kg/s; the first takes a share $\eta$ of each, the second moves two of them to one substance of a stream of helium and lets 20 % of the water out at the side | $C (1 - \eta)$ in the water and $C_{He} + \dot m \sum \eta_i C_i/\dot m_{He}$ in the helium, by hand within 1e-6, at all times |
| `Separators_StoppedFlow` | the same two separators while the water stops for 0.3 s and starts again | the same equations by hand, and the amounts removed, within 1e-6 |
| `Separators_StoppedCarrier` | `TraceSeparator` while the helium stops for 0.3 s and starts again, with a constant quarter of `m_flow_small_carrier`, and with helium that never flows | the equations above by hand, and the amounts that left with water and helium, within 1e-6 |
| `Separators_ReversedFlow` | `SimpleSeparator` and `TraceSeparator` with a reversed flow of the fluid or of the carrier, joined by another flow | nothing is separated; temperature and concentration of the mixture by hand within 1e-6 |
| `ColdTrap_Balance` | the example `ColdTrap_Test`: helium with four substances cools from 300 to 29 K, and the separator removes 99, 98, 95 and 90 % of them below 120, 90, 65 and 40 K | concentrations before and after each step, and the amount in the collecting volume, the gas and the outflow together, by hand within 1e-4 |

In `TRANSFORMTest.Fluid.Volumes`, `Pressurizer_Trace` checks the three pressurizers: surge water and spray into a vessel with subcooled liquid, steam out of a
saturated one, and `Pressurizer_Simple` that fills or, with `SteadyStateInitial`, gives off as much as it takes in. The limit is 1e-4 (relative) of the mixing by
hand, and 1e-3 for the subcooled liquid and 2e-3 for the vapor that gives off steam, whose balances are integrated outside Modelica with IAPWS-IF97. `IdealCondenser_Trace` checks a condenser that fills and one with a drain that follows the steam
against the balance of a well-mixed vessel by hand, within 1e-4.

`TRANSFORMTest.Fluid.Volumes.BoilerDrum_TraceCondensation` ([page](../boiler-drum-trace/README.md)) checks
the drum, and `TRANSFORMTest.Fluid.Machines.Pump_Options_TracePort`
([page](../pump-options/README.md)) a pump that holds fluid.

![Left: concentration after a step, in one volume and at the end of a pipe. Right: concentration of a liquid tank and an air volume while they fill. The exact answers lie on the curves](figure.svg)
