within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_CurveSweep
  "Pump_FourQuadrant at rated speed, flow swept from -1.5 to 2 times rated, with a user curve that has a reverse-flow point"
  extends TRANSFORM.Icons.Example;
  // One Pump_FourQuadrant at rated speed (use_shaft = false, controlType RPM, the default set
  // point) with a user curve given as head and shaft power (use_powerCurve) at -0.5, 0, 1 and 1.5
  // times the rated flow: head 3.1, 2, 1, 0.3 times head_nominal, shaft power 0.4191, 0.45, 1.0,
  // 0.9911 times the rated shaft power (the reference set Radial's at these flows). A mass flow
  // source draws the flow through it, ramped from -1.5 to 2 times the rated flow. On the way the
  // pump passes the join below the curve's reverse point (-1.5 to -0.5, where the curve's offset
  // and slope fade into the reference set), the curve itself (-0.5 to 1.5, zero flow inside it,
  // so the torque there is the user's power spline) and the join beyond its last point (1.5 to 2).
  // The suction pressure is high enough that the discharge pressure stays positive at every flow.
  //   unitTests.x: the head and the shaft torque.
  // Not checked: speeds other than rated, efficiency data (see Pump_FourQuadrant_Efficiency).
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 5e6 "Suction pressure";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 3e5 "Rated pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Rated speed";
  parameter SI.Efficiency eta_nominal = 0.8 "Efficiency at the rated point";
  final parameter SI.VolumeFlowRate V_flow_nominal = m_flow_nominal/Medium.d_const
    "Rated volume flow";
  final parameter SI.Height head_nominal = dp_nominal/(Medium.d_const*Modelica.Constants.g_n)
    "Rated head";
  final parameter SI.Power W_nominal = dp_nominal*V_flow_nominal/eta_nominal
    "Shaft power at the rated point";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1);
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), eta_nominal=eta_nominal,
    p_a_start=p_in, T_a_start=T, use_shaft=false, controlType="RPM", use_curve=true,
    V_flow_curve=V_flow_nominal*{-0.5, 0, 1, 1.5}, head_curve=head_nominal*{3.1, 2, 1, 0.3},
    use_powerCurve=true, W_curve=W_nominal*{0.4191, 0.45, 1.0, 0.9911})
    "User curve with a reverse-flow point, shaft-power data";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sink(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1) "Draws the flow through the pump";
  Modelica.Blocks.Sources.Ramp m_flow_set(height=3.5*m_flow_nominal,
    offset=-1.5*m_flow_nominal, duration=100, startTime=0)
    "Pump flow: -1.5 to 2 times rated";
  Modelica.Blocks.Math.Gain neg(k=-1) "Flow into the sink";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pump.head, pump.tau})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pump.port_a);
  connect(pump.port_b, sink.ports[1]);
  connect(m_flow_set.y, neg.u);
  connect(neg.y, sink.m_flow_in);
  annotation (experiment(StopTime=100, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with a user curve
that has a reverse-flow point and shaft-power data, at rated speed from reverse flow past the
curve's last point: the curve and the joins to the reference set on both sides.</p>
</html>"));
end Pump_FourQuadrant_CurveSweep;
