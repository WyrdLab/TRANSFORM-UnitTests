within TRANSFORMTest.Fluid.Machines;
model Pump_CombiTableCurve "Pump_Controlled with the head curve CombiTableCurve, at nominal and at half speed"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter Real flowChar[:,2]=[0,0.016; 10,0.0145; 20,0.0105; 25,0.005; 28,0] "Head [m] and volume flow rate [m3/s] at nominal speed";
  parameter SI.Pressure p_in=2e5 "Inlet pressure";
  parameter SI.Temperature T=300 "Water temperature";
  parameter Real r_N=0.5 "Speed of pump_half over nominal";
  Modelica.Blocks.Sources.Ramp head(
    height=32,
    duration=32) "Head at nominal speed [m]" annotation (Placement(transformation(extent={{100,50},{80,70}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.CombiTableCurve (flowChar=flowChar),
    controlType="RPM",
    N_nominal=1500,
    N_input=1500,
    p_a_start=p_in,
    p_b_start=p_in,
    T_a_start=T,
    m_flow_start=16,
    dp_nominal=2e5,
    m_flow_nominal=10) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled pump_half(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.CombiTableCurve (flowChar=flowChar),
    controlType="RPM",
    N_nominal=1500,
    N_input=r_N*1500,
    p_a_start=p_in,
    p_b_start=p_in,
    T_a_start=T,
    m_flow_start=8,
    dp_nominal=2e5,
    m_flow_nominal=10) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Modelica.Blocks.Sources.RealExpression p_out(y=p_in + Medium.d_const*Modelica.Constants.g_n*head.y)
    annotation (Placement(transformation(extent={{100,20},{80,40}})));
  Modelica.Blocks.Sources.RealExpression p_out_half(y=p_in + Medium.d_const*Modelica.Constants.g_n*r_N^2*head.y)
    annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(
    redeclare package Medium = Medium,
    p=p_in,
    T=T,
    nPorts=2) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_half(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  Real V_flow=pump.port_a.m_flow/Medium.d_const "Volume flow rate at nominal speed [m3/s]";
  Real V_flow_half=pump_half.port_a.m_flow/Medium.d_const "Volume flow rate at half speed [m3/s]";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={V_flow,V_flow_half})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pump.port_a) annotation (Line(points={{-60,0},{-40,0},{-40,40},{-10,40}}, color={0,127,255}));
  connect(inlet.ports[2], pump_half.port_a) annotation (Line(points={{-60,0},{-40,0},{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(pump.port_b, outlet.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  connect(pump_half.port_b, outlet_half.ports[1]) annotation (Line(points={{10,-40},{40,-40}}, color={0,127,255}));
  connect(p_out.y, outlet.p_in) annotation (Line(points={{79,30},{70,30},{70,48},{62,48}}, color={0,0,127}));
  connect(p_out_half.y, outlet_half.p_in) annotation (Line(points={{79,-50},{70,-50},{70,-32},{62,-32}}, color={0,0,127}));
  annotation (experiment(StopTime=32, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>CombiTableCurve</code>. The head of <code>pump</code> rises by 1 m per second, past the shut-off head of 28 m into reverse flow;
<code>pump_half</code> runs at half speed against a quarter of that head.</p>
<p>x[1]: volume flow rate of <code>pump</code>. At 10, 20, 25 and 28 s it is the value in the table: 0.0145, 0.0105, 0.005 and 0 m<sup>3</sup>/s.
x[2]: that of <code>pump_half</code>, by the affinity laws half of x[1] at any time.</p>
<p>Status: validated (reference: the table points and the affinity laws, by hand). Between the points and in reverse flow regression-locked only.</p>
</html>"));
end Pump_CombiTableCurve;
