within TRANSFORMTest.HeatExchangers;
model LMTD_HX_BalancedStreams
  "LMTD_HX_Q in counter flow with equal heat capacity rates, hot fluid on side 1 and on side 2"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.IdealGases.SingleGases.He;
  parameter SI.MassFlowRate m_flow=1 "Each stream";
  parameter SI.Temperature T_cold=300 "Inlet temperature of the cold streams";
  // Constant specific heat of helium, 5/2 R/M
  parameter SI.ThermalConductance C=m_flow*2.5*8.314462618/4.002602e-3 "Heat capacity rate of each stream";
  parameter Real NTU_hot=3 "Exchanger with the hot fluid on side 1";
  parameter SI.ThermalConductance UA_cold=2000 "Exchanger with the cold fluid on side 1";
  Modelica.Blocks.Sources.Ramp T_hot(
    height=20,
    duration=1,
    offset=400) "Inlet temperature of the hot streams"
    annotation (Placement(transformation(extent={{-100,0},{-80,20}})));

  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T hot_a1(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    use_T_in=true,
    nPorts=1) annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot_b1(
    redeclare package Medium = Medium,
    p=1e6,
    T=T_cold,
    nPorts=1) annotation (Placement(transformation(extent={{60,50},{40,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T hot_a2(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T_cold,
    nPorts=1) annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot_b2(
    redeclare package Medium = Medium,
    p=1e6,
    T=T_cold,
    nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.HeatExchangers.LMTD_HX_Q hx_hot(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    p_start_1=1e6,
    p_start_2=1e6,
    m_flow_start_1=m_flow,
    m_flow_start_2=m_flow,
    UA0=NTU_hot*C) "Hot fluid on side 1, start values left at their defaults"
    annotation (Placement(transformation(extent={{-10,35},{10,55}})));

  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T cold_a1(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T_cold,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold_b1(
    redeclare package Medium = Medium,
    p=1e6,
    T=T_cold,
    nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T cold_a2(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    use_T_in=true,
    nPorts=1) annotation (Placement(transformation(extent={{60,-70},{40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold_b2(
    redeclare package Medium = Medium,
    p=1e6,
    T=T_cold,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.HeatExchangers.LMTD_HX_Q hx_cold(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    p_start_1=1e6,
    p_start_2=1e6,
    m_flow_start_1=m_flow,
    m_flow_start_2=m_flow,
    Q_flow(start=0),
    UA0=UA_cold) "Cold fluid on side 1"
    annotation (Placement(transformation(extent={{-10,-55},{10,-35}})));

  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={hx_hot.Q_flow,hx_hot.sensor_T_b1.T,hx_cold.Q_flow,hx_cold.sensor_T_b1.T},
    x_reference={NTU_hot/(1 + NTU_hot)*C*(T_hot.y - T_cold),T_hot.y - NTU_hot/(1 + NTU_hot)*(T_hot.y - T_cold),
        -UA_cold/(1 + UA_cold/C)*(T_hot.y - T_cold),T_cold + UA_cold/(C + UA_cold)*(T_hot.y - T_cold)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_hot.y, hot_a1.T_in) annotation (Line(points={{-79,10},{-70,10},{-70,64},{-62,64}}, color={0,0,127}));
  connect(T_hot.y, cold_a2.T_in) annotation (Line(points={{-79,10},{70,10},{70,-56},{62,-56}}, color={0,0,127}));
  connect(hot_a1.ports[1], hx_hot.port_a1) annotation (Line(points={{-40,60},{-20,60},{-20,49},{-10,49}}, color={0,127,255}));
  connect(hx_hot.port_b1, hot_b1.ports[1]) annotation (Line(points={{10,49},{20,49},{20,60},{40,60}}, color={0,127,255}));
  connect(hot_a2.ports[1], hx_hot.port_a2) annotation (Line(points={{40,30},{20,30},{20,41},{10,41}}, color={0,127,255}));
  connect(hx_hot.port_b2, hot_b2.ports[1]) annotation (Line(points={{-10,41},{-20,41},{-20,30},{-40,30}}, color={0,127,255}));
  connect(cold_a1.ports[1], hx_cold.port_a1) annotation (Line(points={{-40,-30},{-20,-30},{-20,-41},{-10,-41}}, color={0,127,255}));
  connect(hx_cold.port_b1, cold_b1.ports[1]) annotation (Line(points={{10,-41},{20,-41},{20,-30},{40,-30}}, color={0,127,255}));
  connect(cold_a2.ports[1], hx_cold.port_a2) annotation (Line(points={{40,-60},{20,-60},{20,-49},{10,-49}}, color={0,127,255}));
  connect(hx_cold.port_b2, cold_b2.ports[1]) annotation (Line(points={{-10,-49},{-20,-49},{-20,-60},{-40,-60}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for the log mean heat exchangers where the temperature difference is the same at both ends: helium at
1 kg/s on each side, inlets at 300 K and at 400 K rising to 420 K. One exchanger has the hot fluid on side 1, the other
the cold fluid, so its heat flow rate is negative.</p>
<p>x[1], x[2]: heat flow rate and side 1 outlet temperature with the hot fluid on side 1. x[3], x[4]: the same with the cold
fluid on side 1.</p>
<p>Status: validated (reference: the effectiveness NTU/(1 + NTU) of a counter flow exchanger with equal heat capacity
rates).</p>
</html>"));
end LMTD_HX_BalancedStreams;
