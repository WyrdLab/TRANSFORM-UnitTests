within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_TripFriction
  "Pump_FourQuadrant on a shaft with friction: the motor trips, the flow reverses and the pump turns backwards"
  extends TRANSFORM.Icons.Example;
  // One Pump_FourQuadrant on a shaft (rated point only, reference set Radial) with shaft friction
  // c0 = 0.02 and c2 = 0.03 (5 % of the rated torque at rated speed), between a suction line from a
  // suction tank and a discharge line to a tank dp_static above it (it stands for a second pump
  // pushing back). The motor holds the shaft torque of the rated point, friction included; at
  // t_trip it drops to 0. The pump coasts down, the discharge tank turns the flow around (at about
  // 15 s), and the reversed flow drives the pump backwards (from about 36 s) towards the speed where
  // the hydraulic torque and the friction balance (runaway). The friction opposes the rotation in
  // both directions, so after the reversal it slows the backward run.
  //   unitTests.x: the shaft speed and the flow.
  // Not checked: the friction part c1, a fluid volume in the pump.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p_suction, T_start=T);
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.Height head_nominal = 30 "Rated head";
  parameter SI.AngularVelocity omega_nominal = Modelica.Units.Conversions.from_rpm(1500)
    "Rated speed";
  parameter SI.Temperature T = 300 "Water temperature in both tanks";
  parameter SI.Pressure p_suction = 2e5 "Pump suction pressure at the rated point";
  parameter SI.MomentOfInertia J = 5 "Inertia of motor, shaft and impeller";
  parameter SI.Time t_trip = 10 "Motor trip";
  final parameter SI.Density d_suction = Medium.density_pTX(p_suction, T, Medium.X_default)
    "Density at the suction";
  final parameter SI.PressureDifference dp_nominal = d_suction*Modelica.Constants.g_n*head_nominal
    "Rated pressure rise";
  parameter SI.PressureDifference dp_static = 0.5*dp_nominal
    "Discharge tank above the suction tank";
  parameter SI.PressureDifference dp_line = 0.25*dp_nominal "Suction line loss at the rated flow";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT suctionTank(redeclare package Medium = Medium,
    p=p_suction + dp_line, T=T, nPorts=1) "Suction tank";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance suctionLine(redeclare package
      Medium = Medium, R=dp_line/m_flow_nominal) "Suction line";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, omega_nominal=omega_nominal,
    p_a_start=p_suction, T_a_start=T, c0=0.02, c2=0.03) "Shaft friction, no fluid volume";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance dischargeLine(redeclare package
      Medium = Medium, R=(dp_nominal - dp_static - dp_line)/m_flow_nominal)
    "Discharge line and valve";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT dischargeTank(redeclare package Medium = Medium,
    p=p_suction + dp_line + dp_static, T=T, nPorts=1)
    "Discharge tank, dp_static above the suction tank";
  Modelica.Mechanics.Rotational.Components.Inertia inertia(J=J, phi(start=0, fixed=true),
    w(start=omega_nominal, fixed=true)) "Motor, shaft and impeller";
  Modelica.Mechanics.Rotational.Sources.Torque motor "Motor torque";
  Modelica.Blocks.Sources.Step trip(height=-pump.tau_shaft_nominal,
    offset=pump.tau_shaft_nominal, startTime=t_trip)
    "Shaft torque of the rated point (friction included), then 0";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pump.omega, pump.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(suctionTank.ports[1], suctionLine.port_a);
  connect(suctionLine.port_b, pump.port_a);
  connect(pump.port_b, dischargeLine.port_a);
  connect(dischargeLine.port_b, dischargeTank.ports[1]);
  connect(trip.y, motor.tau);
  connect(motor.flange, inertia.flange_a);
  connect(inertia.flange_b, pump.shaft);
  annotation (experiment(StopTime=100, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> on a shaft with
friction through a motor trip into reverse flow and reverse rotation: the friction opposes the
rotation in both directions.</p>
</html>"));
end Pump_FourQuadrant_TripFriction;
