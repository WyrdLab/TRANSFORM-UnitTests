within TRANSFORMTest.Fluid.Volumes;
model Tank_OutletPipe "Tank that drains through a falling pipe until its level reaches the outlet"
  extends TRANSFORM.Icons.Example;
  // Water with its real density. The pipe starts at the opening, 1 m above the bottom of the tank, and falls 1 m to the open air.
  package Medium = Modelica.Media.Water.StandardWater;
  TRANSFORM.Fluid.Volumes.Tank tank(
    redeclare package Medium = Medium,
    nPorts=1,
    heights={1},
    use_openings=true,
    diameters={0.05},
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder (length=3, r_inner=0.5),
    level_start=1.6,
    p_start=1e5,
    T_start=300,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-60,0},{-20,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    p_a_start=1e5,
    T_a_start=300,
    m_flow_a_start=1,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.05,
        length=10,
        nV=3,
        dheight=-1)) annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=1e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={tank.level,pipe.port_a.m_flow}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(tank.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-40,-30},{0,-30}}, color={0,127,255}));
  connect(pipe.port_b, sink.ports[1]) annotation (Line(points={{20,-30},{60,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=1000, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"));
end Tank_OutletPipe;
