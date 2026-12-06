within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_Efficiency
  "Pump_FourQuadrant with an efficiency curve and shaft friction, with and without curveIncludesFriction"
  extends TRANSFORM.Icons.Example;
  // Two Pump_FourQuadrant on shafts held at rated speed, each with the same user curve: head 2, 1,
  // 0.4 and efficiency 0.8 at 0, 1 and 1.5 times the rated flow (the last head is above 0, so the
  // curve's shaft power exceeds the friction at every point; efficiency data from zero flow, so
  // below v_eta_small = 0.5 times the rated flow the torque runs from the reference set's
  // shut-off torque to the efficiency data's), and the same shaft friction c0 = 0.01. pOn has
  // curveIncludesFriction = true: the curve already holds the friction, so its shaft power is the
  // curve's, hydraulic power/0.8. pOff has curveIncludesFriction = false: the friction comes on
  // top, c0*tau_nominal*omega_nominal (at rated speed, smoothing aside) more. A mass flow source
  // draws the flow through each pump, ramped from 0.1 to 1.4 times the rated flow; it passes
  // v_eta_small at about 3.1 s.
  //   eta_eff: pOn's hydraulic power over its shaft power, dp*V_flow/W; 0.8 above v_eta_small.
  //   unitTests.x: eta_eff, and the shaft power of pOn and pOff.
  // Not checked: a falling efficiency curve, shaft-power curves with friction.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 2e5 "Suction pressure";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 3e5 "Rated pressure rise";
  parameter SI.AngularVelocity omega_nominal = Modelica.Units.Conversions.from_rpm(1500)
    "Rated speed";
  parameter Real c0 = 0.01 "Shaft friction of both pumps, constant part";
  final parameter SI.VolumeFlowRate V_flow_nominal = m_flow_nominal/Medium.d_const
    "Rated volume flow";
  final parameter SI.Height head_nominal = dp_nominal/(Medium.d_const*Modelica.Constants.g_n)
    "Rated head";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=2);
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pOn(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, omega_nominal=omega_nominal,
    p_a_start=p_in, T_a_start=T, use_curve=true, V_flow_curve=V_flow_nominal*{0, 1, 1.5},
    head_curve=head_nominal*{2, 1, 0.4}, eta_curve=fill(0.8, 3), c0=c0,
    curveIncludesFriction=true) "Friction taken out of the curve";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pOff(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, omega_nominal=omega_nominal,
    p_a_start=p_in, T_a_start=T, use_curve=true, V_flow_curve=V_flow_nominal*{0, 1, 1.5},
    head_curve=head_nominal*{2, 1, 0.4}, eta_curve=fill(0.8, 3), c0=c0,
    curveIncludesFriction=false) "Friction on top of the curve";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speedOn(w_fixed=omega_nominal)
    "Rated speed";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speedOff(w_fixed=omega_nominal)
    "Rated speed";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sink[2](redeclare each package Medium =
        Medium, each use_m_flow_in=true, each T=T, each nPorts=1) "Draw the flow through the pumps";
  Modelica.Blocks.Sources.Ramp m_flow_set(height=1.3*m_flow_nominal,
    offset=0.1*m_flow_nominal, duration=10, startTime=0) "Pump flow: 0.1 to 1.4 times rated";
  Modelica.Blocks.Math.Gain neg(k=-1) "Flow into the sinks";
  Real eta_eff(unit="1") = pOn.dp*pOn.V_flow/pOn.W
    "pOn's hydraulic power over its shaft power (W > 0 throughout)";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={eta_eff, pOn.W, pOff.W})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pOn.port_a);
  connect(inlet.ports[2], pOff.port_a);
  connect(pOn.port_b, sink[1].ports[1]);
  connect(pOff.port_b, sink[2].ports[1]);
  connect(speedOn.flange, pOn.shaft);
  connect(speedOff.flange, pOff.shaft);
  connect(m_flow_set.y, neg.u);
  connect(neg.y, sink[1].m_flow_in);
  connect(neg.y, sink[2].m_flow_in);
  annotation (experiment(StopTime=10, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with an efficiency
curve: the shaft power follows the curve's efficiency above the shut-off band, and
<code>curveIncludesFriction</code> takes the shaft friction out of the curve.</p>
</html>"));
end Pump_FourQuadrant_Efficiency;
