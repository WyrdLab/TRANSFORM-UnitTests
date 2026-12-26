within TRANSFORMTest.Fluid.Machines;
model Pump_Controlled_Storage
  "Two parallel Pump_Controlled with a constant efficiency and a fluid volume, flow forced through zero"
  extends TRANSFORM.Icons.Example;
  // nParallel = 2 pumps at their design speed (RPM control) with a constant efficiency 0.7 and a
  // fluid volume V = 1 L for both. The held water starts at T_b_start = 350 K
  // (energyDynamics = FixedInitial), above the 300 K inlet, and is flushed at once. The flow is
  // imposed at port_a: 2*m_flow_nominal until 10 s, then a ramp to -2*m_flow_nominal at 110 s,
  // so it passes zero at 60 s; the outlet is a fixed pressure and the pressure rise stays
  // positive. The shaft power is |m_flow|*dh_ideal/eta_is in both flow directions, apart from a
  // reverse flow below 2*m_flow_small, so the fluid leaves warmer than it came in either way.
  //   unitTests.x: the shaft power W of one pump, the enthalpy rise dh over the inlet and the
  //   temperature of the held water medium.T, compared with the baseline.
  // Not checked: a power characteristic with a volume (TurboPump_TripVolume and Pump_DeadHead
  // cover the turbo pumps), steady initial balances, the efficiency at zero flow.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_out = 20e5 "Outlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 10 "Design mass flow rate of one pump";
  parameter Real nParallel = 2 "Number of pumps in parallel";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  parameter SI.Temperature T_V_start = 350 "Start temperature of the held water";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=1500, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    nParallel=nParallel, V=1e-3, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T, T_b_start=T_V_start,
    m_flow_start=nParallel*m_flow_nominal, use_powerCharacteristic=false,
    redeclare model EfficiencyChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (
      eta_constant=0.7));
  Modelica.Blocks.Sources.Ramp m_flow(offset=nParallel*m_flow_nominal,
    height=-2*nParallel*m_flow_nominal, startTime=10, duration=100)
    "From +2*m_flow_nominal through 0 to -2*m_flow_nominal";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T src(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T, nPorts=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pump.W, pump.dh, pump.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, src.m_flow_in);
  connect(src.ports[1], pump.port_a);
  connect(pump.port_b, outlet.ports[1]);
  annotation (experiment(StopTime=120, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_Controlled</code> with an efficiency
characteristic, a fluid volume and two pumps in parallel, through zero flow.</p>
</html>"));
end Pump_Controlled_Storage;
