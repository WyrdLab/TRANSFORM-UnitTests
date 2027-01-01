# Volumes and tanks: energy balance, start and separation

The lumped volumes of `Fluid.Volumes`: the volumes built on `BaseClasses.PartialVolume` (`SimpleVolume`,
`MixingVolume`, `MoistureSeparator`, `Separator`, the tees `TeeJunctionVolume` and `TeeJunctionVolumeLoss` and others), the tanks with a free surface (`ExpansionTank`,
`ExpansionTank_1Port`, `DumpTank`), `Condenserold`, `Deaeratorold`, and the start values and summaries of `BoilerDrum` and `Deaerator`. The energy balance with a steady option also covers the pipes, the vessels
with a level and the pumps that hold fluid; the vapor space covers `Deaerator`, `Condenser` and `Condenser2`.

## Energy balance

For a volume $V$ with the mass $m$ and the internal energy $U = m u$:

$$\frac{dm}{dt} = \sum \dot m_i, \qquad \frac{dU}{dt} = \sum \dot m_i h_i + \dot Q - p \frac{dV}{dt}$$

The last term is the work the fluid does when its volume changes. In a tank, $V = V_0 + A\,L$ follows from the level $L$
and $p$ is the pressure at the surface; in the other volumes $V$ is given and $p$ is the pressure in the volume. With
$H = U + pV$ the balance of a tank is

$$m \frac{dh}{dt} = \sum \dot m_i (h_i - h) + \dot Q + V \frac{dp}{dt}$$

so at constant surface pressure the enthalpy changes only with the heat and with the enthalpy of the inflow. A closed
volume without heat follows $p\,dV = -dU$, a change of state at constant entropy.

A gas space above a tank has the volume $V_{vessel} - V$ and exchanges the opposite work, so the energy of liquid and gas
together changes only with the flows and the heat. The internal energy of a medium with `singleState = true` does not follow the pressure. The work term is then
$\rho (h - u)\,dV/dt$, which is zero where $h = u$, so that liquid which enters at the temperature of the vessel does not change it. For such a liquid below
a gas, the energy of both changes by the part of the flow work $p\,dV$ that the medium does not contain.

`ExpansionTank` and `ExpansionTank_1Port` with `massDynamics = SteadyState` are an exception: they hold the level $L$ and the temperature at the start
values, so $p + \rho g L$ is the pressure at the ports, and do not balance what flows in and out. Every other volume, tank and pipe stores energy unless `energyDynamics` and `massDynamics` are both `SteadyState`; then

$$0 = \sum \dot m_i h_i + \dot Q$$

This balance is right only when $\sum \dot m_i = 0$. Otherwise the energy of the fluid that stays is missing, and the temperature depends on the
zero of enthalpy of the medium. A volume whose mass can change therefore also stores energy with `energyDynamics = SteadyState`, which only leaves
the start temperature free: a steady temperature, $0 = \sum \dot m_i (h_i - h) + \dot Q$, would need an inflow at all times,
with heat it has no limit when the inflow goes to zero, and it leaves out the work of compressing what the volume holds. In `DumpTank`, with `massDynamics = SteadyState` the flows balance and the level follows
from the pressure at the outlet, so the mass can change without a flow. The balance of $h$ above holds there too and does not depend on the zero of enthalpy;
a balance of $U$ would.

Species: $m_{X} = m X$, $dm_X/dt = \sum \dot m_i X_i$, for every tank and any number of species.

The balance of the species is steady only together with the balance of the mass; where `substanceDynamics` can be set alone, in the base class
`PartialTwoVolume_wlevel`, a volume whose mass can change stores the species also with `SteadyState`. The balance of the trace substances
is steady when `traceDynamics` and `massDynamics` are both `SteadyState`, see [trace substances](../trace-substances/README.md).

The two expansion tanks with `massDynamics = SteadyState` hold content besides level and temperature. With one port $X$ and, with `traceDynamics = SteadyState`, $C$ keep their start values. With two ports

$$C = \frac{\sum_{in} \dot m_i C_i + (\dot m - \dot m_{in})\, C_{start}}{\dot m} + \frac{\dot n}{\max(\dot m, \dot m_{out})}, \qquad \dot m = \max(\dot m_{in}, \dot m_{small})$$

with $\dot n$ from `mC_gen` and the trace mass port, and $X$ alike without $\dot n$. With equal flows this is the steady balance. With unequal flows the mass that
the tank takes up or adds has the content of the tank, so a loop of uniform concentration stays uniform while its fluid expands and contracts. Without inflow the tank has its start content.

