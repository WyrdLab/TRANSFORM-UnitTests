within TRANSFORMTest.Fluid.Machines;
model Pump_Controlled_ZeroFlow
  "Pump_Controlled with a power curve and no volume, its flow forced through zero"
  extends TRANSFORM.Icons.Example;
  // A Pump_Controlled at its design speed (RPM control) with a power curve
  // (W = 0.6, 1.25, 1.5 times the ideal design power at 0, 1, 1.5 times the design volume flow)
  // and no volume (V = 0). The flow is imposed at port_a: the design flow until 10 s, then a ramp
  // to -0.5 times the design flow at 110 s, so it passes zero at about 76.7 s; the outlet is a
  // fixed pressure. Away from zero flow the enthalpy rise is W/|m_flow|; below m_flow_small
  // (1 % of m_flow_nominal) it is regularized, so it peaks at zero flow at 2*W/m_flow_small
  // instead of growing without bound.
  //   unitTests.x: the pump's enthalpy rise dh, power W and pressure rise dp, compared with the
  //   baseline.
  // Not checked: the outlet temperature near zero flow (not physical without a volume), the
  // efficiency characteristic (not singular), a pump with a volume.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_out = 20e5 "Outlet pressure, high enough for every head on the way";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Design mass flow rate";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  final parameter SI.Density d_nominal = Medium.density_pT(p_out - dp_nominal, T)
    "Density at the design point";
  final parameter SI.Power W_nominal = dp_nominal*m_flow_nominal/d_nominal "Ideal design power";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=1500, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T, m_flow_start=m_flow_nominal,
    use_powerCharacteristic=true, redeclare model PowerChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve (
      V_flow_curve={0, m_flow_nominal/d_nominal, 1.5*m_flow_nominal/d_nominal},
      W_curve={0.6, 1.25, 1.5}*W_nominal));
  Modelica.Blocks.Sources.Ramp m_flow(offset=m_flow_nominal, height=-1.5*m_flow_nominal,
    startTime=10, duration=100) "From +m_flow_nominal through 0 to -0.5*m_flow_nominal";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T src(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T, nPorts=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pump.dh, pump.W, pump.dp})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, src.m_flow_in);
  connect(src.ports[1], pump.port_a);
  connect(pump.port_b, outlet.ports[1]);
  annotation (experiment(StopTime=120, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_Controlled</code> with a power
characteristic and no volume passes zero flow.</p>
</html>"));
end Pump_Controlled_ZeroFlow;
