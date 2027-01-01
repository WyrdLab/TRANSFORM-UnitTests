within TRANSFORMTest.Fluid.Volumes;
model Tank_ClosedGasSteadyStart "Closed tanks that start steady: one lying and heated, one whose outlet is only partly below the level"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Shapes = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel;
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.Fluid.Volumes.Tank lying(
    redeclare package Medium = Medium,
    nPorts=2,
    redeclare model Geometry = Shapes.Cylinder (orientation="Horizontal", length=2, r_inner=0.5),
    use_closedGas=true,
    p_start=1.2e5,
    level_start=0.5,
    T_start=300,
    use_HeatPort=true,
    massDynamics=Dynamics.SteadyStateInitial) annotation (Placement(transformation(extent={{-20,20},{20,60}})));
  TRANSFORM.Fluid.Volumes.Tank opening(
    redeclare package Medium = Medium,
    nPorts=2,
    heights={0,0.8},
    use_openings=true,
    diameters={0.1,0.08},
    redeclare model Geometry = Shapes.Cylinder (length=1.5, r_inner=0.3),
    use_closedGas=true,
    p_start=1.05e5,
    level_start=0.84,
    T_start=300,
    massDynamics=Dynamics.SteadyStateInitial) annotation (Placement(transformation(extent={{-20,-60},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T feed(redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T feed_opening(redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-70,-70},{-50,-50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance R(redeclare package Medium = Medium, R=2.5e4)
    annotation (Placement(transformation(extent={{30,10},{50,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outside[2](redeclare each package Medium = Medium, p={1e5,1.049e5}, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heater(Q_flow=2e4)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={lying.level,lying.p_gas/1e5,lying.T/300,opening.level,opening.p_gas/1e5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  feed.m_flow_in = if time < 20 then 1 else 1.5;
  feed_opening.m_flow_in = if time < 20 then 1 else 2;
  connect(feed.ports[1], lying.ports[1]) annotation (Line(points={{-50,20},{0,20}}, color={0,127,255}));
  connect(lying.ports[2], R.port_a) annotation (Line(points={{0,20},{33,20}}, color={0,127,255}));
  connect(R.port_b, outside[1].ports[1]) annotation (Line(points={{47,20},{60,20},{60,0},{70,0}}, color={0,127,255}));
  connect(heater.port, lying.heatPort) annotation (Line(points={{-40,50},{-28,50},{-28,40},{-16,40}}, color={191,0,0}));
  connect(feed_opening.ports[1], opening.ports[1]) annotation (Line(points={{-50,-60},{0,-60}}, color={0,127,255}));
  connect(opening.ports[2], outside[2].ports[1]) annotation (Line(points={{0,-60},{60,-60},{60,0},{70,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1000, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Validation test for <code>use_closedGas</code> of <code>Tank</code> with <code>SteadyStateInitial</code>. After 20 s more liquid flows in.</p>
<p>x[1], x[2], x[3]: level in m, gas pressure in bar and temperature over 300 K of a lying cylinder with a heat port. Its outlet is a resistance. x[4], x[5]: level and gas pressure of an upright cylinder with <code>use_openings = true</code>, whose outlet is only partly below the level.</p>
<p>Status: validated (reference: balances of mass and energy with the gas law, solved outside Modelica).</p>
</html>"));
end Tank_ClosedGasSteadyStart;
