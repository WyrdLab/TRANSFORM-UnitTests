within TRANSFORMTest.Fluid.Volumes;
model Tanks_SteadyAndSpeciesStart "Tank with steady balances, and tanks of humid air with a free start"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.MoistAir "Air with steam, one independent mass fraction";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank steady(
    redeclare package Medium = Water,
    A=3,
    level_start=2.5,
    p_start=1.2e5,
    T_start=310,
    Q_gen=8e5,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Steady: what flows in flows out, with the heat"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Water,
    m_flow=5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Water, R=2000)
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Water,
    p=1.25e5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{40,20},{20,40}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank(
    redeclare package Medium = Air,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.003,0.997}) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_1Port(
    redeclare package Medium = Air,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.004,0.996}) annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  TRANSFORM.Fluid.Volumes.DumpTank dumpTank(
    redeclare package Medium = Air,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.005,0.995}) annotation (Placement(transformation(extent={{60,-40},{80,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T filling[3](
    redeclare each package Medium = Air,
    m_flow={0.1,0.2,0.3},
    each T=300,
    each X={0.009,0.991},
    each nPorts=1) annotation (Placement(transformation(extent={{-100,-80},{-80,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={-steady.port_b.m_flow,Water.temperature(steady.state_liquid),steady.level,
        1000*tank.Xi[1],1000*tank_1Port.Xi[1],1000*dumpTank.Xi[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], steady.port_a) annotation (Line(points={{-80,30},{-57,30},{-57,34}}, color={0,127,255}));
  connect(steady.port_b, resistance.port_a) annotation (Line(points={{-43,34},{-43,30},{-17,30}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{-3,30},{20,30}}, color={0,127,255}));
  connect(filling[1].ports[1], tank.port_a) annotation (Line(points={{-80,-70},{-57,-70},{-57,-36}}, color={0,127,255}));
  connect(filling[2].ports[1], tank_1Port.port) annotation (Line(points={{-80,-70},{10,-70},{10,-38.4}}, color={0,127,255}));
  connect(filling[3].ports[1], dumpTank.port_a) annotation (Line(points={{-80,-70},{40,-70},{40,-10},{70,-10},{70,-21.6}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of <code>ExpansionTank</code> with <code>massDynamics=SteadyState</code>, and of the start composition of <code>ExpansionTank</code>,
<code>ExpansionTank_1Port</code> and <code>DumpTank</code> with a free start.</p>
<p>x[1] to x[3]: outflow (kg/s), temperature and level of a tank of water that takes in 5 kg/s at 300 K and 0.8 MW: the outflow is the inflow, the water is
warmer by the heat, and the level gives the pressure that drives 5 kg/s through the resistance (1.35 bar at the bottom).
x[4] to x[6]: water (g/kg) in three tanks of humid air that start with 3, 4 and 5 g/kg and are filled with air of 9 g/kg.</p>
<p>Status: validated (reference: 5 kg/s, 338.3 K and 1.560 m from IAPWS-IF97, and 6.052, 7.372 and 8.027 g/kg at 60 s from the mixing of the start mass, by
the ideal gas law, with the inflow).</p>
</html>"));
end Tanks_SteadyAndSpeciesStart;
