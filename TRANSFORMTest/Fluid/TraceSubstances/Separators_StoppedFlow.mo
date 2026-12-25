within TRANSFORMTest.Fluid.TraceSubstances;
model Separators_StoppedFlow "Separators of trace substances while the water stops and starts again"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater(extraPropertiesNames={"A","B"});
  package Helium = Modelica.Media.IdealGases.SingleGases.He(extraPropertiesNames={"X","Y"});
  parameter SI.Time t_unit=1;
  Real s=time/t_unit;
  SI.MassFlowRate m_flow=max(0, max(2 - 5*s, 4*s - 2.8)) "Zero from 0.4 to 0.7 s";
  parameter SI.MassFlowRate m_flow_He=0.05;
  parameter Real C[2]={0.1,0.3} "Trace substances in the water, per kg of water";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water(redeclare package Medium = Water, use_m_flow_in=true, m_flow_in=m_flow, T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.TraceComponents.SimpleSeparator simple(redeclare package Medium = Water, eta={0.25,0.6}) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out(redeclare package Medium = Water, p=2e5, T=320, nPorts=1) annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_2(redeclare package Medium = Water, use_m_flow_in=true, m_flow_in=m_flow, T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator stripper(redeclare package Medium = Water, redeclare package Medium_carrier = Helium, iSep={2}, iCar={1}, eta={0.8}, m_flow_sepFluid=0.1*m_flow)
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out_2(redeclare package Medium = Water, p=2e5, T=320, nPorts=1) annotation (Placement(transformation(extent={{80,-30},{60,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_out(redeclare package Medium = Water, p=2e5, T=320, nPorts=1) annotation (Placement(transformation(extent={{80,-100},{60,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T helium(redeclare package Medium = Helium, m_flow=m_flow_He, T=350, C={0.01,0.02}, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT helium_out(redeclare package Medium = Helium, p=1e5, T=350, nPorts=1) annotation (Placement(transformation(extent={{80,-70},{60,-50}})));
  Real n[2](each start=0, each fixed=true) "Second substance taken from the water, and the first of the helium that left";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={simple.port_b.C_outflow[2],n[1],stripper.port_b.C_outflow[2],stripper.port_b_carrier.C_outflow[1],n[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(n) = {simple.mC_flows_sep[2],m_flow_He*stripper.port_b_carrier.C_outflow[1]};
  connect(water.ports[1], simple.port_a) annotation (Line(points={{-60,40},{-10,40}}, color={0,127,255}));
  connect(simple.port_b, water_out.ports[1]) annotation (Line(points={{10,40},{60,40}}, color={0,127,255}));
  connect(water_2.ports[1], stripper.port_a) annotation (Line(points={{-60,-20},{-30,-20},{-30,-34},{-10,-34}}, color={0,127,255}));
  connect(stripper.port_b, water_out_2.ports[1]) annotation (Line(points={{10,-34},{40,-34},{40,-20},{60,-20}}, color={0,127,255}));
  connect(stripper.port_sepFluid, side_out.ports[1]) annotation (Line(points={{10,-40},{34,-40},{34,-90},{60,-90}}, color={0,127,255}));
  connect(helium.ports[1], stripper.port_a_carrier) annotation (Line(points={{-60,-60},{-30,-60},{-30,-46},{-10,-46}}, color={0,127,255}));
  connect(stripper.port_b_carrier, helium_out.ports[1]) annotation (Line(points={{10,-46},{40,-46},{40,-60},{60,-60}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SimpleSeparator</code> and <code>TraceSeparator</code> without flow: water with two trace substances whose flow falls from 2 kg/s to zero at 0.4 s, stays there until 0.7 s
and rises again to 1.2 kg/s.</p>
<p>x[1]: second substance in the water after the simple separator, which takes 60 % of it. x[2]: what it has taken. x[3]: the same substance after a separator that moves 80 % of it to the first
substance of 0.05 kg/s of helium. x[4]: first substance in the helium, which without water is what the helium brings. x[5]: what has left with the helium.</p>
<p>Status: validated (reference: balances of the substances by hand).</p>
</html>"));
end Separators_StoppedFlow;