A tank stops the run when it is empty, $V < 0$, and `Thermocline` when one of its two zones is, with a margin for rounding of 1e-6 m of level or 1e-6 of
the volume. `MoistureSeparator` of the height $h$ with the state at mid-height has $p + \rho g h/2$ at `port_a` and $p - \rho g h/2$ at `port_b`.

## Vapor above the liquid

`Deaerator`, `Condenser` and `Condenser2` have one saturated state with the quality $x$. The volume of the liquid is

$$V_l = (1 - x) m / \rho_l$$

By default the vapor above it holds nothing: $m = V_l \rho$ and $U = m u$, so the content is saturated liquid, $\rho = \rho_l$. At a given pressure the
liquid then follows the flows. With water in at $\dot m_w$, $h_w$ and as much steam of $h_s$ as heats it to saturation

$$\dot m_s = \dot m_w \frac{u_l - h_w}{h_s - u_l}, \qquad \rho_l \frac{dV_l}{dt} = \dot m_w + \dot m_s$$

With `use_VaporMass = true` the state
fills the vessel, $m = V \rho$, or in terms of the two phases

$$m = V_l \rho_l + (V - V_l) \rho_v, \qquad U = V_l \rho_l u_l + (V - V_l) \rho_v u_v$$

$V$ is the volume of the vessel, in the condensers less that of the tubes, which are taken as above the liquid. In a steady state the flows and the
heat fix the pressure, so it is the same with both.

`IdealCondenser` holds saturated liquid and saturated vapor at a given pressure $p$ in a fixed volume $V$. With the enthalpies $h_l$ and $h_v$ of both, $h_{in}$ of the steam and the flow $\dot m_{out}$ of the drain:

$$U = V_l \rho_l h_l + (V - V_l) \rho_v h_v - p V, \qquad \frac{dV_l}{dt} = \frac{\dot m_{in} - \dot m_{out}}{\rho_l - \rho_v}, \qquad Q = \frac{dU}{dt} - \dot m_{in} h_{in} + \dot m_{out} h_l$$

The enthalpy of the steam enters $Q$ at once and does not change the energy that is stored. The coolant of `Condenser2` and `Condenserold` has the
composition that flows in.

The tubes of these two have one temperature $T_w$ in the middle of their wall. Between it and the coolant lie half the wall and the film, with the conductance $UA$. The distance to the wall temperature falls along the tubes
from $T_w - T_{in}$ to $r (T_w - T_{in})$. The log mean equation then has a solution in closed form:

$$NTU = \frac{UA}{|\dot m| c_p}, \qquad r = \max\left(e^{-NTU}, \frac{T_w - T_{sat}}{T_w - T_{in}}\right), \qquad \Delta h = c_p (T_w - T_{in}) \left(1 - r + (NTU + \ln r) \, r\right), \qquad Q = |\dot m| \Delta h$$

$c_p$ is that at the mean of inlet and outlet temperature. Without boiling $r = e^{-NTU}$ and the last term is zero. If the coolant reaches its boiling point $T_{sat}$, it needs $-\ln r$ transfer units to get there and boils at the distance
$T_w - T_{sat}$ on the rest. $\Delta h$ ends at the enthalpy at $T_w$. The equations hold for both directions of the flow and give $Q = 0$ without flow.

## Vessels with built-in dimensions

`Deaeratorold` is a cylinder with the radius $r$ and the length $L$. Its state always fills the whole vessel, $V = \pi r^2 L$. The level $l$ counts from the centerline and the pressure at the drain is that at the bottom, lying and standing

$$V_l = L \left( r^2 \arccos\frac{-l}{r} + l \sqrt{r^2 - l^2} \right), \quad p_{drain} = p + \rho_l g (l + r), \qquad V_l = \pi r^2 \left(l + \frac{L}{2}\right), \quad p_{drain} = p + \rho_l g \left(l + \frac{L}{2}\right)$$


`Condenserold` is a cylinder above a hotwell of the volume $V_h$ and the area $A_h$. Its state too always fills the whole vessel, $V = V_h + \pi D^2 L/4$, with the balances of mass and energy above. Below the top of the hotwell the level is
$l = (V_l - V_h)/A_h$, negative. Above it, in a standing shell $l = 4 (V_l - V_h)/(\pi D^2)$, and in a lying one with the radius $r = D/2$

