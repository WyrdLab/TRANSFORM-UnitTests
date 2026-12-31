within TRANSFORMTest.Fluid.Volumes;
model Tank_ClosedGas "Closed tanks: one fills until its gas holds the feed back, one is filled and emptied fast, one drains until its gas holds the liquid back"
  extends TRANSFORM.Icons.Example;
  package Simple = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Water = Modelica.Media.Water.StandardWater;
  package Shapes = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel;
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.Fluid.Volumes.Tank filled(
    redeclare package Medium = Simple,
    nPorts=1,
    redeclare model Geometry = Shapes.Cylinder (length=2, r_inner=0.5),
    closedGas=true,
    p_start=1e5,
    level_start=0.4,
    T_start=300,
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-90,10},{-50,50}})));
  TRANSFORM.Fluid.Volumes.Tank fast(
    redeclare package Medium = Water,
    nPorts=1,
    redeclare model Geometry = Shapes.Cylinder_hemisphericalHeads (length=0, r_inner=1),
    closedGas=true,
    n_gas=1.4,
    p_start=30e5,
    level_start=1,
    T_start=300,
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-20,10},{20,50}})));
  TRANSFORM.Fluid.Volumes.Tank drained(
    redeclare package Medium = Simple,
    nPorts=1,
    redeclare model Geometry = Shapes.Cylinder (length=5, r_inner=0.5),
    closedGas=true,
    p_start=1e5,
    level_start=4,
    T_start=300,
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{50,10},{90,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT feed(redeclare package Medium = Simple, p=5e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-100,-40},{-80,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance R_feed(redeclare package Medium = Simple, R=1e5)
    annotation (Placement(transformation(extent={{-74,-40},{-54,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Water, use_m_flow_in=true, T=310, nPorts=1)
    annotation (Placement(transformation(extent={{-34,-40},{-14,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outside(redeclare package Medium = Simple, p=1e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{100,-40},{80,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance R_drain(redeclare package Medium = Simple, R=2e4)
    annotation (Placement(transformation(extent={{74,-40},{54,-20}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={filled.level,filled.p_gas/1e5,fast.level,fast.p_gas/1e5,drained.level,drained.p_gas/1e5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source.m_flow_in = if time < 300 then 5 else -5;
  connect(feed.ports[1], R_feed.port_a) annotation (Line(points={{-80,-30},{-71,-30}}, color={0,127,255}));
  connect(R_feed.port_b, filled.ports[1]) annotation (Line(points={{-57,-30},{-50,-30},{-50,0},{-70,0},{-70,10}}, color={0,127,255}));
  connect(source.ports[1], fast.ports[1]) annotation (Line(points={{-14,-30},{0,-30},{0,10}}, color={0,127,255}));
  connect(outside.ports[1], R_drain.port_a) annotation (Line(points={{80,-30},{71,-30}}, color={0,127,255}));
  connect(R_drain.port_b, drained.ports[1]) annotation (Line(points={{57,-30},{50,-30},{50,0},{70,0},{70,10}}, color={0,127,255}));
  annotation (experiment(StopTime=600, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>closedGas</code> of <code>Tank</code>.</p>
<p>x[1], x[2]: level in m and gas pressure in bar of a tank that is fed from 5 bar. x[3], x[4]: the same for a sphere of water at 30 bar that takes in 5 kg/s for 300 s and gives it off again, with gas that is compressed fast
(<code>n_gas = 1.4</code>). x[5], x[6]: the same for a tank that drains into 1 bar until the pressure of its gas has fallen so far that the liquid stays.</p>
<p>Status: validated (reference: balances of mass and energy with the gas law, solved outside Modelica).</p>
</html>"));
end Tank_ClosedGas;
