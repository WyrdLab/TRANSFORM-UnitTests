within TRANSFORMTest.Fluid.Pipes;
model OpenEnds_InflowMomentum "Heated air between ends without a volume: density of the inflow in the momentum flow, and pipes with one pressure"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir (T_min=200, T_max=2000);
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  package Heat = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
  // Loss coefficient 2 on each flow segment
  model Flow = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable (A=2, B=0, C=1, use_I_flows=true);
  parameter SI.Area A=Modelica.Constants.pi*0.04^2/4 "Section";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface inner_forward(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.04, length=3, nV=4),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens={3000,6000,5000,4000}),
    exposeState_a=false, exposeState_b=false, useInnerPortProperties=true,
    p_a_start=1.4e5, p_b_start=1.2e5, T_a_start=320, T_b_start=560, m_flow_a_start=0.08) annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  TRANSFORM.Fluid.Pipes.GenericPipe inner_reversed(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.04, length=3, nV=2),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens={7000,5000}),
    exposeState_a=false, exposeState_b=false, useInnerPortProperties=true,
    p_a_start=1.2e5, p_b_start=1.4e5, T_a_start=470, T_b_start=320, m_flow_a_start=-0.08) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface lumped_forward(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.04, length=3, nV=4),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens={3000,6000,5000,4000}),
    exposeState_a=false, exposeState_b=false, useLumpedPressure=true,
    p_a_start=1.4e5, p_b_start=1.2e5, T_a_start=320, T_b_start=560, m_flow_a_start=0.08) annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe lumped_reversed(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.04, length=3, nV=3),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens={4000,3000,5000}),
    exposeState_a=false, exposeState_b=false, useLumpedPressure=true,
    p_a_start=1.2e5, p_b_start=1.4e5, T_a_start=470, T_b_start=320, m_flow_a_start=-0.08) annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[4](redeclare each package Medium = Medium, each m_flow=0.08, each T=320, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[4](redeclare each package Medium = Medium, each p=1.2e5, each T=1200, each nPorts=1) "T does not matter: no flow into the pipes"
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={-sum(inner_forward.flowModel.I_flows)/A,sum(inner_reversed.flowModel.I_flows)/A,
        -sum(lumped_forward.flowModel.I_flows)/A,sum(lumped_reversed.flowModel.I_flows)/A,lumped_forward.port_a.p - lumped_forward.port_b.p,
        lumped_reversed.port_b.p - lumped_reversed.port_a.p}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], inner_forward.port_a) annotation (Line(points={{-40,0},{-26,0},{-26,70},{-10,70}}, color={0,127,255}));
  connect(inner_forward.port_b, sink[1].ports[1]) annotation (Line(points={{10,70},{26,70},{26,0},{40,0}}, color={0,127,255}));
  connect(source[2].ports[1], inner_reversed.port_b) annotation (Line(points={{-40,0},{-26,0},{-26,46},{18,46},{18,30},{10,30}}, color={0,127,255}));
  connect(inner_reversed.port_a, sink[2].ports[1]) annotation (Line(points={{-10,30},{-18,30},{-18,12},{26,12},{26,0},{40,0}}, color={0,127,255}));
  connect(source[3].ports[1], lumped_forward.port_a) annotation (Line(points={{-40,0},{-26,0},{-26,-20},{-10,-20}}, color={0,127,255}));
  connect(lumped_forward.port_b, sink[3].ports[1]) annotation (Line(points={{10,-20},{26,-20},{26,0},{40,0}}, color={0,127,255}));
  connect(source[4].ports[1], lumped_reversed.port_b) annotation (Line(points={{-40,0},{-26,0},{-26,-80},{18,-80},{18,-60},{10,-60}}, color={0,127,255}));
  connect(lumped_reversed.port_a, sink[4].ports[1]) annotation (Line(points={{-10,-60},{-18,-60},{-18,-42},{26,-42},{26,0},{40,0}}, color={0,127,255}));
  annotation (experiment(StopTime=5, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the change of the momentum flow from port to port with <code>use_I_flows = true</code> and both ends without a volume at the port. The air enters
with 320 K and is heated by about 220 and 150 K. What enters has the density behind the port, whatever <code>useInnerPortProperties</code> is.</p>
<p>x[1], x[2]: change of <code>m_flow^2/(d*A^2)</code> with <code>useInnerPortProperties = true</code> in <code>GenericPipe_MultiTransferSurface</code> and, with the flow
from <code>port_b</code> to <code>port_a</code>, in <code>GenericPipe</code>. x[3], x[4]: the same with <code>useLumpedPressure = true</code>. x[5], x[6]: pressure drop of these two in
the direction of flow.</p>
<p>Status: validated (reference: momentum balance from volume to volume with two velocity heads lost on each flow segment, and energy balance with the kinetic energy,
calculated outside Modelica; within 0.2 %).</p>
</html>"));
end OpenEnds_InflowMomentum;