$$V_l = V_h + L \left( r^2 \arccos\frac{r - l}{r} - (r - l)\sqrt{2 r l - l^2} \right), \qquad p_{drain} = p + \rho_l g \left(l + \frac{V_h}{A_h}\right)$$

The coolant stores nothing. It has the logarithmic mean temperature difference $\Delta T_{lm}$ to the mean temperature $T_w$ of the tube wall. With half the resistance of the wall $R_w$ on each side

$$Q_c = \frac{\Delta T_{lm}}{R_w/2 + 1/(\alpha_i A_i)} = \dot m_c (h_{out} - h_{in}), \qquad C_w \frac{dT_w}{dt} = \frac{T - T_w}{R_w/2 + 1/(\alpha_o A_o)} - Q_c$$

$\alpha_o$ is given; $\alpha_i$ is that of turbulent flow in a smooth pipe (VDI Heat Atlas) at the mean of the temperatures of the coolant and the inner surface.

## Start

- `Deaerator`, `Condenser` and `Condenser2` start their mass and energy at saturation at `p_start` with the liquid at `level_start`, also when the
  dynamics leave the start free.
- `use_T_start = true` starts from a temperature, `false` from an enthalpy. A medium whose states are pressure and
  enthalpy always starts from `h_start`, which is calculated from `T_start` unless it is given.
- The three tanks start with the level, temperature and composition given, whichever variables the tool takes as states.
- The tubes of `Condenser` and `Condenser2` start at `T_start_wall`.
- `BoilerDrum` starts with saturated liquid below and saturated vapor above the level, unless a liquid temperature below or a vapor
  temperature above the boiling point or the enthalpies are given. This holds for a free start too.

## Tank with ports at heights

`Tank` has the balances of the other tanks, with the volume of its shape (see [vessel shapes](../vessel-shapes/README.md)). A port at the height $z$ above the bottom has the pressure

$$p = p_s + \rho g \max(L - z, 0) - \Delta p_o$$

With `use_openings = true`, liquid that leaves with the velocity $v$ in the full opening loses $\Delta p_o = \tfrac{\rho}{2} v^2 (1/c^2 - 1)$, where $c$ is the share of the opening below the level, a segment of a circle. This is the velocity head in the covered part less that in the full opening. Liquid that flows in has no such loss. Without this option $\Delta p_o = 0$, and the run stops when liquid leaves through a port above the level.

## Separators

The flow at `port_Liquid` is the fraction `eta_sep` of the liquid in all that flows in. With the quality $x_i$ of each inflow at the pressure of the volume:

$$\dot m_{liquid} = \eta_{sep} \sum (1 - x_i) \max(\dot m_i, 0)$$

