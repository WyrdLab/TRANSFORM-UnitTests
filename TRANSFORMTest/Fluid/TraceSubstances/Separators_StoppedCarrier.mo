within TRANSFORMTest.Fluid.TraceSubstances;
model Separators_StoppedCarrier "Separators of trace substances while the carrier stops and starts again"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater(extraPropertiesNames={"A","B"});
  package Helium = Modelica.Media.IdealGases.SingleGases.He(extraPropertiesNames={"X","Y"});
  parameter SI.Time t_unit=1;
  Real s=time/t_unit;
  parameter SI.MassFlowRate m_flow=2;
  parameter SI.MassFlowRate m_flow_He=0.05;
  SI.MassFlowRate m_flow_stop=m_flow_He*max(0, max(1 - s/0.405, 2*s - 1.41)) "Zero from 0.405 to 0.705 s";
  parameter Real C[2]={0.1,0.3} "Trace substances in the water, per kg of water";
  parameter Real C_He[2]={0.01,0.02} "Trace substances in the helium that comes in";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water(redeclare package Medium = Water, m_flow=m_flow, T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,50},{-60,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T helium(redeclare package Medium = Helium, use_m_flow_in=true, m_flow_in=m_flow_stop, T=350, C=C_He, nPorts=1)
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator stripper(redeclare package Medium = Water, redeclare package Medium_carrier = Helium, iSep={2}, iCar={1}, eta={0.8}, m_flow_sepFluid=0.1*m_flow)
    "Its carrier stops" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out(redeclare package Medium = Water, p=2e5, T=320, nPorts=2) annotation (Placement(transformation(extent={{80,50},{60,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT helium_out(redeclare package Medium = Helium, p=1e5, T=350, nPorts=1) annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_2(redeclare package Medium = Water, m_flow=m_flow, T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T helium_2(redeclare package Medium = Helium, m_flow=0.4*m_flow_He, T=350, C=C_He, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator stripper_2(redeclare package Medium = Water, redeclare package Medium_carrier = Helium, iSep={2,1}, iCar={1,1}, eta={0.8,0.5}, m_flow_small_carrier=1.6*m_flow_He)
    "A quarter of the flow from which all goes over" annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out_2(redeclare package Medium = Water, p=2e5, T=320, nPorts=2) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT helium_out_2(redeclare package Medium = Helium, p=1e5, T=350, nPorts=1) annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_3(redeclare package Medium = Water, use_m_flow_in=true, m_flow_in=m_flow*max(0, 1 - s/0.505), T=320, C=C, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T helium_3(redeclare package Medium = Helium, m_flow=0, T=350, C=C_He, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-100},{-60,-80}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator stripper_3(redeclare package Medium = Water, redeclare package Medium_carrier = Helium, iSep={2}, iCar={2}, eta={0.8})
    "Its carrier never flows" annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out_3(redeclare package Medium = Water, p=2e5, T=320, nPorts=2) annotation (Placement(transformation(extent={{80,-70},{60,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT helium_out_3(redeclare package Medium = Helium, p=1e5, T=350, nPorts=1) annotation (Placement(transformation(extent={{80,-100},{60,-80}})));
  Real n[2](each start=0, each fixed=true) "Second substance that left with the water, and first one that left with the helium";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={stripper.port_b.C_outflow[2],m_flow_stop*stripper.port_b_carrier.C_outflow[1],n[1],n[2],stripper_2.port_b.C_outflow[2],
        stripper_2.port_b_carrier.C_outflow[1],stripper_3.port_b.C_outflow[2],stripper_3.port_b_carrier.C_outflow[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(n) = {m_flow*stripper.port_b.C_outflow[2],m_flow_stop*stripper.port_b_carrier.C_outflow[1]};
  connect(water.ports[1], stripper.port_a) annotation (Line(points={{-60,60},{-30,60},{-30,56},{-10,56}}, color={0,127,255}));
  connect(helium.ports[1], stripper.port_a_carrier) annotation (Line(points={{-60,30},{-30,30},{-30,44},{-10,44}}, color={0,127,255}));
  connect(stripper.port_b, water_out.ports[1]) annotation (Line(points={{10,56},{40,56},{40,60},{60,60}}, color={0,127,255}));
  connect(stripper.port_sepFluid, water_out.ports[2]) annotation (Line(points={{10,50},{40,50},{40,60},{60,60}}, color={0,127,255}));
  connect(stripper.port_b_carrier, helium_out.ports[1]) annotation (Line(points={{10,44},{30,44},{30,30},{60,30}}, color={0,127,255}));
  connect(water_2.ports[1], stripper_2.port_a) annotation (Line(points={{-60,0},{-30,0},{-30,-4},{-10,-4}}, color={0,127,255}));
  connect(helium_2.ports[1], stripper_2.port_a_carrier) annotation (Line(points={{-60,-30},{-30,-30},{-30,-16},{-10,-16}}, color={0,127,255}));
  connect(stripper_2.port_b, water_out_2.ports[1]) annotation (Line(points={{10,-4},{40,-4},{40,0},{60,0}}, color={0,127,255}));
  connect(stripper_2.port_sepFluid, water_out_2.ports[2]) annotation (Line(points={{10,-10},{40,-10},{40,0},{60,0}}, color={0,127,255}));
  connect(stripper_2.port_b_carrier, helium_out_2.ports[1]) annotation (Line(points={{10,-16},{30,-16},{30,-30},{60,-30}}, color={0,127,255}));
  connect(water_3.ports[1], stripper_3.port_a) annotation (Line(points={{-60,-60},{-30,-60},{-30,-64},{-10,-64}}, color={0,127,255}));
  connect(helium_3.ports[1], stripper_3.port_a_carrier) annotation (Line(points={{-60,-90},{-30,-90},{-30,-76},{-10,-76}}, color={0,127,255}));
  connect(stripper_3.port_b, water_out_3.ports[1]) annotation (Line(points={{10,-64},{40,-64},{40,-60},{60,-60}}, color={0,127,255}));
  connect(stripper_3.port_sepFluid, water_out_3.ports[2]) annotation (Line(points={{10,-70},{40,-70},{40,-60},{60,-60}}, color={0,127,255}));
  connect(stripper_3.port_b_carrier, helium_out_3.ports[1]) annotation (Line(points={{10,-76},{30,-76},{30,-90},{60,-90}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TraceSeparator</code> while the carrier does not flow: 2 kg/s of water with two trace substances and helium whose flow falls from 0.05 kg/s to zero at 0.405 s, stays there until 0.705 s
and rises again to 0.0295 kg/s.</p>
<p>x[1]: second substance in the water after a separator that moves 80 % of it, and nothing while the helium stands still. x[2]: flow of the first substance with the helium after it.
x[3], x[4]: what has left with the water and with the helium; together what came in. x[5], x[6]: second substance in the water and first one in the helium after a separator whose helium flows at a quarter of
<code>m_flow_small_carrier</code>, so that 5/32 of the fractions 0.8 and 0.5 of two substances go over. x[7], x[8]: the second substances in
water and helium after a separator whose helium never flows, while the water stops too at 0.505 s: what each brings.</p>
<p>Status: validated (reference: balances of the substances by hand).</p>
</html>"));
end Separators_StoppedCarrier;
