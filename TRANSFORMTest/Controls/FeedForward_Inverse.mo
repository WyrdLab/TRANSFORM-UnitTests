within TRANSFORMTest.Controls;
model FeedForward_Inverse "Valve opening and pump speed calculated from a wanted flow"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  TRANSFORM.Controls.FeedForward.getOpening_ValveIncompressible opening(
    dp_nom=4e5,
    m_flow_nom=25,
    d_nom=950,
    dp=(6 - 5*s)*1e5,
    m_flow_ref=5 + 6*s,
    d=900) "Flow coefficient from the nominal point, default regularization" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Controls.FeedForward.getOpening_ValveIncompressible opening_reversed(
    CvData=Modelica.Fluid.Types.CvTypes.Kv,
    Kv=30,
    dp_nom=1e5,
    b=1e-9,
    redeclare function valveCharacteristic = Modelica.Fluid.Valves.BaseClasses.ValveCharacteristics.quadratic,
    dp=-(0.5 + 2*s)*1e5,
    m_flow_ref=-1 - 4*s,
    d=800) "Flow in the opposite direction through a valve with a Kv value" annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.Controls.FeedForward.getRPM_centrifugalPump speed(
    q_nom={0,0.01,0.02,0.03},
    head_nom={52,50,41,25},
    omega_RPM_nom=2900,
    m_flow_ref=4 + 14*s,
    d_inlet=850,
    dp=(1 + 2*s)*1e5) "Solved directly" annotation (Placement(transformation(extent={{20,40},{40,60}})));
  TRANSFORM.Controls.FeedForward.getRPM_centrifugalPump speed_implicit(
    q_nom={0,0.01,0.02},
    head_nom={30,28,20},
    omega_RPM_nom=1200,
    m_flow_ref=12 - 6*s,
    dp=(2.5 - s)*1e5,
    explicitCalculation=false) "Solved by the tool" annotation (Placement(transformation(extent={{20,0},{40,20}})));
  TRANSFORM.Controls.FeedForward.getRPM_centrifugalPump speed_fromRest(
    q_nom={0,0.0012,0.002},
    head_nom={50,30,8},
    omega_RPM_nom=1450,
    d_inlet=900,
    m_flow_ref=1.5*s,
    dp=1.2e5*s,
    explicitCalculation=false) "Solved by the tool, from rest" annotation (Placement(transformation(extent={{60,0},{80,20}})));
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, use_p_in=true, p_in=(8 - 3*s)*1e5, T=300, nPorts=1) annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1) annotation (Placement(transformation(extent={{40,-60},{20,-40}})));
  TRANSFORM.Fluid.Valves.ValveIncompressible valve_Cv(
    redeclare package Medium = Medium,
    CvData=Modelica.Fluid.Types.CvTypes.Cv,
    Cv=12,
    dp_nominal=4e5,
    m_flow_nominal=5,
    opening=0.35 + 0.6*s) "Valve with a Cv value" annotation (Placement(transformation(extent={{-20,-60},{0,-40}})));
  TRANSFORM.Controls.FeedForward.getOpening_ValveIncompressible opening_Cv(
    CvData=Modelica.Fluid.Types.CvTypes.Cv,
    Cv=12,
    dp_nom=4e5,
    b=1e-9,
    dp=valve_Cv.dp,
    m_flow_ref=valve_Cv.m_flow,
    d=995.586) "Finds the opening of valve_Cv from its flow" annotation (Placement(transformation(extent={{-20,-90},{0,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={opening.y,opening_reversed.y,speed.y,speed_implicit.y,opening_Cv.y,speed_fromRest.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], valve_Cv.port_a) annotation (Line(points={{-40,-50},{-20,-50}}, color={0,127,255}));
  connect(valve_Cv.port_b, outlet.ports[1]) annotation (Line(points={{0,-50},{20,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>getOpening_ValveIncompressible</code> and <code>getRPM_centrifugalPump</code> of <code>Controls.FeedForward</code>.</p>
<p>x[1]: opening of a valve with a linear characteristic while the wanted flow rises and the pressure drop falls to a quarter of the nominal one; with the default regularization the opening is 0.3 to 2 %
larger than without. x[2]: opening of a valve with a quadratic characteristic and a Kv value of 30, for flow in the opposite direction. x[3]: speed of a pump whose head curve has four points, so
that the parabola is a fit. x[4]: speed of a second pump, at the nominal density, by the implicit equation. x[5]: opening found from the flow of a <code>ValveIncompressible</code> with the Cv value 12, whose opening
rises from 0.35 to 0.95. x[6]: speed of a third pump by the implicit equation, from rest without flow and pressure rise.</p>
<p>Status: validated (reference: flow equation of the valve with 27.7e-6 m2 per unit of Kv, as in <code>Modelica.Fluid</code>; the opening given to the valve; parabola of least squares and similarity laws, solved for the speed by bisection outside Modelica).</p>
</html>"));
end FeedForward_Inverse;
