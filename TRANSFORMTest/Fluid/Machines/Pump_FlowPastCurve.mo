within TRANSFORMTest.Fluid.Machines;
model Pump_FlowPastCurve
  "Pump_Controlled and Pump stopped while water pushes it backward or forward: flow past the ends of its curve"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Temperature T=300 "Water temperature";
  parameter SI.Pressure p_in=3e5 "Inlet pressure";
  parameter SI.Pressure rho_g=Medium.d_const*Modelica.Constants.g_n "Pressure of 1 m of water";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Rated speed of the pumps";
  parameter SI.Length head_curve[3]={5,15,30} "Heads of the pump curve";
  parameter SI.VolumeFlowRate V_flow_curve[3]={0.025,0.015,0} "Flows of the pump curve, on a straight line";
  Real r_N=1 - time/100 "Relative speed, from 1 to 0";
  replaceable model Curve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve (
    head_curve=head_curve, V_flow_curve=V_flow_curve);
  TRANSFORM.Fluid.Machines.Pump_Controlled pump_back(
    redeclare package Medium = Medium,
    redeclare model FlowChar = Curve,
    diameter_nominal=0.3, diameter=0.285,
    N_nominal=N_nominal, N_input=N_nominal*r_N,
    p_a_start=p_in, p_b_start=p_in + 15*rho_g, T_a_start=T, m_flow_start=15, d_nominal=Medium.d_const)
    "Similar pump of 0.95 times the diameter, against 15 m of head";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump_small(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve_table (
      table=[head_curve, V_flow_curve]),
    diameter_nominal=0.3, diameter=0.27,
    N_nominal=N_nominal, N_input=N_nominal*r_N,
    p_a_start=p_in, p_b_start=p_in - 8*rho_g, T_a_start=T, m_flow_start=25, d_nominal=Medium.d_const)
    "Similar pump of 0.9 times the diameter, 8 m of head pushing forward";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump_table(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.CombiTableCurve (
      flowChar=[head_curve, V_flow_curve]),
    diameter_nominal=0.3, diameter=0.33,
    N_nominal=N_nominal, N_input=N_nominal*r_N,
    p_a_start=p_in, p_b_start=p_in + 20*rho_g, T_a_start=T, m_flow_start=15, d_nominal=Medium.d_const)
    "Similar pump of 1.1 times the diameter, against 20 m of head";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump_equal(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.CombiTableCurve (
      flowChar=[head_curve, V_flow_curve]),
    N_nominal=N_nominal, N_input=N_nominal*r_N,
    p_a_start=p_in, p_b_start=p_in, T_a_start=T, m_flow_start=30, dp_nominal=15*rho_g, d_nominal=Medium.d_const)
    "Between equal pressures";
  TRANSFORM.Fluid.Machines.Pump pumpB_back(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve (
      V_flow_curve={0,0.015,0.025}, head_curve={30,15,5}),
    impellerScaling=TRANSFORM.Fluid.Types.ImpellerScaling.Trimmed,
    diameter_nominal=0.3, diameter=0.27,
    N_nominal=N_nominal, N_input=N_nominal*r_N, m_flow_nominal=15, dp_nominal=15*rho_g, V=0,
    p_a_start=p_in, p_b_start=p_in + 12*rho_g, T_start=T, m_flow_start=15, d_nominal=Medium.d_const)
    "Trimmed impeller, against 12 m of head";
  TRANSFORM.Fluid.Machines.Pump pumpB_forward(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve (
      V_flow_curve={0,0.015,0.025}, head_curve={30,15,5}),
    diameter_nominal=0.3, diameter=0.33,
    N_nominal=N_nominal, N_input=N_nominal*r_N, m_flow_nominal=15, dp_nominal=15*rho_g, V=0,
    p_a_start=p_in, p_b_start=p_in - 9*rho_g, T_start=T, m_flow_start=30, d_nominal=Medium.d_const)
    "Similar pump of 1.1 times the diameter, 9 m of head pushing forward";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, p=p_in, T=T, nPorts=7);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_back(redeclare package Medium = Medium, p=p_in + 15*rho_g, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_small(redeclare package Medium = Medium, p=p_in - 8*rho_g, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_table(redeclare package Medium = Medium, p=p_in + 20*rho_g, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outB_back(redeclare package Medium = Medium, p=p_in + 12*rho_g, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outB_forward(redeclare package Medium = Medium, p=p_in - 9*rho_g, T=T, nPorts=1);
  Real V_back=pump_back.V_flow*1000 "[L/s]";
  Real V_small=pump_small.V_flow*1000 "[L/s]";
  Real V_table=pump_table.V_flow*1000 "[L/s]";
  Real V_equal=pump_equal.V_flow*1000 "[L/s]";
  Real V_B_back=pumpB_back.V_flow*1000 "[L/s]";
  Real V_B_forward=pumpB_forward.V_flow*1000 "[L/s]";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={V_back,V_small,V_table,V_equal,V_B_back,V_B_forward})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pump_back.port_a);
  connect(inlet.ports[2], pump_small.port_a);
  connect(inlet.ports[3], pump_table.port_a);
  connect(inlet.ports[4], pump_equal.port_a);
  connect(pump_back.port_b, out_back.ports[1]);
  connect(pump_small.port_b, out_small.ports[1]);
  connect(pump_table.port_b, out_table.ports[1]);
  connect(pump_equal.port_b, inlet.ports[5]);
  connect(inlet.ports[6], pumpB_back.port_a);
  connect(inlet.ports[7], pumpB_forward.port_a);
  connect(pumpB_back.port_b, outB_back.ports[1]);
  connect(pumpB_forward.port_b, outB_forward.ports[1]);
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Six pumps whose speed falls from the rated speed to zero in 100 s, each between two fixed pressures. Their curve is a straight line, 25 L/s at 5 m, 15 L/s at 15 m and no flow at 30 m, so the flow follows by hand. <code>unitTests.x</code>, in L/s:</p>
<ul>
<li>x[1]: <code>PerformanceCurve</code> with a similar pump of 0.95 times the diameter against 15 m. The flow reverses at 74 % speed and ends at the flow of the pump's resistance.</li>
<li>x[2]: <code>PerformanceCurve_table</code> with a similar pump of 0.9 times the diameter, 8 m pushing water forward through the pump.</li>
<li>x[3]: <code>CombiTableCurve</code> with a similar pump of another diameter against 20 m.</li>
<li>x[4]: <code>CombiTableCurve</code> between equal pressures.</li>
<li>x[5], x[6]: <code>Pump</code> with the same curve as head from flow, a trimmed impeller against 12 m and a similar pump of another diameter with 9 m pushing forward.</li>
</ul>
<p>Not checked: reverse rotation. <code>Pump_CurveForms</code> has <code>checkValve = true</code>.</p>
<p>Status: validated (reference: affinity laws, straight line and flow resistance by hand).</p>
</html>"));
end Pump_FlowPastCurve;