`MoistureSeparator` uses the quality of the volume, which is that of the inflow in a steady state, as the steam it sends out is dried. `Separator` with `portMixed = true` counts for `port_a` and for
`port_b` only the net inflow of all their connections, with the mean quality of what flows in.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.Tanks_SurfaceWork` | temperature and level of the three tanks, filled and emptied at constant pressure while heated: water at 100 bar, an ideal gas at 5 bar, a liquid with `singleState = true`; a table liquid with `enthalpyOfT = false` that fills the tanks and a growing `SimpleVolume` at 300 bar, and a `DumpTank` with `massDynamics = SteadyState` whose surface pressure rises to 300 bar | the balance above, solved outside Modelica: within 1e-5, for water within 4 mK; the table liquid stays at its 320 K within 0.01 K |
| `TRANSFORMTest.Fluid.Volumes.GasVolume_Compression` | air above water in a closed vessel, water flows in and out; wet steam expanded and compressed; a liquid with `singleState = true` drawn in and pushed out | temperature, pressure and energy within 1e-5; steam within 2e-4 |
| `TRANSFORMTest.Fluid.Volumes.Tank_PortHeights` | `Tank` of 1 x 5 m that is heated with 50 kW, gets 2 kg/s above its level and loses 0.5 kg/s below it; the level passes a port at 1.5 m | level, temperature and concentration of the balances solved outside Modelica, within 1e-4 and 0.01 K; pressure at three ports by hand within 5 Pa |
| `TRANSFORMTest.Fluid.Volumes.Tank_RaisedOutlet` | three `Tank`s of 2 m diameter with an opening 1 m above the bottom: 0.4 m wide drained by gravity, 0.1 m wide drained to a lower pressure, 0.4 m wide fed from a higher pressure; the pressure at a dry opening without flow while the gas pressure rises | levels within 0.1 mm, outflow and covered share within 0.5 %, against the balance with the equations above solved outside Modelica |
| `TRANSFORMTest.Fluid.Volumes.Tank_OutletPipe` | `Tank` of water that drains through a pipe of 10 m that falls 1 m, until the level reaches the opening 1 m above the bottom; head against Darcy friction (Colebrook) and the loss in the covered part of the opening | level within 1 mm, outflow within 1 % |
| `TRANSFORMTest.Fluid.Volumes.Tank_ClosedGasSteadyStart` | `Tank` with closed gas and a steady start: a lying cylinder with a heat port, and an upright one whose outlet is only partly below the level; after 20 s more liquid flows in | level, gas pressure and temperature, by the balances solved outside Modelica, within 1e-6 |
| `TRANSFORMTest.Fluid.Volumes.Tank_ClosedGas` | `Tank` with `use_closedGas = true`, whose gas follows $p V^n$ = constant: a cylinder fed from 200 bar through a resistance until 0.4 % of it is left for the gas ($n$ = 1), a sphere of water at 30 bar that takes in and gives off 5 kg/s ($n$ = 1.4), a cylinder that drains into 1 bar while the pressure of its gas falls; and a tank with `use_closedGas = false` below a gas volume with its own start pressure | level and gas pressure within 1e-5, in the sphere 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.Tank_Content` | `Tank` of water with internal heat under a pressure that rises from 1 to 101 bar (IAPWS-IF97), of humid air that is filled with moister air, and with a trace substance from a source, the port and a flow | temperature within 0.05 K, the rest within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.DumpTank_SteadyBalances` | steady energy balance: water heated while the tank fills, molten salt whose inflow changes from the top to the bottom; steady mass balance at a rising pressure and level; both steady | the balance above, solved outside Modelica: within 1e-4, enthalpy within 5e-4 |
| `TRANSFORMTest.Fluid.Volumes.Volumes_SteadyEnergy` | `energyDynamics = SteadyState` with a dynamic mass balance: heated water, air that fills and then empties a volume, a pipe of air with two volumes, heated air in a vessel on `PartialVolume_wlevel`; `substanceDynamics = SteadyState` in `PartialTwoVolume_wlevel`, filled with moister air | the balances above, solved outside Modelica: temperatures and mass fraction within 1e-4, pressure of the water within 2e-3 |
| `TRANSFORMTest.Fluid.Volumes.Volumes_SteadyBehindDynamic` | a volume and a heated pipe with steady mass and energy balances behind a volume that stores both; the water at the inlet becomes 20 K warmer | temperatures within 0.05 K of the balance of the first volume, integrated outside Modelica with CoolProp, and of the heat per kilogram in the pipe |
| `TRANSFORMTest.Fluid.Volumes.Volumes_SteadyReversal` | components with steady balances beside a volume that stores: a volume in front of it while the flow reverses twice, a volume that stores a trace substance in air, a heated pipe joined directly to it, a tank behind it | temperatures within 0.05 K and concentrations within 0.002 of the balances integrated outside Modelica with CoolProp |
| `TRANSFORMTest.Fluid.Volumes.Junctions_SteadyReversal` | tees with a closed side port and a moisture separator with wet steam, all with steady balances, while the flow reverses four times | temperature of the tees within 0.05 K, water content and trace substance within 1e-4 of what flows in; separated liquid within 1e-3 of its mass and energy balance with the steam properties of CoolProp |
| `TRANSFORMTest.Fluid.Volumes.Vessels_VaporMass` | pressure and level of a deaerator without and with `use_VaporMass`, the first with default dynamics, and of a condenser with it; steam flows in, liquid is drained | the balances above, solved outside Modelica: within 1e-3 |
| `TRANSFORMTest.Fluid.Volumes.Vessels_TubeVolume` | mass, pressure and vapor volume of a deaerator with `use_VaporMass` and tubes inside while liquid is drained, vapor volume and level of three boiler drums with the same tubes while liquid is fed | the room of the vessel less that of the tubes by hand and the balances above, solved outside Modelica: within 1e-4; the drums, one with free start values and one with a vessel shape written by a user, at the start |
| `TRANSFORMTest.Fluid.Volumes.Tanks_Species` | the three tanks of humid air filled with air of another composition; a `DumpTank` with `massDynamics = SteadyState` | within 1e-5 |
| `TRANSFORMTest.Fluid.Volumes.Tanks_SteadyAndSpeciesStart` | an `ExpansionTank` with `massDynamics = SteadyState` in a closed loop with one heated volume; the three tanks of humid air with a free start, 3, 4 and 5 g/kg of water, filled with air of 9 g/kg | pressure of the volume from the static head of the tank and the resistance within 2e-4; composition by mixing within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.Tanks_SteadyContent` | mass fractions and trace substances of `ExpansionTank` and `ExpansionTank_1Port` with `massDynamics = SteadyState`: a volume that takes in gas from a tank with one port, a flow out of such a tank, a flow through that stops and starts, one that reverses, no flow | concentration of the volume by mixing within 1e-5; the others by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Volumes.Tanks_SteadyUnequalFlows` | `ExpansionTank` with `massDynamics = SteadyState` in a closed loop of water that is warmed and cooled twice by 30 K; three tanks with a larger outflow or inflow, a source and humid air | concentration of the loop within 1e-5, its amount after each swing within 1e-4; concentrations and water by hand within 1e-6, temperature within 0.02 K |
| `TRANSFORMTest.Fluid.Volumes.Vessels_GivenPressure` | a standing and a lying `Deaerator`, a `Condenser` and a `Condenser2`, joined directly to a boundary that holds the pressure; cold water flows in | levels and steam flow by the equations above with IAPWS-IF97, outside Modelica, levels within 5e-4, steam flow within 1e-3; `Condenser` is regression-locked only |
| `TRANSFORMTest.Fluid.Volumes.Condenser_WallStartAndCoolant` | `Condenser` cooled by water and `Condenser2` by moist air that is not of the default composition | start of the tubes as given; heat flow rate to the air within 2 % and temperature of the leaving air within 0.5 K of a balance of steam, tubes and air outside Modelica with the Nusselt number of Gnielinski; pressure is regression-locked only |
| `TRANSFORMTest.Fluid.Volumes.MoistureSeparator_Head` | a `MoistureSeparator` 6 m high that fills with wet steam | pressures at the ports by the static head of what it holds, with the mass integrated outside Modelica with IAPWS-IF97, within 1e-3 |
| `TRANSFORMTest.Fluid.Volumes.Volume_EnthalpyStart` | start of two volumes, a pipe and the two regions of a vessel with a level from an enthalpy, and of one volume from a temperature | within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_VaporStart` | mass of vapor and liquid at the default start | within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_FreeStart` | mass of vapor and liquid of two drums with the default free start: at the boiling point, and with water of 540 K below steam of 620 K at 80 bar | region volumes times IAPWS-IF97 densities outside Modelica, within 2e-4 |
| `TRANSFORMTest.Fluid.Volumes.Vessels_FreeStart` | `Condenser` (liquid only and with `use_VaporMass`), `Condenser2` and `Deaerator` (with `use_VaporMass`) with the default free start, 1 kg/s of steam in and 0.5 kg/s of liquid out | balances of mass and internal energy of saturated water with IAPWS-IF97 outside Modelica: pressure within 2e-3, mass within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.Separators_TwoInflows` | `Separator`, `Separator_2phaseOnly`, `MoistureSeparator` with inflow on two sides and with an outlet on the inlet side | within 2e-4 |
| `TRANSFORMTest.Fluid.Volumes.Separators_Efficiency` | the three separators with 100 kg/s of steam whose quality rises from 0.7 to 0.9, and `Separator` with `portMixed = true` and 20 kg/s that flow out again at the inlet side | 95 % of the liquid that flows in, by hand, within 3e-4 at the end |
| `TRANSFORMTest.Fluid.Volumes.Deaerator_Summary` | wall temperature and heat loss in `summary` | within 1e-5 |
| `TRANSFORMTest.Fluid.Volumes.IdealCondenser_Filling` | `IdealCondenser` at 0.2 bar: with 12 kg/s of saturated steam and a drain of 7 kg/s it fills; with `set_m_flow = true` the drain follows wet steam that falls from 12 to 6 kg/s; superheated steam that gets hotter (2.7 to 3.1 MJ/kg) enters a vapor space of 480 m³ | liquid volume, heat flow rate, mass, internal energy and enthalpy flow of the drain by the balances of mass and energy, by hand with IAPWS-IF97, within 1e-5, internal energy within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.IdealCondenser_FreeStart` | `IdealCondenser` with a free start: at 34 bar behind a steam volume, and at 0.2 bar with the default start | liquid volume and mass from the given start value, saturated water and steam of IAPWS-IF97, within 1e-5 |
| `TRANSFORMTest.Fluid.Volumes.Condenserold_LevelAndHeat` | `Condenserold` with a steam flow and a coolant temperature that change: a lying shell that loses water above its hotwell, and a standing one whose hotwell fills, with the coolant in the other direction | the balances above, solved outside Modelica with IAPWS properties: pressure within 1e-3, level within 1 mm, heat flow rate and temperature rise of the coolant within 2.1e-3 at the start and 7e-4 later. In OpenModelica the mass of the lying shell is 1.6 kg of 1177 kg off the balance after 1000 s: pressure and enthalpy are the states, and the derivative of the density of wet steam with the pressure is 0.09 % off the density itself at 24 kPa |
| `TRANSFORMTest.Fluid.Volumes.Condenserold_HotwellFills` | two lying `Condenserold` that fill with cold water and steam, from 0.1 m below and from the top of the hotwell | mass and energy of saturated water and steam, outside Modelica with IAPWS-IF97: pressure within 1e-3, level within 1 mm at the end |
| `TRANSFORMTest.Fluid.Volumes.Condensers_CoolantFlow` | a `Condenser2` whose coolant goes from 10 kg/s through zero to 12 kg/s the other way, a `Condenserold` whose coolant stops, and a `Condenser2` with 0.5 kg/s of coolant that becomes warmer than the shell | balances of shell and tube wall, coolant heated along the tube with the enthalpy of water and the laminar heat transfer coefficient of the VDI Heat Atlas, outside Modelica with IAPWS-IF97: pressure within 1e-3, temperature of the coolant at its outlet within 0.1 K |
| `TRANSFORMTest.Fluid.Volumes.Condensers_CoolantBoiling` | coolant of 1.05 bar in tubes hotter than its boiling point: a `Condenser2` with short tubes whose coolant leaves at 368 K, a `Condenserold` whose coolant boils and stops, and a `Condenser2` whose coolant starts to boil | the same, with boiling at a constant temperature after the liquid part: pressure within 1e-3, outlet temperature within 0.05 K, heat flow rate within 2e-3 |
| `TRANSFORMTest.Fluid.Volumes.Condensers_BoilingPoint` | coolant of 1.05 bar: a `Condenser2` and a `Condenserold` with little coolant whose tubes pass slowly through its boiling point, and a `Condenser2` with coolant that flows in wet at a pressure that goes up and down | the same: pressure within 1e-3, heat flow rate within 1e-2 before and after the boiling point, with wet coolant within 5e-3 |
| `TRANSFORMTest.Fluid.Volumes.Condensers_Refrigerant` | a `Condenser2` and a `Condenserold` cooled by R134a of 7 bar that boils in the tubes, a medium without a state for a pressure and a temperature within 1 K of the boiling point | the same with the R134a properties of CoolProp: pressure within 2e-3, heat flow rate within 5e-3 |
| `TRANSFORMTest.Fluid.Volumes.Condensers_RefrigerantAtBoiling` | the same two condensers with R134a that flows in at 3 K below the boiling point, comes closer and then is wet; and with R134a that flows in 60 K below the boiling point, which passes the temperature of the wall | heat flow rate against the coolant followed along the tube in small steps, with the laminar coefficient of the VDI Heat Atlas and the properties of CoolProp: within 0.8 %, for `Condenser2` with the cold coolant within 1.1 % (the models use one heat capacity for the whole tube) |
| `TRANSFORMTest.Fluid.Volumes.Vessels_SteadyStart` | `Condenser`, `Condenser2` and `Deaerator` with `SteadyStateInitial`, without the mass of the vapor and with an amount of water that changes | steady energy balance $\dot m_{in} h_{in} - \dot m_{out} h_l - Q = (\dot m_{in} - \dot m_{out}) u_l$ outside Modelica with IAPWS-IF97: pressure within 3e-3 for the condensers and 6e-4 for the deaerator, from the start to the end; level within 0.1 mm |
| `TRANSFORMTest.Fluid.Volumes.Deaeratorold_LevelAndPressure` | `Deaeratorold`: a lying vessel that fills with feed water and steam while its heat flow changes from heating to cooling, a standing one that is heated, gives off steam and empties | the balances above, solved outside Modelica with IAPWS-IF97: pressure within 2e-5, level within 0.1 mm, static head at the drain within 2e-4 |

Not covered by a test: `Condenser2` with `use_VaporMass`; `Deaeratorold` with free initial conditions; the drums, `Pressurizer_Simple`, the pumps and the older base classes (`PartialVolume_wlevelold`,
`PartialTwoVolume_wlevelnew`, `PartialDistributedVolumeold`) with a steady energy balance and changing mass; the work of a pipe whose volume changes, which the pipes do not contain.
