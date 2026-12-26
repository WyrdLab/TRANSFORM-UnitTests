# Pipe energy balance: pressure work and dissipation

`Fluid.Pipes.GenericPipe_MultiTransferSurface` and `Fluid.Pipes.GenericPipe` store energy per volume.
Besides the enthalpy carried by the flow and the heat through the walls, each volume $i$ receives the
work term `Wb_flows[i]` (on with `calc_Wb = true`, Advanced tab, the default):

$$W_i = \dot V_i\,\big(\Delta p_i + \Delta p_{loss,i}\big) - \dot m_i\,g\,\Delta z_i$$

- $\Delta p_i$ is the pressure change across volume $i$ in the flow direction;
- $\Delta p_{loss,i}$ is the pressure lost in it to friction and static head (`flowModel.dps_fg`) and to the
  loss coefficients `Ks_ab`/`Ks_ba` of the flow model (`flowModel.dps_K`);
- $\dot V_i$ is the volume flow rate and $\Delta z_i$ the rise in height across the volume (`dheights`).

The flow models compute $\Delta p$ and the losses on flow segments, which join the centres of two
neighbouring volumes. Each volume takes half of each neighbouring segment, its pressure change and its
losses alike. A segment that joins a port to the first or last state (a port with `exposeState_a` or
`exposeState_b = false`) belongs wholly to that end volume.

In steady flow the momentum balance makes the pressure change and the losses of each segment cancel, so
the work term reduces to the change in height. An adiabatic horizontal pipe therefore keeps the enthalpy,
as a throttle does: the pressure lost to friction and loss coefficients becomes heat in the fluid.

![Enthalpy change of six adiabatic pipes with loss coefficients](figure.svg)

The figure shows `TRANSFORMTest.Fluid.Pipes.MinorLoss_Heat` in OpenModelica. Each pipe's outlet enthalpy
equals its inlet enthalpy while the flow is steady. During the change of flow it does not: each pipe
stores and releases energy as its pressure changes.

With `useLumpedPressure = true` the whole pipe has one pressure. Its volumes then share the pressure change and the
losses of the pipe by length, with the mean over the length of the volume flow rate $v_i A_i$.

## Momentum of the flow

With `use_I_flows = true` in the flow model, the momentum that enters and leaves each flow segment,
$\dot m^2/(\rho A)$, is part of the pressure drop. At a port without a volume (`exposeState_a` or
`exposeState_b = false`) the density is that of the fluid that crosses it: the fluid behind the port where it enters,
and the fluid of the last volume at the pressure of the port where it leaves. `useInnerPortProperties = true` changes the density and viscosity
of friction at that port, not this density.

Start such a pipe with `momentumDynamics = FixedInitial` unless its start pressures are close to a balance: a steady momentum balance can have
no solution while fluid flows in at both ends. The balance can also have a second solution near the speed of sound. The start
leaves the momentum flows out of its simplified problem, so that it finds the slow one. A pipe with a light gas, one pressure and both ends open
between two fixed pressures can still run away to the fast one; it also needs `FixedInitial`.

## Mass held with a slip ratio

The state of a volume is that of the flowing mixture, with the share $x$ of the steam in the mass flow. With a slip ratio $S$ other than 1 the
steam fills the share $\alpha = \rho_l x/(S\rho_v(1-x) + \rho_l x)$ of the section. With `use_slipMass = true` a volume $V$ holds

$$m = V\,(\alpha\rho_v + (1-\alpha)\rho_l), \qquad U = V\,(\alpha\rho_v h_v + (1-\alpha)\rho_l h_l - p)$$

With `false`, the default, it holds the mass of a mixture without slip, and a warning says so if the slip ratio is not 1. At 70 bar and $S$ = 2 that is
14, 24 and 31 % too little for $x$ = 0.02, 0.05 and 0.10.

## Transport delay

