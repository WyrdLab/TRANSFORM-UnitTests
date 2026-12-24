within TRANSFORMTest.Fluid.TraceSubstances;
model Separators_Fractions "Fractions of three trace substances removed from water, or moved from water to helium"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater(extraPropertiesNames={"A","B","C"});
  package Helium = Modelica.Media.IdealGases.SingleGases.He(extraPropertiesNames={"X","Y"});
  Real s=min(1, 1.25*time) "0 to 1, then constant";
  SI.MassFlowRate m_flow=2 + 2*s;
  parameter Real C[3]={0.1,0.2,0.4} "Trace substances in the water, per kg of water";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water(redeclare package Medium = Water, use_m_flow_in=true, m_flow_in=m_flow, T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.TraceComponents.SimpleSeparator simple(redeclare package Medium = Water, eta={0.25,0,0.9 - 0.8*s}) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out(redeclare package Medium = Water, p=2e5, T=320, nPorts=1) annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_2(redeclare package Medium = Water, use_m_flow_in=true, m_flow_in=m_flow, T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator stripper(redeclare package Medium = Water, redeclare package Medium_carrier = Helium, iSep={3,1}, iCar={2,2}, eta={0.6,0.3*(1 + s)},
    m_flow_sepFluid=0.2*m_flow) "Two substances go to the second one of the helium" annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out_2(redeclare package Medium = Water, p=2e5, T=320, nPorts=1) annotation (Placement(transformation(extent={{80,-30},{60,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_out(redeclare package Medium = Water, p=2e5, T=320, nPorts=1) annotation (Placement(transformation(extent={{80,-100},{60,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T helium(redeclare package Medium = Helium, m_flow=0.05, T=350, C={0.01,0.02}, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT helium_out(redeclare package Medium = Helium, p=1e5, T=350, nPorts=1) annotation (Placement(transformation(extent={{80,-70},{60,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={simple.port_b.C_outflow[1]*m_flow,simple.port_b.C_outflow[3],simple.mC_flows_sep[3],stripper.port_b.C_outflow[1],
        stripper.port_b.C_outflow[2]*m_flow,-stripper.port_b.m_flow,-stripper.port_sepFluid.m_flow*stripper.port_sepFluid.C_outflow[3],stripper.port_b_carrier.C_outflow[1]*m_flow,
        stripper.port_b_carrier.C_outflow[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(water.ports[1], simple.port_a) annotation (Line(points={{-60,40},{-10,40}}, color={0,127,255}));
  connect(simple.port_b, water_out.ports[1]) annotation (Line(points={{10,40},{60,40}}, color={0,127,255}));
  connect(water_2.ports[1], stripper.port_a) annotation (Line(points={{-60,-20},{-30,-20},{-30,-34},{-10,-34}}, color={0,127,255}));
  connect(stripper.port_b, water_out_2.ports[1]) annotation (Line(points={{10,-34},{40,-34},{40,-20},{60,-20}}, color={0,127,255}));
  connect(stripper.port_sepFluid, side_out.ports[1]) annotation (Line(points={{10,-40},{34,-40},{34,-90},{60,-90}}, color={0,127,255}));
  connect(helium.ports[1], stripper.port_a_carrier) annotation (Line(points={{-60,-60},{-30,-60},{-30,-46},{-10,-46}}, color={0,127,255}));
  connect(stripper.port_b_carrier, helium_out.ports[1]) annotation (Line(points={{10,-46},{40,-46},{40,-60},{60,-60}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SimpleSeparator</code> and <code>TraceSeparator</code>: water with three trace substances whose flow rises from 2 to 4 kg/s in 0.8 s.</p>
<p>x[1] to x[3]: flow of the first substance after the simple separator takes 25 % of it, amount of the third one after it takes 90 % falling to 10 %, and the flow that it takes. x[4] to x[9]: a
separator that moves the third substance (60 %) and the first one (30 % rising to 60 %) to the second substance of 0.05 kg/s of helium, while 20 % of the water leaves at the side. x[4]: first substance in the
water after it, x[5]: flow of the second one, which stays. x[6]: water that goes on, x[7]: flow of the third substance with the water that leaves at the side. x[8], x[9]: first substance of the helium,
times the flow rate of the water, and the second one, which adds to what the helium brings;
it is compared at the start and after the change.</p>
<p>Status: validated (reference: balances of the substances by hand).</p>
</html>"));
end Separators_Fractions;
