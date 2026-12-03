within TRANSFORMTest.Fluid.Machines;
model Pump_wShaft_Trip
  "Pump_wShaft without a volume through a motor trip: coast-down to a speed held at zero flow"
  extends TRANSFORM.Icons.Example;
  // A Pump_wShaft (constant efficiency eta, no volume, V = 0) between an inlet boundary and an
  // outlet boundary dp_static above it, behind a suction line with fluid inertia and a linear
  // loss sized so that the design point is at the design flow. A motor holds the design torque
  // on a shaft inertia J and trips to zero torque at t_trip. The pump coasts down until its
  // shutoff head equals dp_static: the flow then stays at zero while the shaft keeps turning,
  // since with a constant efficiency the fluid takes no torque at zero flow. Without a volume the
  // pump's balances are regularized below m_flow_small (1 % of m_flow_nominal), so its state
  // stays determined at zero flow.
  //   unitTests.x: pump.omega, the shaft speed (design speed, then a coast-down to half of it,
  //   78.54 rad/s, by about 40 s); line.m_flow, the flow (design flow, then a decay to zero);
  //   pump.medium.T, the temperature of the water the pump lets out; pump.W_lost, the shaft
  //   power not given to the flowing water (0 outside the band, at most about 10 W inside it).
  //   Compared with the baseline.
  // On TRANSFORM main before the zero-flow fix of Pump_wShaft it does not translate (W_lost is
  // new); without W_lost Dymola stops at t = 144.7 s as the flow decays to zero, and
  // OpenModelica reaches the stop time only after about 450,000 steps, at another temperature.
  // Not checked: a volume, reverse flow, reverse rotation (the speed is clamped at 1e-3 rpm),
  // a power characteristic (Pump_SpeedToZero).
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
  parameter SI.Efficiency eta = 0.8 "Pump efficiency";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  parameter SI.MomentOfInertia J = 5 "Shaft and impeller inertia";
  parameter SI.Time t_trip = 10 "Motor trip";
  final parameter SI.AngularVelocity omega_nominal =
    Modelica.Units.Conversions.from_rpm(N_nominal) "Design speed";
  final parameter SI.Torque tau_nominal = pump.W_nominal/eta/omega_nominal
    "Design shaft torque";
  TRANSFORM.Fluid.Machines.Pump_wShaft pump(redeclare package Medium = Medium,
    N_nominal=N_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in + dp_static - dp_nominal, p_b_start=p_in + dp_static, T_start=T,
    m_flow_start=m_flow_nominal, redeclare model EfficiencyChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (
      eta_constant=eta));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1);
  LineInertia line(redeclare package Medium = Medium, LoA=LoA,
    R=(dp_nominal - dp_static)/m_flow_nominal, m_flow_start=m_flow_nominal)
    "Suction line; design point at the design flow";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in + dp_static, T=T, nPorts=1);
  Modelica.Mechanics.Rotational.Components.Inertia inertia(J=J, phi(start=0, fixed=true),
    w(start=omega_nominal, fixed=true));
  Modelica.Mechanics.Rotational.Sources.Torque motor;
  Modelica.Blocks.Sources.Step tau(height=-tau_nominal, offset=tau_nominal, startTime=t_trip)
    "Design torque, then 0";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pump.omega, line.m_flow,
    pump.medium.T, pump.W_lost})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], line.port_a);
  connect(line.port_b, pump.port_a);
  connect(pump.port_b, outlet.ports[1]);
  connect(tau.y, motor.tau);
  connect(motor.flange, inertia.flange_a);
  connect(inertia.flange_b, pump.shaft);
  annotation (experiment(StopTime=200, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_wShaft</code> without a volume reaches
zero flow after a motor trip and stays there.</p>
</html>"));
end Pump_wShaft_Trip;
