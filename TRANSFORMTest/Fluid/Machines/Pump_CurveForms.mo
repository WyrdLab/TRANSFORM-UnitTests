within TRANSFORMTest.Fluid.Machines;
model Pump_CurveForms "Pump curves whose first point lies above zero flow, with and without check valve, and a curve of one point"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Temperature T=300 "Water temperature";
  parameter SI.Pressure p_in=6e5 "Inlet pressure";
  parameter SI.Pressure rho_g=Medium.d_const*Modelica.Constants.g_n "Pressure of 1 m of water";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Rated speed of the pumps";
  parameter Real r_N=1.1 "Relative speed";
  parameter SI.VolumeFlowRate V_flow_curve[3]={0.008,0.010,0.012} "Flows of the curve, from the lowest one";
  parameter SI.Length head_curve[3]={20.6,20,18} "Heads of the curve";
  SI.Length H=if time < 20 then 22 + 0.5*time else 32 - 0.75*(time - 20) "Back pressure: up to 32 m, then down to -28 m";
  TRANSFORM.Fluid.Machines.Pump pumpB(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve (
      V_flow_curve=V_flow_curve, head_curve=head_curve),
    checkValve=true,
    N_nominal=N_nominal, N_input=N_nominal*r_N, m_flow_nominal=0.01*Medium.d_const, dp_nominal=20*rho_g, V=0,
    p_a_start=p_in, p_b_start=p_in + 22*rho_g, T_start=T, m_flow_start=10, d_nominal=Medium.d_const)
    "Head from flow, check valve";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve (
      head_curve={head_curve[4 - i] for i in 1:3}, V_flow_curve={V_flow_curve[4 - i] for i in 1:3}, checkValve=true),
    N_nominal=N_nominal, N_input=N_nominal*r_N,
    p_a_start=p_in, p_b_start=p_in + 22*rho_g, T_a_start=T, m_flow_start=10, d_nominal=Medium.d_const)
    "Flow from head, check valve";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump_table(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve_table (
      table=[head_curve[3], V_flow_curve[3]; head_curve[2], V_flow_curve[2]; head_curve[1], V_flow_curve[1]]),
    N_nominal=N_nominal, N_input=N_nominal*r_N,
    p_a_start=p_in, p_b_start=p_in + 22*rho_g, T_a_start=T, m_flow_start=10, d_nominal=Medium.d_const)
    "Flow from head, table, no check valve";
  TRANSFORM.Fluid.Machines.Pump pumpB_point(
    redeclare package Medium = Medium,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve (
      V_flow_curve={0.5}, head_curve={20}),
    controlType="m_flow", m_flow_input=2*Medium.d_const,
    N_nominal=N_nominal, m_flow_nominal=0.5*Medium.d_const, dp_nominal=20*rho_g, V=0,
    p_a_start=p_in, p_b_start=p_in + 24.2*rho_g, T_start=T, m_flow_start=0.5*Medium.d_const, d_nominal=Medium.d_const)
    "One point of 20 m, so a constant head; the flow is given and the speed follows";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, p=p_in, T=T, nPorts=4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, use_p_in=true, T=T, nPorts=3);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_point(redeclare package Medium = Medium, p=p_in + 24.2*rho_g, T=T, nPorts=1);
  Modelica.Blocks.Sources.RealExpression p_out(y=p_in + H*rho_g) "Outlet pressure";
  Real V_B=pumpB.V_flow*1000 "[L/s]";
  Real V=pump.V_flow*1000 "[L/s]";
  Real V_table=pump_table.V_flow*1000 "[L/s]";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={V_B,V,V_table,pumpB_point.N})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_out.y, outlet.p_in);
  connect(inlet.ports[1], pumpB.port_a);
  connect(inlet.ports[2], pump.port_a);
  connect(inlet.ports[3], pump_table.port_a);
  connect(inlet.ports[4], pumpB_point.port_a);
  connect(pumpB.port_b, outlet.ports[1]);
  connect(pump.port_b, outlet.ports[2]);
  connect(pump_table.port_b, outlet.ports[3]);
  connect(pumpB_point.port_b, outlet_point.ports[1]);
  annotation (experiment(StopTime=100, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Pumps at 1.1 times the rated speed against a back pressure that rises to 32 m of water and then falls to -28 m. The curve starts at 8 L/s with 20.6 m; from there a straight line leads to zero flow at 23 m, at this speed 27.83 m. <code>unitTests.x</code>:</p>
<ul>
<li>x[1], x[2]: flow of <code>Pump</code> and <code>Pump_Controlled</code> with a check valve, in L/s. It closes and opens at the same 27.83 m; at the end the pumps are far past the last point of their curve.</li>
<li>x[3]: flow without a check valve from a table: a straight line down to zero flow, and the resistance to reverse flow below.</li>
<li>x[4]: speed of a pump whose curve is one point, at four times the flow of that point, in 1/min: the head does not depend on the flow.</li>
</ul>
<p>Status: validated (reference: affinity laws, straight lines and flow resistance by hand).</p>
</html>"));
end Pump_CurveForms;
