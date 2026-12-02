within TRANSFORMTest.Fluid.Machines;
model Pump_Controlled_NoNominal
  "Pump_Controlled with a power curve and no m_flow_nominal keeps the exact energy balance"
  extends TRANSFORM.Icons.Example;
  // A Pump_Controlled at 1500 rpm with absolute head and power curves (one pump: head 60, 30, 0 m
  // at 0, 1, 1.5 L/s; power 350, 500, 600 W at 0, 1, 1.5 L/s) feeds a fixed resistance into a
  // sink whose pressure ramps from 1 to 7 bar between 4 and 8 s. m_flow_nominal is not given, so
  // it is 0, and so is the default m_flow_small (1 % of it): the enthalpy rise is not regularized
  // and the pump keeps the exact balance W = |m_flow|*dh. The run ends at 7 s, while the flow is
  // still about 0.28 kg/s or more; at zero flow this pump would stop the run (V = 0).
  //   unitTests.x: the pump's flow and enthalpy rise, compared with the baseline.
  // Not checked: zero flow, a pump with a volume or with m_flow_small > 0.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_in = 1e5 "Inlet pressure";
  parameter SI.SpecificEnthalpy h_in = 1.5e5 "Inlet specific enthalpy";
  parameter SI.Length head_curve[3] = {0, 30, 60} "Pump head at V_flow_curve";
  parameter SI.VolumeFlowRate V_flow_curve[3] = {0.0015, 0.001, 0} "Pump flow of head_curve";
  parameter SI.Density d_start = Medium.density_ph(p_in, h_in) "Density for the start values";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(
    redeclare package Medium = Medium,
    N_nominal=1500,
    redeclare model FlowChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve (
      head_curve=head_curve, V_flow_curve=V_flow_curve),
    use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve (
      V_flow_curve={0, 0.001, 0.0015}, W_curve={350, 500, 600}),
    p_a_start=p_in,
    p_b_start=p_in + d_start*Modelica.Constants.g_n*head_curve[2]) "m_flow_nominal not given";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph source(redeclare package Medium = Medium,
    p=p_in, h=h_in, nPorts=1);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(
    redeclare package Medium = Medium, R=1e5);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(redeclare package Medium = Medium,
    use_p_in=true, h=h_in, nPorts=1);
  Modelica.Blocks.Sources.Ramp p_sink(offset=1e5, height=6e5, startTime=4, duration=4)
    "Sink pressure";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pump.m_flow, pump.dh})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pump.port_a);
  connect(pump.port_b, resistance.port_a);
  connect(resistance.port_b, sink.ports[1]);
  connect(p_sink.y, sink.p_in);
  annotation (experiment(StopTime=7, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: a <code>TRANSFORM.Fluid.Machines.Pump_Controlled</code> with a power curve and
no <code>m_flow_nominal</code> keeps the exact energy balance (no regularization of the enthalpy
rise).</p>
</html>"));
end Pump_Controlled_NoNominal;