`Fluid.Pipes.TransportDelayPipe` stores no mass or energy. What enters at one port leaves at the other, or at the same
one if the flow turns, once the flow has carried it there. At the start the contents change linearly from what
arrives at one port to what arrives at the other. In OpenModelica the values that leave are those of one output or
integration step before. OpenModelica 1.27 can stop when the flow turns after it has flushed the pipe many times, or near rest;
its operator `spatialDistribution` does so by itself.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.MinorLoss_Heat` | six adiabatic horizontal water pipes with loss coefficients: the four placements of the port states, two volumes, a single coefficient at an inner segment and at a port segment, flow from `port_b` to `port_a`, and `GenericPipe` | outlet minus inlet enthalpy is zero within 0.1 J/kg in steady flow, in Dymola and OpenModelica |
| `TRANSFORMTest.Fluid.Pipes.Refinement_HotWall` | water at 0.1 kg/s in a pipe of 20 mm and 10 m past a wall of constant temperature, with 5, 10, 20 and 40 volumes | outlet temperature within 0.001 K of the exact solution of as many mixed volumes in a row; order of convergence to the exact solution of the pipe between 0.9 and 1.1 |
| `TRANSFORMTest.Fluid.Pipes.LumpedPressure_WorkAndNodes` | rising water pipes with one pressure and sections of 1 to 3 and of 2 to 1.5 to 5, in both pipe classes; the positions of the volume in pipes with one volume | the work is $-\dot m\,g\,\Delta z$, -161.8 and -196.1 W, within 1e-6 |
| `TRANSFORMTest.Fluid.Pipes.OpenEnds_MomentumFlux` | air at 80 and 130 g/s heated by about 220 and 160 K in pipes without volumes at the ports, forward and, in `GenericPipe`, reversed; the fluid behind the outlet is much hotter or colder | pressure drop of 21.4 and 15.0 kPa within 1e-3 of momentum and energy balances solved outside Modelica |
| `TRANSFORMTest.Fluid.Pipes.OpenEnds_InflowMomentum` | heated air at 80 g/s in four pipes without volumes at the ports: with `useInnerPortProperties = true` and with one pressure, forward and, in `GenericPipe`, reversed | change of the momentum flow of 2620, 1731, 2380 and 1635 Pa and pressure drop of the pipes with one pressure within 2e-3 of momentum and energy balances solved outside Modelica |
| `TRANSFORMTest.Fluid.Pipes.OpenEnds_LightGasStart` | hydrogen with nitrogen in a heated pipe with one pressure and a steady momentum balance | the start finds the slow flow; steady pressure drop of 1562 Pa and outlet temperature of 451.0 K within 1e-3 of balances outside Modelica with heat capacities of the NIST Chemistry WebBook |
| `TRANSFORMTest.Fluid.Pipes.SlipRatio_HeldMass` | boiling water at 70 bar in two pipes with `use_slipMass = true`: a slip ratio of 2, and one that rises from 1 to 1.8 in `GenericPipe` with one pressure | mass of 3.907 and 3.787 kg and energy of 5.046 MJ within 1e-4 of the formulas above with IAPWS-IF97; mass and energy balance over the transient within 5e-4 kg and 5e-4 MJ |
| `TRANSFORMTest.Fluid.Pipes.TransportDelay_Reversal` | a flow that turns four times, the first time before the pipe is flushed, with enthalpies and a trace substance that change with time | water particles followed outside Modelica: within 2e-3 of the values that leave, and within 6e-3 in the first 20 s: OpenModelica gives the value of the step before |
| `TRANSFORMTest.Fluid.Pipes.Refinement_HotWall` | water at 0.1 kg/s in a pipe of 20 mm and 10 m past a wall of constant temperature, with 5, 10, 20 and 40 volumes | outlet temperature within 0.001 K of the exact solution of as many mixed volumes in a row; order of convergence to the exact solution of the pipe between 0.9 and 1.1 |
