within TRANSFORMTest.Fluid.Pipes;
model OpenEnds_MomentumFlux "Heated air between ends without a volume: friction and the change of the momentum flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir (T_min=200, T_max=2000);
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  package Heat = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
  // Loss coefficient 2 from one volume to the next
  replaceable model Flow = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable (A=2, B=0, C=1, use_I_flows=true);
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface forward(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.04, length=3, nV=4),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens={3000,6000,5000,4000}),
    exposeState_a=false,
    exposeState_b=false,
    p_a_start=1.4e5,
    p_b_start=1.2e5,
    T_a_start=320,
    T_b_start=560,
    m_flow_a_start=0.08) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe reversed(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=2, nV=3),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens={10000,2500,8000}),
    exposeState_a=false,
    exposeState_b=false,
    p_a_start=1.5e5,
    p_b_start=1.7e5,
    T_a_start=510,
    T_b_start=350,
    m_flow_a_start=-0.13) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_forward(redeclare package Medium = Medium, m_flow=0.08, T=320, nPorts=1)
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_forward(redeclare package Medium = Medium, p=1.2e5, T=1200, nPorts=1) "T does not matter: no flow into the pipe"
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_reversed(redeclare package Medium = Medium, p=1.5e5, T=250, nPorts=1) "T does not matter: no flow into the pipe"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_reversed(redeclare package Medium = Medium, m_flow=0.13, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={forward.port_a.p - forward.port_b.p,reversed.port_b.p - reversed.port_a.p,forward.mediums[4].T,reversed.mediums[1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source_forward.ports[1], forward.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(forward.port_b, sink_forward.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  connect(sink_reversed.ports[1], reversed.port_a) annotation (Line(points={{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(reversed.port_b, source_reversed.ports[1]) annotation (Line(points={{10,-40},{40,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=5, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the momentum flow at the open ends of <code>GenericPipe_MultiTransferSurface</code> and <code>GenericPipe</code> with
<code>use_I_flows = true</code> and both ends without a volume at the port. Air is heated on its way through a pipe of constant section, in the second pipe from
<code>port_b</code> to <code>port_a</code>, and loses twice the velocity head from one volume to the next. The fluid behind the outlet has another temperature, which
must not matter.</p>
<p>x[1], x[2]: pressure drop of both pipes in the direction of flow. x[3], x[4]: temperature of the last volume.</p>
<p>Status: validated (reference: the steady state from <code>p + (m_flow/A)^2/d</code> with the friction at each joint and an energy balance with the kinetic energy,
calculated outside Modelica; the pressure drops agree within 0.1 %).</p>
</html>"));
end OpenEnds_MomentumFlux;
