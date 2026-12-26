within TRANSFORMTest.Fluid.Machines;
model Pump_SpeedToZero
  "Pump with a power curve and no volume, its speed ramped to zero: the flow stops and reverses"
  extends TRANSFORM.Icons.Example;
  // A Pump (RPM control through its input port, power curve W = 0.6, 1.25, 1.5 times the ideal
  // design power at 0, 1, 1.5 times the design volume flow, no volume, V = 0) between an inlet
  // boundary and an outlet boundary dp_static above it, behind a suction line with fluid inertia
  // and a linear loss sized so that the design point is at the design flow. The speed falls
  // from the design speed at 10 s to zero at 40 s (the pump clamps it at 1e-3 rpm), so the flow
  // passes zero and the outlet boundary drives it backwards through the stopped pump. Without a
  // volume the pump's balances are regularized below m_flow_small (1 % of m_flow_nominal), so
  // its state stays determined through zero flow.
  //   unitTests.x: line.m_flow, the flow (design flow, through zero, then reverse);
  //   pump.medium.T, the temperature of the water the pump lets out (either direction);
  //   pump.W, the power of the pump from its power curve, which falls with the speed, passes
  //   zero in reverse flow and is 0 at zero speed. Compared with the baseline.
  // By hand: at rest the pump is a flow resistance, the parabola through the ends of its curve,
  //   k = 2*dp_nominal/(1.5*m_flow_nominal)^2, so k*m^2 + R*m = dp_static gives m = 25.987 kg/s backwards.
  // On TRANSFORM main before the zero-flow fix of Pump both tools stop at t = 25.3 s, when the
  // flow passes zero.
  // Not checked: the efficiency eta = W_ideal/W (reported as 0 where |W| <= W_small, but large
  // near the points where W passes zero), a volume, an efficiency characteristic, a shaft
  // (Pump_wShaft_Trip).
  model LineInertia "Fluid line with inertia L/A and a linear loss dp = R*m_flow, no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real LoA(unit="1/m") "Length over flow area";
    parameter Real R(unit="1/(m.s)") "Linear loss coefficient";
    parameter SI.MassFlowRate m_flow_start = 0 "Mass flow rate at the start";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow(start=m_flow_start, fixed=true, stateSelect=StateSelect.prefer);
  equation
    port_a.m_flow = m_flow;
    port_a.m_flow + port_b.m_flow = 0;
    LoA*der(m_flow) = port_a.p - port_b.p - R*m_flow;
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end LineInertia;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_in = 5e5 "Inlet boundary pressure";
  parameter Real LoA(unit="1/m") = 100/(Modelica.Constants.pi/4*0.25^2)
    "Suction line length over flow area (100 m of 0.25 m pipe)";
  parameter SI.PressureDifference dp_static = 1.5e5
    "Outlet boundary above the inlet: without the pump the flow runs backwards";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Design mass flow rate";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Design speed";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  TRANSFORM.Fluid.Machines.Pump pump(redeclare package Medium = Medium, use_port=true,
    N_nominal=N_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in + dp_static - dp_nominal, p_b_start=p_in + dp_static, T_start=T,
    m_flow_start=m_flow_nominal, use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve (
      V_flow_curve={0, 1, 1.5}*pump.V_flow_nominal, W_curve={0.6, 1.25, 1.5}*pump.W_nominal));
  Modelica.Blocks.Sources.Ramp speed(height=-N_nominal, duration=30, offset=N_nominal,
    startTime=10) "Design speed, then a ramp to zero from 10 to 40 s";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1);
  LineInertia line(redeclare package Medium = Medium, LoA=LoA,
    R=(dp_nominal - dp_static)/m_flow_nominal, m_flow_start=m_flow_nominal)
    "Suction line; design point at the design flow";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in + dp_static, T=T, nPorts=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={line.m_flow, pump.medium.T,
    pump.W})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(speed.y, pump.inputSignal);
  connect(inlet.ports[1], line.port_a);
  connect(line.port_b, pump.port_a);
  connect(pump.port_b, outlet.ports[1]);
  annotation (experiment(StopTime=100, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump</code> with a power characteristic and
without a volume passes zero flow when its speed falls to zero.</p>
</html>"));
end Pump_SpeedToZero;
