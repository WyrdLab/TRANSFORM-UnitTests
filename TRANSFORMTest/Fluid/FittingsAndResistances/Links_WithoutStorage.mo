within TRANSFORMTest.Fluid.FittingsAndResistances;
model Links_WithoutStorage "Links that split, join or pass on a flow, forward and backward"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater(extraPropertiesNames={"A"});
  Real f=1 - 2*time "1 to -1";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph one(redeclare package Medium = Medium, p=2e5, h=4e5, C={0.2}, nPorts=1) "One of 3.5 equal streams"
    annotation (Placement(transformation(extent={{-100,30},{-80,50}})));
  TRANSFORM.Fluid.Pipes.parallelFlow parallel(redeclare package Medium = Medium, nParallel=3.5) annotation (Placement(transformation(extent={{-50,30},{-70,50}})));
  TRANSFORM.Fluid.Machines.Pump_PressureBooster pump(redeclare package Medium = Medium, use_input=true) "Sets the pressure at its outlet"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1e4) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Machines.ReverseVapourEnthalpy vapor(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{20,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(redeclare package Medium = Medium, p=8e5, h=5e5, C={0.9}, nPorts=1) annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h side_1(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=2*f, h=4e5, C={0.2}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h side_2(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=0.5*f, h=9e5, C={0.7}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.FittingsAndResistances.MultiPort join(redeclare package Medium = Medium, nPorts_b=2) annotation (Placement(transformation(extent={{4,-50},{-4,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain(redeclare package Medium = Medium, p=5e5, h=7e5, C={0.6}, nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={one.ports[1].m_flow,pump.port_b.m_flow,actualStream(pump.port_b.h_outflow),actualStream(pump.port_a.C_outflow[1]),
        actualStream(vapor.port_b.h_outflow),join.port_a.m_flow,actualStream(join.port_a.h_outflow),actualStream(join.port_a.C_outflow[1]),actualStream(side_2.ports[1].h_outflow)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  pump.in_p = 8e5 + 3e4*f;
  connect(one.ports[1], parallel.port_n) annotation (Line(points={{-80,40},{-70,40}}, color={0,127,255}));
  connect(parallel.port_1, pump.port_a) annotation (Line(points={{-50,40},{-40,40}}, color={0,127,255}));
  connect(pump.port_b, resistance.port_a) annotation (Line(points={{-20,40},{-7,40}}, color={0,127,255}));
  connect(resistance.port_b, vapor.port_a) annotation (Line(points={{7,40},{20,40}}, color={0,127,255}));
  connect(vapor.port_b, sink.ports[1]) annotation (Line(points={{40,40},{60,40}}, color={0,127,255}));
  connect(side_1.ports[1], join.ports_b[1]) annotation (Line(points={{-40,-20},{-20,-20},{-20,-40},{-4,-40}}, color={0,127,255}));
  connect(side_2.ports[1], join.ports_b[2]) annotation (Line(points={{-40,-60},{-20,-60},{-20,-40},{-4,-40}}, color={0,127,255}));
  connect(join.port_a, drain.ports[1]) annotation (Line(points={{4,-40},{40,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>parallelFlow</code>, <code>Pump_PressureBooster</code>, <code>ReverseVapourEnthalpy</code> and <code>MultiPort</code>. The pressure at the
outlet of the pump falls from 8.3 to 7.7 bar and the boundary behind a resistance is at 8 bar, so the flow turns at 0.5 s.</p>
<p>x[1]: mass flow rate of one of 3.5 equal streams, x[2]: that of all at the pump outlet. x[3]: specific enthalpy of the water that passes the pump: 400 kJ/kg forward and that of saturated steam at 8 bar
backward, x[4]: its trace substance, x[5]: specific enthalpy at the boundary, where 500 kJ/kg comes back. x[6] to x[8]: flow rate, specific enthalpy and trace substance where two streams of 2 and 0.5 kg/s join
or, backward, split; x[9]: specific enthalpy at the end of the second one.</p>
<p>Status: validated (reference: balances of mass, energy and the trace substance by hand, saturated steam of IAPWS-IF97).</p>
</html>"));
end Links_WithoutStorage;
