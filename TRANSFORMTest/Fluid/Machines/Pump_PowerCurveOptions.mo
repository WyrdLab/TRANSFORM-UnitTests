within TRANSFORMTest.Fluid.Machines;
model Pump_PowerCurveOptions
  "Pump power curves in a pump: density scaling (Pump) and the start-up form (Pump_Controlled)"
  extends TRANSFORM.Icons.Example;
  // Three pumps each carry 6 kg/s of water that warms from 20 to 80 degC over the second
  // half of the run, into 8 bar. All three take their power from Power.PerformanceCurve.
  //   pumpA:  Pump with useDensityScaling = true, so its power stays below pumpA0's by the
  //           density ratio as the water warms.
  //   pumpA0: the same Pump with the default (no density scaling).
  //   pumpB:  Pump_Controlled with useHomotopy = true (start-up form for a tool that
  //           initializes by homotopy).
  //   dW_rho: (pumpA.W/pumpA0.W)/(d/d_nominal) - 1, 0 when right; d is pumpA's fluid density.
  replaceable package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Temperature T_cold = 293.15 "Water temperature at the start";
  parameter SI.Temperature T_hot = 353.15 "Water temperature at the end";
  parameter SI.MassFlowRate m_flow = 6 "Flow of each pump";
  parameter SI.Pressure p_out = 8e5 "Outlet pressure";
  TRANSFORM.Fluid.Machines.Pump pumpA(redeclare package Medium = Medium,
    use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve (
        useDensityScaling=true, W_curve={0, 1, 2}*pumpA.W_nominal),
    p_a_start=6e5, p_b_start=p_out, T_start=T_cold, m_flow_nominal=10, dp_nominal=2e5,
    m_flow_start=m_flow) "Density scaling on";
  TRANSFORM.Fluid.Machines.Pump pumpA0(redeclare package Medium = Medium,
    use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve (
        W_curve={0, 1, 2}*pumpA0.W_nominal),
    p_a_start=6e5, p_b_start=p_out, T_start=T_cold, m_flow_nominal=10, dp_nominal=2e5,
    m_flow_start=m_flow) "Default";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpB(redeclare package Medium = Medium,
    use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve (
        useHomotopy=true, W_curve={0, 1, 2}*pumpB.W_nominal),
    controlType="RPM", N_input=pumpB.N_nominal, p_a_start=6e5, p_b_start=p_out,
    T_a_start=T_cold, m_flow_nominal=10, dp_nominal=2e5, m_flow_start=m_flow)
    "Start-up form on";
  Modelica.Blocks.Sources.Ramp T_in(height=T_hot - T_cold, duration=0.5, offset=T_cold,
    startTime=0.5) "Inlet temperature";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceA(redeclare package Medium = Medium,
    use_T_in=true, m_flow=m_flow, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceA0(redeclare package Medium = Medium,
    use_T_in=true, m_flow=m_flow, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceB(redeclare package Medium = Medium,
    use_T_in=true, m_flow=m_flow, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T_cold, nPorts=3);
  Real dW_rho = (pumpA.W/pumpA0.W)/(pumpA.medium.d/pumpA.d_nominal) - 1
    "Power ratio against the density ratio";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pumpA.W, pumpB.W, dW_rho})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, sourceA.T_in);
  connect(T_in.y, sourceA0.T_in);
  connect(T_in.y, sourceB.T_in);
  connect(sourceA.ports[1], pumpA.port_a);
  connect(pumpA.port_b, outlet.ports[1]);
  connect(sourceA0.ports[1], pumpA0.port_a);
  connect(pumpA0.port_b, outlet.ports[2]);
  connect(sourceB.ports[1], pumpB.port_a);
  connect(pumpB.port_b, outlet.ports[3]);
  annotation (experiment(StopTime=1, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the opt-in density scaling of <code>Pump</code>'s power curve, and the opt-in
start-up form of <code>Pump_Controlled</code>'s power curve, inside a pump.</p>
</html>"));
end Pump_PowerCurveOptions;
