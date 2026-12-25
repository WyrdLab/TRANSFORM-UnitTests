within TRANSFORMTest.Fluid.Machines;
model Pump_DefaultPower
  "Efficiency of the pumps with the default power and efficiency curves, over the flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.MassFlowRate m_flow_nominal=40 "Nominal flow of each pump";
  parameter SI.PressureDifference dp_nominal=2.5e5 "Nominal pressure rise of each pump";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Nominal speed";
  parameter Real r_N=0.8 "Speed of the pumps over nominal";
  Modelica.Blocks.Sources.Ramp m_flow(
    height=1.3*r_N*m_flow_nominal,
    duration=130,
    offset=0.1*r_N*m_flow_nominal) "Flow at the similar point: 0.1 to 1.4 of nominal in 130 s";
  TRANSFORM.Fluid.Machines.Pump pumpA(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    N_input=r_N*N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    p_a_start=5e5,
    p_b_start=8e5,
    T_start=300,
    m_flow_start=0.1*r_N*m_flow_nominal,
    use_powerCharacteristic=true,
    redeclare model PowerChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve) "Default head and power curve";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpB(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    N_input=r_N*N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    p_a_start=5e5,
    p_b_start=8e5,
    T_a_start=300,
    m_flow_start=0.1*r_N*m_flow_nominal,
    use_powerCharacteristic=true,
    redeclare model PowerChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve) "Default flow and power curve";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve etaA(
    redeclare package Medium = Medium,
    state=Medium.setState_pT(2e5, 300),
    V_flow=pumpA.V_flow/r_N,
    N=N_nominal,
    diameter=0.3,
    N_nominal=N_nominal,
    diameter_nominal=0.3,
    V_flow_nominal=pumpA.V_flow_nominal,
    V_flow_start=pumpA.V_flow_nominal) "Default efficiency curve of Pump";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve etaB(
    redeclare package Medium = Medium,
    state=Medium.setState_pT(2e5, 300),
    V_flow=pumpB.V_flow,
    N=r_N*N_nominal,
    diameter=0.3,
    N_nominal=N_nominal,
    diameter_nominal=0.3,
    V_flow_nominal=pumpB.V_flow_nominal,
    V_flow_start=pumpB.V_flow_nominal) "Default efficiency curve of Pump_Controlled";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve_table etaB_table(
    redeclare package Medium = Medium,
    state=Medium.setState_pT(2e5, 300),
    V_flow=pumpB.V_flow,
    N=r_N*N_nominal,
    diameter=0.3,
    N_nominal=N_nominal,
    diameter_nominal=0.3,
    V_flow_nominal=pumpB.V_flow_nominal,
    V_flow_start=pumpB.V_flow_nominal) "Default efficiency table of Pump_Controlled";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[2](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    each T=300,
    each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[2](
    redeclare each package Medium = Medium,
    each p=8e5,
    each T=300,
    each nPorts=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={pumpA.W,pumpB.W,pumpA.eta,pumpB.eta_is,etaA.eta,etaB.eta,etaB_table.eta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source[1].m_flow_in);
  connect(m_flow.y, source[2].m_flow_in);
  connect(source[1].ports[1], pumpA.port_a);
  connect(pumpA.port_b, sink[1].ports[1]);
  connect(source[2].ports[1], pumpB.port_a);
  connect(pumpB.port_b, sink[2].ports[1]);
  annotation (experiment(StopTime=130, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default power curves <code>Power.PerformanceCurve</code> and the default efficiency curves <code>Efficiency.QuadraticCurve</code> and
<code>QuadraticCurve_table</code> of the pumps: a pump with them does not give the fluid more power than it takes. <code>Pump</code> and <code>Pump_Controlled</code>
run with their default head curves at 0.8 of the nominal speed, with the flow rising from 0.1 to 1.4 of the flow that is similar to the nominal one, which is
reached at 90 s. There each efficiency is 1, the nominal one, and at every other flow it is lower.</p>
<p>x[1], x[2]: shaft power of the two pumps. x[3], x[4]: their efficiencies, hydraulic over shaft power. x[5] to x[7]: efficiency from the three default efficiency
curves.</p>
<p>Status: validated (reference: the head splines and the power lines that touch the hydraulic power at the nominal point, and the parabola
<code>1 - (1 - V_flow/V_flow_nominal)^2</code>, by hand).</p>
</html>"));
end Pump_DefaultPower;
