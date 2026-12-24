# Volumes and tanks: energy balance, start and separation

The lumped volumes of `Fluid.Volumes`: the volumes built on `BaseClasses.PartialVolume` (`SimpleVolume`,
`MixingVolume`, `MoistureSeparator`, `Separator` and others), the tanks with a free surface (`ExpansionTank`,
`ExpansionTank_1Port`, `DumpTank`), and the start values and summaries of `BoilerDrum` and `Deaerator`.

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
together changes only with the flows and the heat. A medium with `singleState = true` leaves $p/\rho$ out of its internal energy or its
enthalpy; the work term is then left out as well, as in `Modelica.Fluid`. For such a liquid below a gas, the energy of
both changes by the flow work $p\,dV$ that the medium does not contain.

`DumpTank` stores energy unless `energyDynamics` and `massDynamics` are both `SteadyState`; then

$$0 = \sum \dot m_i h_i + \dot Q$$

A tank whose mass can change also stores energy with `energyDynamics = SteadyState`: a steady temperature would need an inflow at all times,
and with heat it has no limit when the inflow goes to zero. With `massDynamics = SteadyState` the flows balance and the level follows
from the pressure at the outlet, so the mass can change without a flow. The balance of $h$ above holds there too and does not depend on the zero of enthalpy;
a balance of $U$ would.

Species: $m_{X} = m X$, $dm_X/dt = \sum \dot m_i X_i$, for every tank and any number of species.

## Start

- `use_T_start = true` starts from a temperature, `false` from an enthalpy. A medium whose states are pressure and
  enthalpy always starts from `h_start`, which is calculated from `T_start` unless it is given.
- `BoilerDrum` starts with saturated liquid below and saturated vapor above the level unless enthalpies are given.

## Separators

With the steam quality $x$ of the volume, the flow at `port_Liquid` is the fraction `eta_sep` of the liquid in all that
flows in:

$$\dot m_{liquid} = \eta_{sep} (1 - x) \sum \max(\dot m_i, 0)$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.Tanks_SurfaceWork` | temperature and level of the three tanks, filled and emptied at constant pressure while heated: water at 100 bar, an ideal gas at 5 bar, a liquid with `singleState = true` | the balance above, solved outside Modelica: within 1e-5, for water within 4 mK |
| `TRANSFORMTest.Fluid.Volumes.GasVolume_Compression` | air above water in a closed vessel, water flows in and out; wet steam expanded and compressed; a liquid with `singleState = true` drawn in and pushed out | temperature, pressure and energy within 1e-5; steam within 2e-4 |
| `TRANSFORMTest.Fluid.Volumes.DumpTank_SteadyBalances` | steady energy balance: water heated while the tank fills, molten salt whose inflow changes from the top to the bottom; steady mass balance at a rising pressure and level; both steady | the balance above, solved outside Modelica: within 1e-4, enthalpy within 5e-4 |
| `TRANSFORMTest.Fluid.Volumes.Tanks_Species` | the three tanks of humid air filled with air of another composition; a `DumpTank` with `massDynamics = SteadyState` | within 1e-5 |
| `TRANSFORMTest.Fluid.Volumes.Volume_EnthalpyStart` | start of two volumes, a pipe and the two regions of a vessel with a level from an enthalpy, and of one volume from a temperature | within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_VaporStart` | mass of vapor and liquid at the default start | within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.Separators_TwoInflows` | `Separator`, `Separator_2phaseOnly`, `MoistureSeparator` with inflow on two sides and with an outlet on the inlet side | within 2e-4 |
| `TRANSFORMTest.Fluid.Volumes.Deaerator_Summary` | wall temperature and heat loss in `summary` | within 1e-5 |

Not covered by a test: the work of a pipe whose volume changes, which the pipes do not contain.
