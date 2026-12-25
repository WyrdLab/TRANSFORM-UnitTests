within TRANSFORMTest.Fluid.Sensors;
model Sensors_ZeroFlow "One port and relative sensors do not disturb the fluid around them, also when it stops and flows back"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater(extraPropertiesNames={"A"});
  parameter SI.Pressure p=5e5;
  Real s=if time < 1 then 1 - time elseif time < 2 then 0 else 2 - time "1 to 0, a rest, then 0 to -1";
  // At rest any mixture of the streams at a node is allowed, so all streams of one node then have the same state.
  Real w=abs(s) "Weight of the different states of the streams";
  // A line with a single source
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=2*s, use_T_in=true, T_in=390 - 40*w, use_C_in=true, C_in={3e-3 - 1e-3*w}, nPorts=1)
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.Fluid.Sensors.SpecificEnthalpyTwoPort line(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-20,50},{0,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=p, use_T_in=true, T_in=390 + 30*w, use_C_in=true, C_in={3e-3 + 1e-3*w}, nPorts=1) annotation (Placement(transformation(extent={{60,50},{40,70}})));
  TRANSFORM.Fluid.Sensors.SpecificEnthalpy h(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Fluid.Sensors.TraceSubstances C(redeclare package Medium = Medium, substanceName="A") annotation (Placement(transformation(extent={{-50,80},{-30,100}})));
  // Three streams, which all stop
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_1(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=s, use_T_in=true, T_in=360 - 30*w, nPorts=1)
    annotation (Placement(transformation(extent={{-100,0},{-80,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_2(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=2.5*s, use_T_in=true, T_in=360 + 20*w, nPorts=1)
    annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  TRANSFORM.Fluid.Sensors.SpecificEnthalpyTwoPort outlet(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_2(redeclare package Medium = Medium, p=p, use_T_in=true, T_in=360 + 40*w, nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.Sensors.Temperature T(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-50,-20},{-30,-40}})));
  // Four streams, which do not stop
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_3(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=1.5 + s, T=330, C={1e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{-100,-70},{-80,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_4(redeclare package Medium = Medium, m_flow=1, T=360, C={3e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_5(redeclare package Medium = Medium, m_flow=0.5, T=410, C={7e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{0,-110},{-20,-90}})));
  TRANSFORM.Fluid.Sensors.SpecificEnthalpyTwoPort outlet_2(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{0,-80},{20,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_3(redeclare package Medium = Medium, p=p, T=300, nPorts=1) annotation (Placement(transformation(extent={{60,-80},{40,-60}})));
  TRANSFORM.Fluid.Sensors.TraceSubstances C_2(redeclare package Medium = Medium, substanceName="A") annotation (Placement(transformation(extent={{-70,-60},{-50,-40}})));
  TRANSFORM.Fluid.Sensors.RelativeTemperature dT(redeclare package Medium = Medium) "Between the node of three and the line" annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={line.h_out,h.h_out,C.C,outlet.h_out,T.T,dT.T_rel,outlet_2.h_out,C_2.C})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], line.port_a) annotation (Line(points={{-80,60},{-20,60}}, color={0,127,255}));
  connect(line.port_b, sink.ports[1]) annotation (Line(points={{0,60},{40,60}}, color={0,127,255}));
  connect(h.port, line.port_a) annotation (Line(points={{-60,80},{-60,60},{-20,60}}, color={0,127,255}));
  connect(C.port, line.port_a) annotation (Line(points={{-40,80},{-40,60},{-20,60}}, color={0,127,255}));
  connect(in_1.ports[1], outlet.port_a) annotation (Line(points={{-80,10},{-40,10},{-40,0},{0,0}}, color={0,127,255}));
  connect(in_2.ports[1], outlet.port_a) annotation (Line(points={{-80,-20},{-60,-20},{-60,0},{0,0}}, color={0,127,255}));
  connect(outlet.port_b, sink_2.ports[1]) annotation (Line(points={{20,0},{40,0}}, color={0,127,255}));
  connect(T.port, outlet.port_a) annotation (Line(points={{-40,-20},{-40,0},{0,0}}, color={0,127,255}));
  connect(in_3.ports[1], outlet_2.port_a) annotation (Line(points={{-80,-60},{-40,-60},{-40,-70},{0,-70}}, color={0,127,255}));
  connect(in_4.ports[1], outlet_2.port_a) annotation (Line(points={{-80,-90},{-40,-90},{-40,-70},{0,-70}}, color={0,127,255}));
  connect(in_5.ports[1], outlet_2.port_a) annotation (Line(points={{-20,-100},{-40,-100},{-40,-70},{0,-70}}, color={0,127,255}));
  connect(outlet_2.port_b, sink_3.ports[1]) annotation (Line(points={{20,-70},{40,-70}}, color={0,127,255}));
  connect(C_2.port, outlet_2.port_a) annotation (Line(points={{-60,-60},{-60,-70},{0,-70}}, color={0,127,255}));
  connect(dT.port_a, outlet.port_a) annotation (Line(points={{-10,30},{-20,30},{-20,0},{0,0}}, color={0,127,255}));
  connect(dT.port_b, line.port_b) annotation (Line(points={{10,30},{20,30},{20,60},{0,60}}, color={0,127,255}));
  annotation (experiment(StopTime=3, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the one port and the relative sensors of <code>TRANSFORM.Fluid.Sensors</code>: they take no fluid, so they must not change what others
see at the same connection. Water of 5 bar flows forward until 1 s, rests until 2 s and flows back. Its temperatures at the start and the end are given below. As the flow
stops, all streams that meet at a node come to one state, 390 K in the line and 360 K at the node of three.</p>
<p>x[1] to x[3]: a line between a source of 350 K and a boundary of 420 K: specific enthalpy that a two port sensor shows, specific enthalpy and trace
substance that two one port sensors at the connection of the source show. x[4], x[5]: two sources of 330 and 380 K and a boundary of 400 K at one node:
specific enthalpy towards the boundary, temperature at the node. x[6]: temperature of that node less that of the line at its boundary, from a relative
sensor. x[7], x[8]: three sources and an outlet at one node that never stop: specific enthalpy at the outlet and trace substance at the node.</p>
<p>At rest the mixture of different streams would not be defined. With one state for all of them the sensors must show just this state.</p>
<p>Status: validated (reference: balances of energy and of the trace substance at each node, by hand, with IAPWS-IF97 outside Modelica).</p>
</html>"));
end Sensors_ZeroFlow;
