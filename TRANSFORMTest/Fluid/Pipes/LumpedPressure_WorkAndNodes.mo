within TRANSFORMTest.Fluid.Pipes;
model LumpedPressure_WorkAndNodes "Rising pipes of unequal section with one pressure: flow work and positions of the volumes"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  parameter SI.Area As[2]={0.01,0.03} "Sections of the first pipe";
  parameter SI.Area As_1[3]={0.02,0.015,0.05} "Sections of the second pipe";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.GenericPipe (
        nV=2,
        crossAreas=As,
        dimensions=sqrt(4/Modelica.Constants.pi*As),
        perimeters=sqrt(4*Modelica.Constants.pi*As),
        dlengths={4,7},
        angles=fill(Modelica.Constants.pi/2, 2)),
    useLumpedPressure=true,
    p_a_start=3e5,
    T_a_start=293.15,
    m_flow_a_start=1.5) annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  TRANSFORM.Fluid.Pipes.GenericPipe pipe_1(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.GenericPipe (
        nV=3,
        crossAreas=As_1,
        dimensions=sqrt(4/Modelica.Constants.pi*As_1),
        perimeters=sqrt(4*Modelica.Constants.pi*As_1),
        dlengths={3,2,5},
        angles=fill(Modelica.Constants.pi/2, 3)),
    useLumpedPressure=true,
    p_a_start=3e5,
    T_a_start=293.15,
    m_flow_a_start=2) annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface oneVolume(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (nV=1, dimension=0.1, length=3),
    p_a_start=3e5,
    T_a_start=293.15,
    m_flow_a_start=1) annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe oneVolume_1(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (nV=1, dimension=0.1, length=5),
    exposeState_a=false,
    p_a_start=3e5,
    T_a_start=293.15,
    m_flow_a_start=1) annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[4](redeclare each package Medium = Medium, m_flow={1.5,2,1,1}, each T=293.15, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[4](redeclare each package Medium = Medium, each p=2e5, each T=293.15, each nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={sum(pipe.Wb_flows),sum(pipe_1.Wb_flows),sum(oneVolume.summary.xpos),sum(oneVolume_1.summary.xpos)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], pipe.port_a);
  connect(source[2].ports[1], pipe_1.port_a);
  connect(source[3].ports[1], oneVolume.port_a);
  connect(source[4].ports[1], oneVolume_1.port_a);
  connect(pipe.port_b, sink[1].ports[1]);
  connect(pipe_1.port_b, sink[2].ports[1]);
  connect(oneVolume.port_b, sink[3].ports[1]);
  connect(oneVolume_1.port_b, sink[4].ports[1]);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the pipes <code>GenericPipe_MultiTransferSurface</code> and <code>GenericPipe</code> with one pressure for the whole pipe
(<code>useLumpedPressure = true</code>) and for pipes of one volume.</p>
<p>x[1], x[2]: flow work of two rising pipes whose section changes along the way. The heat of friction and the work against the pressure drop leave the work
of the weight, <code>-m_flow*g*height</code>, whatever the sections are. x[3], x[4]: sum of the positions in <code>summary.xpos</code> of pipes with one
volume, which is in the middle.</p>
<p>Status: validated (reference: hand calculation, -1.5*9.80665*11 W, -2*9.80665*10 W, and half the length).</p>
</html>"));
end LumpedPressure_WorkAndNodes;
