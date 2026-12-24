within TRANSFORMTest.Fluid.Sensors;
model Sensors_WaterWithTraces "Sensors in water with two trace substances, flow in both directions"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater(extraPropertiesNames={"A","B"});
  SI.MassFlowRate m_flow=2 - 4*time "2 to -2 kg/s";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T warm(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=m_flow, T=350, C={1e-3,2e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.Sensors.PressureTemperatureTwoPort pT(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-74,-10},{-54,10}})));
  TRANSFORM.Fluid.Sensors.SpecificEnthalpyTwoPort h(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Sensors.SpecificEntropyTwoPort s(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-26,-10},{-6,10}})));
  TRANSFORM.Fluid.Sensors.TraceSubstancesTwoPort trace(redeclare package Medium = Medium, substanceName="B") annotation (Placement(transformation(extent={{-2,-10},{18,10}})));
  TRANSFORM.Fluid.Sensors.TraceSubstancesTwoPort_multi traces(redeclare package Medium = Medium, m_flow_small=0.5) "In a line of its own" annotation (Placement(transformation(extent={{-10,-100},{10,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T warm_2(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=m_flow, T=350, C={1e-3,2e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-100},{-40,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot_2(redeclare package Medium = Medium, p=5e5, T=420, C={5e-3,4e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{60,-100},{40,-80}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=2.5e4) annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  TRANSFORM.Fluid.Sensors.RelativePressure p_rel(redeclare package Medium = Medium) "Along the resistance" annotation (Placement(transformation(extent={{50,20},{70,40}})));
  TRANSFORM.Fluid.Sensors.Density d(redeclare package Medium = Medium) "Between the two port sensors and the resistance" annotation (Placement(transformation(extent={{30,-40},{50,-20}})));
  TRANSFORM.Fluid.Sensors.SpecificEnthalpy h_1(redeclare package Medium = Medium) "At the same place" annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot(redeclare package Medium = Medium, p=5e5, T=420, C={5e-3,4e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={pT.p,pT.T,h.h_out,s.s,trace.C,traces.C[1],p_rel.p_rel,d.d,h_1.h_out})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(warm.ports[1], pT.port_a) annotation (Line(points={{-80,0},{-74,0}}, color={0,127,255}));
  connect(pT.port_b, h.port_a) annotation (Line(points={{-54,0},{-50,0}}, color={0,127,255}));
  connect(h.port_b, s.port_a) annotation (Line(points={{-30,0},{-26,0}}, color={0,127,255}));
  connect(s.port_b, trace.port_a) annotation (Line(points={{-6,0},{-2,0}}, color={0,127,255}));
  connect(trace.port_b, resistance.port_a) annotation (Line(points={{18,0},{53,0}}, color={0,127,255}));
  connect(warm_2.ports[1], traces.port_a) annotation (Line(points={{-40,-90},{-10,-90}}, color={0,127,255}));
  connect(traces.port_b, hot_2.ports[1]) annotation (Line(points={{10,-90},{40,-90}}, color={0,127,255}));
  connect(resistance.port_b, hot.ports[1]) annotation (Line(points={{67,0},{80,0}}, color={0,127,255}));
  connect(p_rel.port_a, resistance.port_a) annotation (Line(points={{50,30},{46,30},{46,0},{53,0}}, color={0,127,255}));
  connect(p_rel.port_b, resistance.port_b) annotation (Line(points={{70,30},{74,30},{74,0},{67,0}}, color={0,127,255}));
  connect(d.port, trace.port_b) annotation (Line(points={{40,-40},{46,-40},{46,0},{18,0}}, color={0,127,255}));
  connect(h_1.port, trace.port_b) annotation (Line(points={{40,-70},{46,-70},{46,0},{18,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for sensors in water with two trace substances. Water of 350 K flows to a boundary at 5 bar; the flow falls from 2 to -2 kg/s, so after 0.5 s water of 420 K
with other traces comes back. A resistance in proportion to the flow sits between the sensors and the boundary.</p>
<p>x[1] to x[4]: pressure, temperature, specific enthalpy and specific entropy of the passing water. x[5]: second trace substance, x[6]: the first one in a line
of its own, where the sensor changes smoothly between both sides within 0.5 kg/s. x[7]: pressure difference along the resistance. x[8], x[9]: density and specific enthalpy from one port sensors.</p>
<p>Status: validated (reference: state of the boundary the water comes from, IAPWS-IF97 outside Modelica).</p>
</html>"));
end Sensors_WaterWithTraces;
