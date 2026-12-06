within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_ReverseFlow
  "Pump_FourQuadrant without a fluid volume at rated speed with reverse flow: the shaft power heats the reversed flow"
  extends TRANSFORM.Icons.Example;
  // One Pump_FourQuadrant at rated speed (use_shaft = false, controlType RPM, the default set
  // point), rated point only (reference set Radial), no fluid volume (V = 0), constant-property
  // water. A mass flow source pushes the flow backwards through it (from port_b to port_a), ramped
  // from 1.2 to 0.2 times the rated flow; the flow never comes near zero. The pump turns forwards
  // against the reversed flow, so it takes shaft power and all of it goes into the reversed flow:
  // the water leaving at port_a is warmer by dh = W/|m_flow|.
  //   unitTests.x: the shaft power and the enthalpy rise dh of the reversed flow.
  // Not checked: reverse flow with a fluid volume (V > 0), flows below m_flow_small.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 2e5 "Pressure at port_a";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 3e5 "Rated pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Rated speed";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Takes the reversed flow at port_a";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="RPM") "Rated point only, no fluid volume";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1) "Pushes the flow backwards through the pump";
  Modelica.Blocks.Sources.Ramp m_flow_set(height=-m_flow_nominal, offset=1.2*m_flow_nominal,
    duration=10, startTime=0) "Reversed flow: 1.2 to 0.2 times rated";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pump.W, pump.dh})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pump.port_a);
  connect(pump.port_b, source.ports[1]);
  connect(m_flow_set.y, source.m_flow_in);
  annotation (experiment(StopTime=10, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> without a fluid
volume at rated speed with reverse flow: the shaft power heats the reversed flow.</p>
</html>"));
end Pump_FourQuadrant_ReverseFlow;
