# Parallel components (`nParallel`)

Many TRANSFORM components have a parameter `nParallel`. A component with `nParallel` = N stands for N
identical components side by side, each with the same state: N pipes with the same flow, N walls with
the same temperatures. This page covers what is a total of all N components and what belongs to one,
and how heat and mass generated inside a component count.

## Equations

The flows at the ports are those of all N components together. Inside, the balances are those of one
component, so the model divides each port flow by N, for example

$$\dot m_1 = \frac{\dot m_{port}}{N}, \qquad \frac{dU_i}{dt} = \dots + \frac{\dot Q_{port,i} + \dot Q_{gen,i}}{N}$$

for volume $i$ of one component. The generation $\dot Q_{gen,i}$ (heat, or a trace substance or species
flow) comes from the component's generation model (`InternalHeatGen`, `InternalTraceGen` of a pipe;
`InternalHeatModel`, `InternalMassModel` of a conduction model) and is that of all N components. The
model therefore passes it the volumes and face areas of all N components together:

$$V_{gen,i} = N V_i, \qquad A_{gen} = N A$$

A rate per unit volume then gives the same rate in every component,
$\dot Q_{gen,i}/N = q''' N V_i / N = q''' V_i$. A total, such as `Q_gen` of `GenericHeatGeneration`, is
that of all components. The current `I` of `OhmicHeatGeneration` is that of all components: the
resistance of N components side by side is $R/N$, so each carries $I/N$.

Parts that a pipe model builds around its fluid are sized for all components too. In
`GenericPipe_withWallAndInsulation` the wall and insulation have N times the pipe's length (they have no
heat flow along it, so this is N walls side by side), and in `GenericPipe_withWallx2` the contact
resistance between the walls has N times the area of one pipe's wall. A component connected from
outside, at the ports, sees the totals: size it for all N components.

## One of several components beside a total

`HeatAndMassTransfer.BoundaryConditions` has connections for a model in which only one of N equal components is present.
`Heat.ParallelFlow` and `Mass.ParallelFlow` carry the total at `port_1` and the share of one component at `port_n`, at the
same temperature or concentration,

$$0 = \dot Q_{port\_1} + N \dot Q_{port\_n}, \qquad T_{port\_1} = T_{port\_n}$$

and `Parallel_Real` divides a signal by N. `Heat.CounterFlow` and `Mass.CounterFlow` join two rows of $n$ ports; in reversed
order port $n + 1 - i$ on one side meets port $i$ on the other.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.nParallel_Generation` | the plane wall of Nellis and Klein (figure 1-8, 2e6 W/m3), one wall and two in parallel; a copper bar heated by a current, one bar and three carrying three times the current; closed `Conduction_2D` and `Conduction_3D` bodies and closed `HMTransfer_1D`, `_2D` and `_3D` bodies with mass generation, three in parallel; `UnitVolume_wTraceMass_withMedia`, two in parallel fed the flow of both | N components equal one within 1e-6 K; the closed bodies follow q'''t/(d cp) and n'''t within 1e-6; the lumped volume's concentration follows the flow of one over its volume |
| `TRANSFORMTest.Fluid.Pipes.nParallel_SourcesAndWalls` | four pipes in parallel: `GenericPipe_MultiTransferSurface` with heat and trace generated per unit volume, `GenericPipe_withWallAndInsulation` losing heat to the ambient, `GenericPipe_withWallx2` with a contact resistance | the outlet's rise equals q'''V/m and m'''V/m of one pipe within a relative error of 1e-6; the insulated pipes' outlet temperature and the step across the contact equal those of one pipe within 1e-6 K |
| `TRANSFORMTest.HeatAndMassTransfer.BoundaryConditions.ParallelCounter_HeatAndMass` | `MassFlow_multi` into bundles of five parallel resistances and through a reversed connection to `Concentration_multi`, with two substances, also with values from parameters and in the same order; two heaters on three parallel walls each, in reversed order; a shared signal | port values as the resistance of each path by hand, within 1e-6 |
| `HeatAndMassTransfer.Examples.WindingDiscretizedModels.Winding_12D`, `Winding_12D_withMass`, `HeatAndMassTransfer.DiscritizedModels.ModelicaMethod.Examples.Winding_12D` | two windings in parallel heated per unit volume, cooled to the surroundings | compared with their baselines |

The plane wall of one and of two components matches the book's temperatures (figure, left), and the
closed bodies follow the heating rate by hand (figure, right).

Not covered by a test: the 2-D and 3-D ohmic models with `nParallel` above 1, the superseded `GenericPipe`,
generation that changes in time.

![Left: plane wall with heat generation, one wall and two in parallel, against the book. Right: closed 2-D and 3-D bodies, three in parallel, against the heating rate by hand](figure.svg)
