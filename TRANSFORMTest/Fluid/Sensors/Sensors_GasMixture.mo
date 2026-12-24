within TRANSFORMTest.Fluid.Sensors;
model Sensors_GasMixture "Sensors in a flue gas next to a junction, flow in both directions"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.IdealGases.MixtureGases.FlueGasSixComponents "N2, H2, CO, O2, H2O and CO2";
  SI.MassFlowRate m_flow=2 - 4*time "2 to -2 kg/s";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T first(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=m_flow, T=400,
    X={0.7,0.01,0.01,0.05,0.08,0.15}, nPorts=1) annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T side(redeclare package Medium = Medium, m_flow=0.5, T=400,
    X={0.5,0.02,0.03,0.1,0.15,0.2}, nPorts=1) annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  TRANSFORM.Fluid.Sensors.MassFlowRate m(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  TRANSFORM.Fluid.Sensors.MassFractionsTwoPort_multi Xi(redeclare package Medium = Medium) annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.Sensors.MassFractions oxygen(redeclare package Medium = Medium, substanceName=Medium.substanceNames[4]) "At the junction"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  TRANSFORM.Fluid.Sensors.Density d(redeclare package Medium = Medium) "At the junction" annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Fluid.Sensors.PressureTemperature pT(redeclare package Medium = Medium) "At the junction" annotation (Placement(transformation(extent={{20,20},{40,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1.5e4) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.Sensors.PressureTemperature pT_b(redeclare package Medium = Medium) "Behind the resistance" annotation (Placement(transformation(extent={{60,20},{80,40}})));
  TRANSFORM.Fluid.Sensors.Density d_b(redeclare package Medium = Medium) "Behind the resistance" annotation (Placement(transformation(extent={{60,-40},{80,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT last(redeclare package Medium = Medium, p=1.2e5, T=500,
    X={0.76,0.005,0.005,0.2,0.01,0.02}, nPorts=1) annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={m.m_flow,Xi.Xi[1],Xi.Xi[5],oxygen.Xi,d.d,pT.p,pT.T,pT_b.T,d_b.d})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(first.ports[1], m.port_a) annotation (Line(points={{-80,0},{-70,0}}, color={0,127,255}));
  connect(m.port_b, Xi.port_a) annotation (Line(points={{-50,0},{-40,0}}, color={0,127,255}));
  connect(Xi.port_b, resistance.port_a) annotation (Line(points={{-20,0},{43,0}}, color={0,127,255}));
  connect(side.ports[1], resistance.port_a) annotation (Line(points={{-20,-50},{10,-50},{10,0},{43,0}}, color={0,127,255}));
  connect(oxygen.port, resistance.port_a) annotation (Line(points={{-10,20},{-10,0},{43,0}}, color={0,127,255}));
  connect(d.port, resistance.port_a) annotation (Line(points={{10,20},{10,0},{43,0}}, color={0,127,255}));
  connect(pT.port, resistance.port_a) annotation (Line(points={{30,20},{30,0},{43,0}}, color={0,127,255}));
  connect(resistance.port_b, last.ports[1]) annotation (Line(points={{57,0},{80,0}}, color={0,127,255}));
  connect(pT_b.port, resistance.port_b) annotation (Line(points={{70,20},{70,0},{57,0}}, color={0,127,255}));
  connect(d_b.port, resistance.port_b) annotation (Line(points={{70,-40},{57,-40},{57,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for sensors in a gas mixture. Flue gas of 400 K and 0.5 kg/s from the side joins a stream that falls from 2 to -2 kg/s; behind the junction the flow
turns at 0.625 s, and after that gas of 500 K and other composition comes back from the boundary at 1.2 bar.</p>
<p>x[1]: mass flow rate, x[2], x[3]: nitrogen and steam in the first stream before it joins. x[4] to x[7]: oxygen, density, pressure and temperature at the junction, where the sensors show the mixture of
all gas that arrives. x[8], x[9]: temperature and density behind a resistance.</p>
<p>Status: validated (reference: balances of mass and substances and the ideal gas law, by hand; temperature of the mixture in the reversed flow from the
heat capacities of NASA's tables).</p>
</html>"));
end Sensors_GasMixture;
