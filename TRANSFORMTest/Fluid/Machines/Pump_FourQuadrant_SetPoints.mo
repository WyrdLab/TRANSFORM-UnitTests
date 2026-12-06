within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_SetPoints
  "Pump_FourQuadrant with the pressure-rise and suction-pressure set points ramped, the flow and speed solved"
  extends TRANSFORM.Icons.Example;
  // Two Pump_FourQuadrant without a shaft (use_shaft = false), rated point only (reference set
  // Radial), constant-density water. Each sits in a circuit with a linear resistance R =
  // dp_nominal/m_flow_nominal and no static head, so the rated pressure rise gives the rated flow.
  //   pD (controlType dp, set point from inputSignal in bar, k_inputSignal = 1e5): between two
  //     boundaries at p_in, the resistance downstream. The pressure rise is ramped from
  //     dp_nominal to 0.3*dp_nominal; the flow is dp/R and the speed is solved from the map.
  //   pA (controlType pressure_a, p_input bound to a ramp): the resistance sits upstream, between
  //     a suction tank and the discharge boundary both dp_nominal above p_in. The suction pressure
  //     is ramped from p_in to p_in + 0.5*dp_nominal, so the loss and the pump's rise both fall
  //     from dp_nominal to 0.5*dp_nominal; the flow and the speed are solved.
  // Both start at the rated point (flow m_flow_nominal, speed omega_nominal).
  //   unitTests.x: the speed and the flow of pD and pA.
  // Not checked: pressure_b with use_port, set points the map cannot meet.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 5e5 "Pressure of the boundaries";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 3e5 "Rated pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Rated speed";
  parameter Real rD = 0.3 "Pressure rise of pD at the end of its ramp, over rated";
  parameter Real rA = 0.5 "Pressure rise of pA at the end of its ramp, over rated";
  final parameter TRANSFORM.Units.HydraulicResistance R = dp_nominal/m_flow_nominal
    "Resistance: the rated flow needs the rated rise";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pD(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="dp", use_port=true, k_inputSignal=1e5)
    "Pressure-rise set point, in bar";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pA(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="pressure_a", p_input=pA_set.y) "Suction-pressure set point";
  Modelica.Blocks.Sources.Ramp dp_set(height=(rD - 1)*dp_nominal/1e5, offset=dp_nominal/1e5,
    duration=10, startTime=0) "Pressure rise of pD, bar";
  Modelica.Blocks.Sources.Ramp pA_set(height=(1 - rA)*dp_nominal, offset=p_in, duration=10,
    startTime=0) "Suction pressure of pA";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletD(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Suction of pD";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outletD(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Discharge of pD";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletA(redeclare package Medium = Medium,
    p=p_in + dp_nominal, T=T, nPorts=1) "Suction tank of pA, upstream of resA";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outletA(redeclare package Medium = Medium,
    p=p_in + dp_nominal, T=T, nPorts=1) "Discharge of pA";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resD(redeclare package Medium =
        Medium, R=R) "Downstream of pD";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resA(redeclare package Medium =
        Medium, R=R) "Upstream of pA";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pD.omega, pD.m_flow, pA.omega,
    pA.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inletD.ports[1], pD.port_a);
  connect(pD.port_b, resD.port_a);
  connect(resD.port_b, outletD.ports[1]);
  connect(inletA.ports[1], resA.port_a);
  connect(resA.port_b, pA.port_a);
  connect(pA.port_b, outletA.ports[1]);
  connect(dp_set.y, pD.inputSignal);
  annotation (experiment(StopTime=10, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with the
<code>dp</code> set point (from <code>inputSignal</code> with <code>k_inputSignal</code>) and the
<code>pressure_a</code> set point, both ramped: the flow and the speed that meet them.</p>
</html>"));
end Pump_FourQuadrant_SetPoints;
