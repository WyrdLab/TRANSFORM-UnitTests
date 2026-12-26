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
and the fluid of the last volume at the pressure of the port where it leaves.

Start such a pipe with `momentumDynamics = FixedInitial` unless its start pressures are close to a balance: a steady momentum balance can have
no solution while fluid flows in at both ends.

## Transport delay

`Fluid.Pipes.TransportDelayPipe` stores no mass or energy. What enters at one port leaves at the other, or at the same
one if the flow turns, once the flow has carried it there. At the start the contents change linearly from what
arrives at one port to what arrives at the other. In OpenModelica the values that leave are those of one output or
integration step before.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.MinorLoss_Heat` | six adiabatic horizontal water pipes with loss coefficients: the four placements of the port states, two volumes, a single coefficient at an inner segment and at a port segment, flow from `port_b` to `port_a`, and `GenericPipe` | outlet minus inlet enthalpy is zero within 0.1 J/kg in steady flow, in Dymola and OpenModelica |
| `TRANSFORMTest.Fluid.Pipes.LumpedPressure_WorkAndNodes` | rising water pipes with one pressure and sections of 1 to 3 and of 2 to 1.5 to 5, in both pipe classes; the positions of the volume in pipes with one volume | the work is $-\dot m\,g\,\Delta z$, -161.8 and -196.1 W, within 1e-6 |
| `TRANSFORMTest.Fluid.Pipes.OpenEnds_MomentumFlux` | air at 80 and 130 g/s heated by about 220 and 160 K in pipes without volumes at the ports, forward and, in `GenericPipe`, reversed; the fluid behind the outlet is much hotter or colder | pressure drop of 21.4 and 15.0 kPa within 1e-3 of momentum and energy balances solved outside Modelica |
| `TRANSFORMTest.Fluid.Pipes.TransportDelay_Reversal` | a flow that turns four times before the pipe is flushed, with enthalpies and a trace substance that change with time | water particles followed outside Modelica: within 1e-3 in Dymola, and in OpenModelica up to the step before |
