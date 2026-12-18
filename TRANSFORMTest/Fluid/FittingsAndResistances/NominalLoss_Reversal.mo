within TRANSFORMTest.Fluid.FittingsAndResistances;
model NominalLoss_Reversal
  "NominalLoss with the flow and with the pressure difference reversing, in both settings of from_dp"
  extends TRANSFORM.Icons.Example;
  // The flow (top) and the pressure difference (bottom) are sines through zero. The loss follows
  // dp = dp_nominal*(m_flow/m_flow_nominal)^2*d_nominal/d with the sign of the flow; the water at
  // 350 K is lighter than at the nominal 298.15 K, so the density ratio is part of the check.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.PressureDifference dp_nominal=1e4 "Nominal pressure drop of every loss";
  parameter SI.MassFlowRate m_flow_nominal=2 "Nominal mass flow rate of every loss";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  Modelica.Blocks.Sources.Sine m_flow_set(amplitude=2.4, f=0.1) "Mass flow rate entering port_a"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  Modelica.Blocks.Sources.Sine p_set(amplitude=6e3, f=0.1, offset=1e5) "Pressure at port_a"
    annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_byFlow(
    redeclare package Medium = Medium, use_m_flow_in=true, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{-50,60},{-30,80}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss byFlow(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal)
    "Flow set, dp = f(m_flow)"
    annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_byFlow(
    redeclare package Medium = Medium, p=1e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{50,60},{30,80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_byFlow_fromdp(
    redeclare package Medium = Medium, use_m_flow_in=true, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{-50,20},{-30,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss byFlow_fromdp(
    redeclare package Medium = Medium, from_dp=true, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal)
    "Flow set, m_flow = f(dp)"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_byFlow_fromdp(
    redeclare package Medium = Medium, p=1e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{50,20},{30,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source_byPressure(
    redeclare package Medium = Medium, use_p_in=true, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-40},{-30,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss byPressure(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal)
    "Pressures set, dp = f(m_flow)"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_byPressure(
    redeclare package Medium = Medium, p=1e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{50,-40},{30,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source_byPressure_fromdp(
    redeclare package Medium = Medium, use_p_in=true, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-80},{-30,-60}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss byPressure_fromdp(
    redeclare package Medium = Medium, from_dp=true, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal)
    "Pressures set, m_flow = f(dp)"
    annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_byPressure_fromdp(
    redeclare package Medium = Medium, p=1e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{50,-80},{30,-60}})));
  SI.PressureDifference dp_law = dp_nominal*byFlow.d_nominal/byFlow.d*byFlow.port_a.m_flow*abs(byFlow.port_a.m_flow)/m_flow_nominal^2
    "The law at the flow through byFlow";
  SI.MassFlowRate m_flow_law = m_flow_nominal*sign(byPressure.dp)*sqrt(abs(byPressure.dp)/dp_nominal*byPressure.d/byPressure.d_nominal)
    "The law at the pressure difference across byPressure";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={abs(byFlow.dp - dp_law)/dp_nominal,
        abs(byPressure.port_a.m_flow - m_flow_law)/m_flow_nominal,byFlow.dp/dp_nominal,
        byPressure_fromdp.port_a.m_flow/m_flow_nominal,byFlow_fromdp.dp/dp_nominal})
    annotation (Placement(transformation(extent={{80,-100},{100,-80}})));
equation
  connect(m_flow_set.y, source_byFlow.m_flow_in) annotation (Line(points={{-79,50},{-60,50},{-60,78},{-50,78}}, color={0,0,127}));
  connect(m_flow_set.y, source_byFlow_fromdp.m_flow_in) annotation (Line(points={{-79,50},{-60,50},{-60,38},{-50,38}}, color={0,0,127}));
  connect(p_set.y, source_byPressure.p_in) annotation (Line(points={{-79,-50},{-60,-50},{-60,-22},{-52,-22}}, color={0,0,127}));
  connect(p_set.y, source_byPressure_fromdp.p_in) annotation (Line(points={{-79,-50},{-60,-50},{-60,-62},{-52,-62}}, color={0,0,127}));
  connect(source_byFlow.ports[1], byFlow.port_a) annotation (Line(points={{-30,70},{-10,70}}, color={0,127,255}));
  connect(byFlow.port_b, sink_byFlow.ports[1]) annotation (Line(points={{10,70},{30,70}}, color={0,127,255}));
  connect(source_byFlow_fromdp.ports[1], byFlow_fromdp.port_a) annotation (Line(points={{-30,30},{-10,30}}, color={0,127,255}));
  connect(byFlow_fromdp.port_b, sink_byFlow_fromdp.ports[1]) annotation (Line(points={{10,30},{30,30}}, color={0,127,255}));
  connect(source_byPressure.ports[1], byPressure.port_a) annotation (Line(points={{-30,-30},{-10,-30}}, color={0,127,255}));
  connect(byPressure.port_b, sink_byPressure.ports[1]) annotation (Line(points={{10,-30},{30,-30}}, color={0,127,255}));
  connect(source_byPressure_fromdp.ports[1], byPressure_fromdp.port_a) annotation (Line(points={{-30,-70},{-10,-70}}, color={0,127,255}));
  connect(byPressure_fromdp.port_b, sink_byPressure_fromdp.ports[1]) annotation (Line(points={{10,-70},{30,-70}}, color={0,127,255}));
  annotation (experiment(StopTime=20, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of <code>NominalLoss</code> through zero flow. With <code>from_dp = false</code>, the pressure drop with the flow set and the flow with the pressures set must follow <code>dp = dp_nominal*(m_flow/m_flow_nominal)^2*d_nominal/d</code> with the sign of the flow (unitTests.x[1] and x[2], below 1e-6 of the nominal values); x[3] (that drop), x[4] (the flow with the pressures set and <code>from_dp = true</code>) and x[5] (the drop with the flow set and <code>from_dp = true</code>) are compared with their baselines.</p>
<p>Status: validated (reference: the square law of a loss with a fixed coefficient, dp = K*m_flow*|m_flow|/(2*rho*A^2), taken through the nominal point, evaluated in the test at each time).</p>
</html>"));
end NominalLoss_Reversal;
