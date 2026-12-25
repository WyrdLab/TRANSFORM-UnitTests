within TRANSFORMTest.Fluid.Volumes;
model IdealCondenser_Filling "Condensers at a given pressure with a drain that is too small, and with one that follows the steam"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p=2e4 "Pressure of the condensers";
  inner Modelica.Fluid.System system;
  TRANSFORM.Fluid.Volumes.IdealCondenser filling(redeclare package Medium = Medium, p=p, V_total=8, V_liquid_start=1.5, set_m_flow=false,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam(redeclare package Medium = Medium, m_flow=12, h=2.60895e6, nPorts=1) "Saturated steam" annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain(redeclare package Medium = Medium, m_flow=-7, h=2e5, nPorts=1) annotation (Placement(transformation(extent={{-20,-60},{-40,-40}})));
  TRANSFORM.Fluid.Volumes.IdealCondenser level(redeclare package Medium = Medium, p=p, V_total=8, V_liquid_start=1.5, set_m_flow=true,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam_2(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=12*(1 - 0.005*time), h=2.4e6, nPorts=1) "Wet steam"
    annotation (Placement(transformation(extent={{0,40},{20,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain_2(redeclare package Medium = Medium, p=p, h=2e5, nPorts=1) annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
  TRANSFORM.Fluid.Volumes.IdealCondenser vapor(redeclare package Medium = Medium, p=p, V_total=500, V_liquid_start=20, set_m_flow=false,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Large vapor space" annotation (Placement(transformation(extent={{140,-10},{160,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam_3(redeclare package Medium = Medium, m_flow=0.5, use_h_in=true, h_in=2.7e6 + 4e3*time, nPorts=1) "Superheated steam that gets hotter"
    annotation (Placement(transformation(extent={{100,40},{120,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain_3(redeclare package Medium = Medium, m_flow=-0.3, h=2e5, nPorts=1) annotation (Placement(transformation(extent={{180,-60},{160,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={filling.V_liquid,filling.Q_total*(1 + 0.01*time),filling.m_total,level.Q_total,-level.port_b.m_flow*actualStream(level.port_b.h_outflow),vapor.Q_total,
        vapor.E})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam.ports[1], filling.port_a) annotation (Line(points={{-80,50},{-57,50},{-57,7}}, color={0,127,255}));
  connect(filling.port_b, drain.ports[1]) annotation (Line(points={{-50,-8},{-50,-50},{-40,-50}}, color={0,127,255}));
  connect(steam_2.ports[1], level.port_a) annotation (Line(points={{20,50},{43,50},{43,7}}, color={0,127,255}));
  connect(level.port_b, drain_2.ports[1]) annotation (Line(points={{50,-8},{50,-50},{80,-50}}, color={0,127,255}));
  connect(steam_3.ports[1], vapor.port_a) annotation (Line(points={{120,50},{143,50},{143,7}}, color={0,127,255}));
  connect(vapor.port_b, drain_3.ports[1]) annotation (Line(points={{150,-8},{150,-50},{160,-50}}, color={0,127,255}));
  annotation (Diagram(coordinateSystem(extent={{-100,-100},{200,100}})), experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>IdealCondenser</code> at 0.2 bar in a vessel of 8 m3.</p>
<p>x[1] to x[3]: saturated steam enters with 12 kg/s and 7 kg/s of liquid is drained, so the vessel fills: liquid volume, heat flow rate times (1 + time/100 s), and total mass. The heat flow rate also
condenses the steam that the rising liquid displaces. x[4], x[5]: with <code>set_m_flow = true</code> the drain takes what enters, wet steam whose flow falls from 12 to 6 kg/s: heat flow rate, and enthalpy flow
rate of the drain. x[6], x[7]: superheated steam whose specific enthalpy rises from 2.7 to 3.1 MJ/kg enters a vessel of 500 m3 with 0.5 kg/s, 0.3 kg/s are drained: heat flow rate, and internal energy of the
liquid and the saturated vapor in the vessel.</p>
<p>Status: validated (reference: balances of mass and energy by hand, saturated water and steam of IAPWS-IF97).</p>
</html>"));
end IdealCondenser_Filling;
