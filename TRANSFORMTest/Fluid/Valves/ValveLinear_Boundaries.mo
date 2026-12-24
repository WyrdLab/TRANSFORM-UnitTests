within TRANSFORMTest.Fluid.Valves;
model ValveLinear_Boundaries "Linear valves between boundaries with a given density, flow in both directions"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.SimpleAir(extraPropertiesNames={"A"});
  package Water = Modelica.Media.Water.StandardWater;
  TRANSFORM.Fluid.BoundaryConditions.FixedBoundary air(redeclare package Medium = Air, use_p=false, d=2.5, T=350, C={0.3}, nPorts=1) "Pressure from density and temperature"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.Valves.ValveLinear valve_air(redeclare package Medium = Air, dp_nominal=5e4, m_flow_nominal=3) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_out(redeclare package Medium = Air, use_p_in=true, T=290, C={0.7}, nPorts=1)
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.FixedBoundary steam(redeclare package Medium = Water, use_p=false, d=5, use_T=false, h=2.6e6, nPorts=1) "Pressure from density and enthalpy"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.Valves.ValveLinear valve_steam(redeclare package Medium = Water, dp_nominal=2e5, m_flow_nominal=7) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.FixedBoundary steam_out(redeclare package Medium = Water, p=6e5, use_T=false, h=2.9e6, nPorts=1)
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  Modelica.Blocks.Sources.Ramp opening(height=-0.8, duration=1, offset=0.9) annotation (Placement(transformation(extent={{-40,70},{-20,90}})));
  Real C=actualStream(valve_air.port_a.C_outflow[1]) "Trace substance in the passing air";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={air.ports[1].p*opening.y,valve_air.m_flow,C,steam.ports[1].p*opening.y,valve_steam.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  air_out.p_in = 1e5 + 3e5*time;
  connect(opening.y, valve_air.opening) annotation (Line(points={{-19,80},{0,80},{0,48}}, color={0,0,127}));
  connect(opening.y, valve_steam.opening) annotation (Line(points={{-19,80},{20,80},{20,-20},{0,-20},{0,-32}}, color={0,0,127}));
  connect(air.ports[1], valve_air.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(valve_air.port_b, air_out.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  connect(steam.ports[1], valve_steam.port_a) annotation (Line(points={{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(valve_steam.port_b, steam_out.ports[1]) annotation (Line(points={{10,-40},{40,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ValveLinear</code> and <code>FixedBoundary</code>. The valves close from 90 to 10 %.</p>
<p>x[1]: pressure of a boundary of air with the density 2.5 kg/m3 at 350 K, times the opening. x[2]: mass flow rate from it to a pressure that rises from 1 to 4 bar, so that it
turns; x[3]: trace substance in the passing air. x[4]: pressure of a boundary of wet steam with the density 5 kg/m3 and 2600 kJ/kg, times the opening. x[5]: mass flow rate from it to a boundary at 6 bar.</p>
<p>Status: validated (reference: ideal gas law by hand, IAPWS-IF97 outside Modelica for the steam; flow in proportion to pressure drop and opening).</p>
</html>"));
end ValveLinear_Boundaries;
