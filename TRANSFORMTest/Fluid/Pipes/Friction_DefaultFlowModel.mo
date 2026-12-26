within TRANSFORMTest.Fluid.Pipes;
model Friction_DefaultFlowModel "Friction of a pipe with its default flow model against Hagen-Poiseuille and Colebrook, in both flow directions"
  extends TRANSFORM.Icons.Example;

  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;

  Modelica.Blocks.Sources.CombiTimeTable m_flow(
    table=[0,0.015; 10,0.015; 12,-0.015; 20,-0.015; 22,0.1; 30,0.1; 32,0.3; 40,0.3; 42,1; 50,1; 52,-0.3; 60,-0.3])
    "Mass flow rate: laminar both ways, then turbulent up to a Reynolds number of 64,000 and back"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_m_flow_in=true, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.02, length=10, nV=4),
    p_a_start=2e5, p_b_start=2e5, T_a_start=293.15, m_flow_a_start=0.015) "Pressure state at port_a"
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=2e5, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_mid(redeclare package Medium = Medium, use_m_flow_in=true, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_mid(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.02, length=10, nV=7),
    exposeState_a=false,
    p_a_start=2e5, p_b_start=2e5, T_a_start=293.15, m_flow_a_start=0.015) "Pressure states inside the pipe only"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_mid(redeclare package Medium = Medium, p=2e5, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pipe.port_a.p - pipe.port_b.p, pipe_mid.port_a.p - pipe_mid.port_b.p}) "Pressure drop of each pipe"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y[1], source.m_flow_in);
  connect(source.ports[1], pipe.port_a);
  connect(pipe.port_b, sink.ports[1]);
  connect(m_flow.y[1], source_mid.m_flow_in);
  connect(source_mid.ports[1], pipe_mid.port_a);
  connect(pipe_mid.port_b, sink_mid.ports[1]);
  annotation (experiment(StopTime=60, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Water with constant properties flows through horizontal pipes of 20 mm and 10 m with a roughness of 25 micrometers: laminar in both directions, then turbulent in both directions. The pipes have 4 and 7 volumes and different ends.</p>
<p>Status: validated (reference: friction factor of Hagen and Poiseuille, and of Colebrook, by hand).</p>
</html>"));
end Friction_DefaultFlowModel;
