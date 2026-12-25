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

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.MinorLoss_Heat` | six adiabatic horizontal water pipes with loss coefficients: the four placements of the port states, two volumes, a single coefficient at an inner segment and at a port segment, flow from `port_b` to `port_a`, and `GenericPipe` | outlet minus inlet enthalpy is zero within 0.1 J/kg in steady flow, in Dymola and OpenModelica |
| `TRANSFORMTest.Fluid.Pipes.Refinement_HotWall` | water at 0.1 kg/s in a pipe of 20 mm and 10 m past a wall of constant temperature, with 5, 10, 20 and 40 volumes | outlet temperature within 0.001 K of the exact solution of as many mixed volumes in a row; order of convergence to the exact solution of the pipe between 0.9 and 1.1 |
