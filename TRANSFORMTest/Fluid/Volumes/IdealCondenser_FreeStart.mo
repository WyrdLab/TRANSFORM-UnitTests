within TRANSFORMTest.Fluid.Volumes;
model IdealCondenser_FreeStart "Condensers at a given pressure with the default free start"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  TRANSFORM.Fluid.Volumes.IdealCondenser high(redeclare package Medium = Medium, p=3.4e6, V_total=10, V_liquid_start=5, set_m_flow=false,
    massDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial) "At 34 bar" annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam(redeclare package Medium = Medium, p=3.6e6, h=2.8e6, nPorts=1) annotation (Placement(transformation(extent={{-200,40},{-180,60}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_1(redeclare package Medium = Medium, R=1e4) annotation (Placement(transformation(extent={{-170,40},{-150,60}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume header(redeclare package Medium = Medium, p_start=3.55e6, use_T_start=false, h_start=2.8e6) "Steam volume in front of the condenser"
    annotation (Placement(transformation(extent={{-140,40},{-120,60}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_2(redeclare package Medium = Medium, R=1e4) annotation (Placement(transformation(extent={{-110,40},{-90,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain(redeclare package Medium = Medium, m_flow=-7, h=2e5, nPorts=1) annotation (Placement(transformation(extent={{-20,-60},{-40,-40}})));
  TRANSFORM.Fluid.Volumes.IdealCondenser low(redeclare package Medium = Medium, p=2e4, V_total=8, set_m_flow=true,
    massDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial) "At 0.2 bar, with the default start of the liquid" annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam_2(redeclare package Medium = Medium, m_flow=3, h=2.6e6, nPorts=1) annotation (Placement(transformation(extent={{0,40},{20,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain_2(redeclare package Medium = Medium, p=2e4, h=2e5, nPorts=1) annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={(high.V_liquid - m_net/(812.0908 - 17.01797))*(1 + 0.01*time),(high.m_total - m_net)*(1 + 0.01*time),low.V_liquid*(1 + 0.01*time),low.m_total*(1 + 0.01*time)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  SI.Mass m_net(start=0, fixed=true) "Steam that entered less liquid that left";
equation
  der(m_net) = high.port_a.m_flow + high.port_b.m_flow;
  connect(steam.ports[1], resistance_1.port_a) annotation (Line(points={{-180,50},{-167,50}}, color={0,127,255}));
  connect(resistance_1.port_b, header.port_a) annotation (Line(points={{-153,50},{-136,50}}, color={0,127,255}));
  connect(header.port_b, resistance_2.port_a) annotation (Line(points={{-124,50},{-107,50}}, color={0,127,255}));
  connect(resistance_2.port_b, high.port_a) annotation (Line(points={{-93,50},{-57,50},{-57,7}}, color={0,127,255}));
  connect(high.port_b, drain.ports[1]) annotation (Line(points={{-50,-8},{-50,-50},{-40,-50}}, color={0,127,255}));
  connect(steam_2.ports[1], low.port_a) annotation (Line(points={{20,50},{43,50},{43,7}}, color={0,127,255}));
  connect(low.port_b, drain_2.ports[1]) annotation (Line(points={{50,-8},{50,-50},{80,-50}}, color={0,127,255}));
  annotation (Diagram(coordinateSystem(extent={{-200,-100},{100,100}})), experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start of <code>IdealCondenser</code> with <code>massDynamics = DynamicFreeInitial</code>: a tool must start it with <code>V_liquid_start</code>, whichever variable it takes as the state.</p>
<p>x[1], x[2]: at 34 bar, 5 of 10 m3 are liquid at the start, steam comes from a volume over a resistance and 7 kg/s are drained: volume of the liquid and total mass, both without what the flows
added since the start, so that the start values remain, times (1 + time/100 s). x[3], x[4]: at 0.2 bar, with the default start value (15 % of the volume) and a drain that takes what enters: volume of the
liquid and total mass, times (1 + time/100 s).</p>
<p>Status: validated (reference: mass balance by hand, densities of saturated water and steam of IAPWS-IF97).</p>
</html>"));
end IdealCondenser_FreeStart;
