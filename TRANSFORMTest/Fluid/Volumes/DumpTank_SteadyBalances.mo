within TRANSFORMTest.Fluid.Volumes;
model DumpTank_SteadyBalances "Tanks with a steady balance of energy, of mass and of both"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Salt = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Power Q=5e4;
  parameter SI.Pressure p_high=1e7 "Surface pressure of the tank with a steady mass balance, at the start";
  parameter Real p_rate(unit="Pa/s")=2500 "Its rise";
  parameter SI.Pressure dp=2e4 "Pressure of the sink above the surface, at the start";
  parameter Real dp_rate(unit="Pa/s")=5 "Its rise";
  parameter SI.Time t_change=1000 "The flows of the salt change sides";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.DumpTank filling(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial) "More flows in than out, heated" annotation (Placement(transformation(extent={{-80,10},{-60,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank salt(
    redeclare package Medium = Salt,
    A=3,
    level_start=2,
    T_start=850,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Inflow first at the top, then at the bottom" annotation (Placement(transformation(extent={{-30,10},{-10,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank steadyMass(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    p_start=p_high,
    p_surface=p_high + p_rate*time,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Steady mass balance; surface pressure and level rise" annotation (Placement(transformation(extent={{20,10},{40,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank steady(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Both balances steady" annotation (Placement(transformation(extent={{70,10},{90,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=2,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_salt(
    redeclare package Medium = Salt,
    use_m_flow_in=true,
    T=900,
    nPorts=1) annotation (Placement(transformation(extent={{-50,50},{-30,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_steadyMass(
    redeclare package Medium = Medium,
    m_flow=2,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{0,50},{20,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_steady(
    redeclare package Medium = Medium,
    m_flow=2,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{50,50},{70,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T drain(
    redeclare package Medium = Medium,
    m_flow=-1.25,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T drain_salt(
    redeclare package Medium = Salt,
    use_m_flow_in=true,
    T=800,
    nPorts=1) annotation (Placement(transformation(extent={{-50,-30},{-30,-10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance[2](redeclare each package Medium = Medium, each R=1000) annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink[2](
    redeclare each package Medium = Medium,
    each use_p_in=true,
    each h=1e5,
    each nPorts=1) "Sets the level through the pressure at the bottom" annotation (Placement(transformation(extent={{20,-80},{40,-60}})));
  Modelica.Blocks.Sources.RealExpression p_sink[2](y={p_high + dp + (p_rate + dp_rate)*time,steady.p_surface + dp}) annotation (Placement(transformation(extent={{-20,-72},{0,-52}})));
  Modelica.Blocks.Sources.RealExpression m_flow_salt[2](y={if time < t_change then 2 else -1.25,if time < t_change then -1.25 else 2}) annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={filling.T,filling.m/1e3,salt.T,salt.m/1e3,steadyMass.h/1e3,steadyMass.m/1e3,steady.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], filling.port_a) annotation (Line(points={{-80,60},{-70,60},{-70,28.4}}, color={0,127,255}));
  connect(source_salt.ports[1], salt.port_a) annotation (Line(points={{-30,60},{-20,60},{-20,28.4}}, color={0,127,255}));
  connect(source_steadyMass.ports[1], steadyMass.port_a) annotation (Line(points={{20,60},{30,60},{30,28.4}}, color={0,127,255}));
  connect(source_steady.ports[1], steady.port_a) annotation (Line(points={{70,60},{80,60},{80,28.4}}, color={0,127,255}));
  connect(drain.ports[1], filling.port_b) annotation (Line(points={{-80,-20},{-70,-20},{-70,11.6}}, color={0,127,255}));
  connect(drain_salt.ports[1], salt.port_b) annotation (Line(points={{-30,-20},{-20,-20},{-20,11.6}}, color={0,127,255}));
  connect(steadyMass.port_b, resistance[1].port_a) annotation (Line(points={{30,11.6},{30,0},{10,0},{10,-30},{23,-30}}, color={0,127,255}));
  connect(steady.port_b, resistance[2].port_a) annotation (Line(points={{80,11.6},{80,0},{10,0},{10,-30},{23,-30}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{37,-30},{50,-30},{50,-70},{40,-70}}, color={0,127,255}));
  connect(p_sink.y, sink.p_in) annotation (Line(points={{1,-62},{18,-62}}, color={0,0,127}));
  connect(m_flow_salt[1].y, source_salt.m_flow_in) annotation (Line(points={{-59,-80},{-56,-80},{-56,68},{-50,68}}, color={0,0,127}));
  connect(m_flow_salt[2].y, drain_salt.m_flow_in) annotation (Line(points={{-59,-80},{-56,-80},{-56,-12},{-50,-12}}, color={0,0,127}));
  annotation (experiment(StopTime=2000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>energyDynamics</code> and <code>massDynamics</code> of <code>TRANSFORM.Fluid.Volumes.DumpTank</code> when one or both are
<code>SteadyState</code>.</p>
<p>x[1], x[2]: temperature and mass (t) with <code>energyDynamics=SteadyState</code> and a dynamic mass balance: 2 kg/s of water at 300 K flows in, 1.25 kg/s
out, 50 kW of heat. x[3], x[4]: the same for a molten salt without heat, 900 K at the inlet; after 1000 s it flows in at the bottom with 800 K and out at the
top. x[5], x[6]: enthalpy (kJ/kg) and mass with <code>massDynamics=SteadyState</code> and a dynamic energy balance, while the surface pressure rises from 100 to
150 bar and the pressure at the outlet, which fixes the mass, a little faster. x[7]: temperature with both steady.</p>
<p>Status: validated (reference: <code>m*dh/dt = m_flow_in*(h_in - h) + Q + V*dp/dt</code>, solved outside Modelica; <code>m_flow_in*(h_in - h) + Q = 0</code>
with both steady).</p>
</html>"));
end DumpTank_SteadyBalances;
