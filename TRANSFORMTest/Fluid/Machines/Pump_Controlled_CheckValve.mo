within TRANSFORMTest.Fluid.Machines;
model Pump_Controlled_CheckValve
  "Pump_Controlled with checkValve = true on the spline flow curves, at 0.8 of design speed: the back pressure rises above the shut-off head and falls again"
  extends TRANSFORM.Icons.Example;
  // Three Pump_Controlled at 0.8 of their design speed (RPM control, N_input), so the affinity
  // laws act, between a fixed inlet pressure and an outlet pressure p_in + dp_nominal*f, with
  // f = 1 until 10 s, ramped to 2.5 at 30 s, held to 50 s and ramped back to 1 at 70 s. The
  // default curves reach zero flow at twice the design head, 0.8^2*2 = 1.28 times it at this
  // speed, so the pumps stop near f = 1.28 and run again below it.
  //   pumpCurve: Flow.PerformanceCurve with checkValve = true.
  //   pumpTable: Flow.PerformanceCurve_table with checkValve = true (the same points).
  //   pumpFree:  Flow.PerformanceCurve without a check valve; its flow reverses above f = 1.28.
  //   unitTests.x[1..2]: the mass flow rates of pumpCurve and pumpTable (baselines).
  //   unitTests.x[3..4]: the same minus max(0, pumpFree.m_flow), which must stay within
  //   1e-5 kg/s: a check valve gives the curve's flow while it is positive and zero otherwise.
  // Not checked: a speed that changes, other diameters, a shaft turning backwards, a start with
  // the valve closed, the power while closed.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_in = 10e5 "Inlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Design mass flow rate";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N = 0.8*1500 "Speed of the pumps";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpCurve(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=1500, N_input=N, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal,
    redeclare model FlowChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve (
      checkValve=true)) "Spline curve with a check valve";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpTable(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=1500, N_input=N, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal,
    redeclare model FlowChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve_table (
      checkValve=true)) "Spline curve from a table, with a check valve";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpFree(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=1500, N_input=N, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal)
    "Spline curve without a check valve";
  Modelica.Blocks.Sources.TimeTable f(table=[0,1; 10,1; 30,2.5; 50,2.5; 70,1; 100,1])
    "Pressure rise imposed on the pumps, as a multiple of dp_nominal";
  Modelica.Blocks.Sources.RealExpression p_out(y=p_in + dp_nominal*f.y) "Outlet pressure";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=3);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    use_p_in=true, T=T, nPorts=3);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpCurve.m_flow,
    pumpTable.m_flow, pumpCurve.m_flow - noEvent(max(0, pumpFree.m_flow)),
    pumpTable.m_flow - noEvent(max(0, pumpFree.m_flow))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_out.y, outlet.p_in);
  connect(inlet.ports[1], pumpCurve.port_a);
  connect(pumpCurve.port_b, outlet.ports[1]);
  connect(inlet.ports[2], pumpTable.port_a);
  connect(pumpTable.port_b, outlet.ports[2]);
  connect(inlet.ports[3], pumpFree.port_a);
  connect(pumpFree.port_b, outlet.ports[3]);
  annotation (experiment(StopTime=100, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_Controlled</code> with a check valve on
the spline flow curves, below design speed, closes when the back pressure exceeds the shut-off head
and opens again when it falls below it.</p>
</html>"));
end Pump_Controlled_CheckValve;
