within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_SteadyStates
  "A volume and a pump that do not store trace substances, next to volumes that do"
  extends TRANSFORM.Icons.Example;
  // A steady trace balance stores nothing, so its concentrations are not states: the tool takes the
  // states of the fluid and of the volumes that store the trace substances, and starts them from their
  // own start values.
  constant Real C_in=1e-6 "Concentration of the water entering at the start, per kg";
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"A","B"}, C_nominal={C_in,C_in});
  import Modelica.Fluid.Types.Dynamics;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Sine T_in(
    amplitude=20,
    f=0.05,
    offset=330) "Temperature of the water entering"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  Modelica.Blocks.Sources.Step C_A(
    height=C_in,
    offset=C_in,
    startTime=10) "Concentration of A entering"
    annotation (Placement(transformation(extent={{-100,10},{-80,30}})));
  Modelica.Blocks.Sources.Step C_B(
    height=-0.5*C_in,
    offset=C_in,
    startTime=30) "Concentration of B entering"
    annotation (Placement(transformation(extent={{-100,-20},{-80,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source1(
    redeclare package Medium = Medium,
    use_C_in=true,
    use_T_in=true,
    m_flow=1,
    nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volDynamic(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=1.3e5,
    T_start=330,
    C_start={0.5*C_in,0.5*C_in}) annotation (Placement(transformation(extent={{-30,20},{-10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res1(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volSteady(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    traceDynamics=Dynamics.SteadyState,
    p_start=1.05e5,
    T_start=330,
    C_start={C_in,C_in}) annotation (Placement(transformation(extent={{30,20},{50,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res2(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{60,20},{80,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source3(
    redeclare package Medium = Medium,
    use_C_in=true,
    use_T_in=true,
    m_flow=1,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volBeforePump(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=1.3e5,
    T_start=330,
    C_start={0.5*C_in,0.5*C_in}) annotation (Placement(transformation(extent={{-30,-80},{-10,-60}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res5(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{0,-80},{20,-60}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(
    redeclare package Medium = Medium,
    V=0.01,
    energyDynamics=Dynamics.DynamicFreeInitial,
    massDynamics=Dynamics.SteadyState,
    controlType="dp",
    dp_nominal=1e4,
    dp_input=1e4,
    p_a_start=1.05e5,
    p_b_start=1.15e5,
    T_a_start=330,
    m_flow_start=1,
    C_start={C_in,C_in}) annotation (Placement(transformation(extent={{30,-80},{50,-60}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res6(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{60,-80},{80,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=330,
    nPorts=2) annotation (Placement(transformation(extent={{110,-10},{90,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={volSteady.medium.p,volSteady.C[1]/C_in,
        volSteady.C[2]/C_in,pump.C[1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source1.T_in) annotation (Line(points={{-79,50},{-70,50},{-70,34},{-62,34}}, color={0,0,127}));
  connect(C_A.y, source1.C_in[1]) annotation (Line(points={{-79,20},{-66,20},{-66,22},{-60,22}}, color={0,0,127}));
  connect(C_B.y, source1.C_in[2]) annotation (Line(points={{-79,-10},{-66,-10},{-66,22},{-60,22}}, color={0,0,127}));
  connect(T_in.y, source3.T_in) annotation (Line(points={{-79,50},{-70,50},{-70,-66},{-62,-66}}, color={0,0,127}));
  connect(C_A.y, source3.C_in[1]) annotation (Line(points={{-79,20},{-66,20},{-66,-78},{-60,-78}}, color={0,0,127}));
  connect(C_B.y, source3.C_in[2]) annotation (Line(points={{-79,-10},{-66,-10},{-66,-78},{-60,-78}}, color={0,0,127}));
  connect(source3.ports[1], volBeforePump.port_a) annotation (Line(points={{-40,-70},{-26,-70}}, color={0,127,255}));
  connect(volBeforePump.port_b, res5.port_a) annotation (Line(points={{-14,-70},{3,-70}}, color={0,127,255}));
  connect(res5.port_b, pump.port_a) annotation (Line(points={{17,-70},{30,-70}}, color={0,127,255}));
  connect(pump.port_b, res6.port_a) annotation (Line(points={{50,-70},{63,-70}}, color={0,127,255}));
  connect(res6.port_b, sink.ports[2]) annotation (Line(points={{77,-70},{86,-70},{86,0.5},{90,0.5}}, color={0,127,255}));
  connect(source1.ports[1], volDynamic.port_a) annotation (Line(points={{-40,30},{-26,30}}, color={0,127,255}));
  connect(volDynamic.port_b, res1.port_a) annotation (Line(points={{-14,30},{3,30}}, color={0,127,255}));
  connect(res1.port_b, volSteady.port_a) annotation (Line(points={{17,30},{34,30}}, color={0,127,255}));
  connect(volSteady.port_b, res2.port_a) annotation (Line(points={{46,30},{63,30}}, color={0,127,255}));
  connect(res2.port_b, sink.ports[1]) annotation (Line(points={{77,30},{86,30},{86,-0.5},{90,-0.5}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test for the state choice next to a trace balance that stores nothing: a fluid volume with
<code>traceDynamics = SteadyState</code> and a pump with <code>massDynamics = SteadyState</code>. Their
concentrations have no derivative, so they are not states; the tool takes the states of the fluid and of the volumes
that store the trace substances. Water with two trace substances A and B enters each line at 1 kg/s; its temperature
swings 330 &plusmn; 20 K, A steps from 1 to 2 C_in at 10 s and B from 1 to 0.5 C_in at 30 s. Upper line: a volume
that stores the trace substances (starting at 1.3 bar, 0.5 C_in), then one with a steady trace balance (starting at
1.05 bar). Lower line: the same storing volume, then a pump that holds fluid with a steady mass balance. The resistances pass <code>m_flow = dp/R</code>.</p>
<p>x[1]: pressure of the steady-trace volume; at t = 0 it is its start value, 1.05 bar. x[2], x[3]: its
concentrations of A and B, over C_in; at t = 0 the volume passes on what enters it, so x[2] = x[3] =
(2.5 kg/s / 0.5 kg/s) &middot; 0.5 = 2.5, with the flows from the start pressures. x[4]: concentration of A in the pump,
over C_in; at t = 0 it is what enters it, the storing volume's 0.5. The pipe is in Trace_SteadyStates_Pipe.</p>
<p>Status: validated (reference: the start values and the steady trace balances at t = 0).</p>
</html>"));
end Trace_SteadyStates;
