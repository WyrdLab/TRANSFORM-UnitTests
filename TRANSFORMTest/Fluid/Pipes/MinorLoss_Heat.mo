within TRANSFORMTest.Fluid.Pipes;
model MinorLoss_Heat
  "Adiabatic horizontal pipes with loss coefficients: in steady flow the fluid leaves with the enthalpy it entered with"
  extends TRANSFORM.Icons.Example;
  // A pressure drop across loss coefficients turns into heat in the fluid, as friction does: in an
  // adiabatic horizontal pipe in steady flow the outlet enthalpy equals the inlet enthalpy. The pipes
  // cover the four placements of the port states, two volumes, single loss coefficients at an inner
  // and at a port segment, flow from port_b to port_a, and the older GenericPipe.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  Modelica.Blocks.Sources.Ramp m_flow_set(height=-4, duration=20, offset=5, startTime=40) "Mass flow rate: 5 kg/s, then 1 kg/s from t = 60 s"
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_forward(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface forward(
    redeclare package Medium = Medium,
    exposeState_a=true,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, forward.nFM), Ks_ba=fill(5, forward.nFM)),
    p_a_start=15e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=5) "Loss coefficient 2 with the flow and 5 against it on every segment"
    annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_forward(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{70,60},{50,80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_reverse(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,35},{40,55}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface reverse(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(5, reverse.nFM), Ks_ba=fill(2, reverse.nFM)),
    p_a_start=10e5, p_b_start=15e5, T_a_start=300, m_flow_a_start=-5) "Flow from port_b to port_a, 2 with the flow and 5 against it on every segment"
    annotation (Placement(transformation(extent={{-10,35},{10,55}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_reverse(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-70,35},{-50,55}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_both_states(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface both_states(
    redeclare package Medium = Medium,
    exposeState_a=true,
    exposeState_b=true,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab={if i == 4 then 20 else 0 for i in 1:both_states.nFM}, Ks_ba=zeros(both_states.nFM)),
    p_a_start=15e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=5) "States at both ports; loss coefficient 20 on the 4th segment only"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_both_states(redeclare package Medium = Medium, R=1e3)
    "Keeps the sink pressure off the pipe's port state"
    annotation (Placement(transformation(extent={{20,10},{40,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_both_states(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{70,10},{50,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_state_b(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-15},{-40,5}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface state_b(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=true,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab={if i == 1 then 20 else 0 for i in 1:state_b.nFM}, Ks_ba=zeros(state_b.nFM)),
    p_a_start=15e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=5) "State at port_b only; loss coefficient 20 on the segment at port_a only"
    annotation (Placement(transformation(extent={{-10,-15},{10,5}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_state_b(redeclare package Medium = Medium, R=1e3)
    "Keeps the sink pressure off the pipe's port state"
    annotation (Placement(transformation(extent={{20,-15},{40,5}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_state_b(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{70,-15},{50,5}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_two_volumes(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface two_volumes(
    redeclare package Medium = Medium,
    exposeState_a=true,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=2),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab={0, 20}, Ks_ba=zeros(2)),
    p_a_start=15e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=5) "Two volumes; loss coefficient 20 on the segment at port_b only"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_two_volumes(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{70,-40},{50,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_old_pipe(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-65},{-40,-45}})));
  TRANSFORM.Fluid.Pipes.GenericPipe old_pipe(
    redeclare package Medium = Medium,
    exposeState_a=true,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, old_pipe.nFM), Ks_ba=fill(5, old_pipe.nFM)),
    p_a_start=15e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=5) "The older GenericPipe, 2 with the flow and 5 against it on every segment"
    annotation (Placement(transformation(extent={{-10,-65},{10,-45}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_old_pipe(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{70,-65},{50,-45}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={forward.port_b.h_outflow - inStream(forward.port_a.h_outflow), reverse.port_a.h_outflow - inStream(reverse.port_b.h_outflow), both_states.port_b.h_outflow - inStream(both_states.port_a.h_outflow), state_b.port_b.h_outflow - inStream(state_b.port_a.h_outflow), two_volumes.port_b.h_outflow - inStream(two_volumes.port_a.h_outflow), old_pipe.port_b.h_outflow - inStream(old_pipe.port_a.h_outflow)})
    "Outlet minus inlet specific enthalpy of each pipe, in the order declared"
    annotation (Placement(transformation(extent={{70,-100},{90,-80}})));
equation
  connect(m_flow_set.y, source_forward.m_flow_in);
  connect(source_forward.ports[1], forward.port_a);
  connect(forward.port_b, sink_forward.ports[1]);
  connect(m_flow_set.y, source_reverse.m_flow_in);
  connect(source_reverse.ports[1], reverse.port_b);
  connect(sink_reverse.ports[1], reverse.port_a);
  connect(m_flow_set.y, source_both_states.m_flow_in);
  connect(source_both_states.ports[1], both_states.port_a);
  connect(both_states.port_b, resistance_both_states.port_a);
  connect(resistance_both_states.port_b, sink_both_states.ports[1]);
  connect(m_flow_set.y, source_state_b.m_flow_in);
  connect(source_state_b.ports[1], state_b.port_a);
  connect(state_b.port_b, resistance_state_b.port_a);
  connect(resistance_state_b.port_b, sink_state_b.ports[1]);
  connect(m_flow_set.y, source_two_volumes.m_flow_in);
  connect(source_two_volumes.ports[1], two_volumes.port_a);
  connect(two_volumes.port_b, sink_two_volumes.ports[1]);
  connect(m_flow_set.y, source_old_pipe.m_flow_in);
  connect(source_old_pipe.ports[1], old_pipe.port_a);
  connect(old_pipe.port_b, sink_old_pipe.ports[1]);
  annotation (experiment(StopTime=100, Interval=0.25, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of the heat from the loss coefficients <code>Ks_ab</code> and <code>Ks_ba</code> of the pipe flow models. Six adiabatic horizontal water pipes (diameter 0.03 m, length 10 m) carry 5 kg/s of water at 300 K; from t = 40 s to 60 s the flow ramps down to 1 kg/s. At t = 35 s and 95 s the flow is steady. A small linear resistance sits between a pipe and its sink where the pipe keeps a state at that port.</p>
<ul>
<li>x[1], <code>forward</code>: <code>GenericPipe_MultiTransferSurface</code>, <code>exposeState_a = true</code>, <code>exposeState_b = false</code>, 10 volumes; loss coefficient 2 with the flow and 5 against it on every segment.</li>
<li>x[2], <code>reverse</code>: <code>GenericPipe_MultiTransferSurface</code>, <code>exposeState_a = false</code>, <code>exposeState_b = false</code>, 10 volumes; flow from port_b to port_a, 2 with the flow and 5 against it on every segment.</li>
<li>x[3], <code>both_states</code>: <code>GenericPipe_MultiTransferSurface</code>, <code>exposeState_a = true</code>, <code>exposeState_b = true</code>, 10 volumes; states at both ports; loss coefficient 20 on the 4th segment only.</li>
<li>x[4], <code>state_b</code>: <code>GenericPipe_MultiTransferSurface</code>, <code>exposeState_a = false</code>, <code>exposeState_b = true</code>, 10 volumes; state at port_b only; loss coefficient 20 on the segment at port_a only.</li>
<li>x[5], <code>two_volumes</code>: <code>GenericPipe_MultiTransferSurface</code>, <code>exposeState_a = true</code>, <code>exposeState_b = false</code>, 2 volumes; two volumes; loss coefficient 20 on the segment at port_b only.</li>
<li>x[6], <code>old_pipe</code>: <code>GenericPipe</code>, <code>exposeState_a = true</code>, <code>exposeState_b = false</code>, 10 volumes; the older GenericPipe, 2 with the flow and 5 against it on every segment.</li>
</ul>
<p>unitTests.x[1] to x[6] are outlet minus inlet specific enthalpy. Between the steady periods they are not zero: the pipes store and release energy as their pressure changes.</p>
<p>Status: validated (reference: a throttle in an adiabatic horizontal pipe in steady flow keeps the enthalpy, so the outlet enthalpy equals the inlet enthalpy).</p>
</html>"));
end MinorLoss_Heat;
