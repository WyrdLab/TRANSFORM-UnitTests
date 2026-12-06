within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_ShutOff
  "Pump_FourQuadrant with a fluid volume at rated speed while its discharge valve closes to zero flow"
  extends TRANSFORM.Icons.Example;
  // One Pump_FourQuadrant at rated speed (use_shaft = false, controlType RPM) with a fluid volume
  // V, a user curve with efficiency data from zero flow (head 2, 1, 0 and efficiency 0.8 at 0, 1
  // and 1.5 times the rated flow, joined to the reference set Radial), between a suction tank,
  // a suction line with fluid inertia and a quadratic loss, a linear valve and a discharge tank
  // dp_static above the suction tank. The loop is sized for the rated point at full opening. From
  // t_close the valve closes to zero over 5 s: the flow passes the shut-off band of the efficiency
  // data (below half the rated flow the torque runs to the reference set's shut-off torque) and
  // stops; the pump keeps turning at rated speed and all its shaft power heats the fluid it holds,
  // whose temperature then rises steadily. The held fluid is compressible (its pressure is a
  // state, which lets the valve shut against the line's inertia), and the run starts steady: its
  // enthalpy by SteadyStateInitial, its pressure by the initial equation below (the class leaves
  // that pressure to the circuit), the line's flow by der(m_flow) = 0.
  //   unitTests.x: the pump's flow, shaft power, and the temperature of the fluid it holds (the
  //   fluid it delivers).
  // Not checked: a closed valve with reverse flow, shaft friction.
  model LineInertia
    "Fluid line with inertia L/A and a quadratic loss (linear below m_flow_small), no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real LoA(unit="1/m") "Length over flow area";
    parameter Real K(unit="1/(kg.m)")
      "Loss coefficient: dp = K*m_flow*sqrt(m_flow^2 + m_flow_small^2)";
    parameter SI.MassFlowRate m_flow_small "Below this flow the loss turns linear (smoothly)";
    parameter SI.MassFlowRate m_flow_start = 0 "Mass flow rate at the start (steady)";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow(start=m_flow_start, stateSelect=StateSelect.prefer);
  initial equation
    der(m_flow) = 0;
  equation
    port_a.m_flow = m_flow;
    port_a.m_flow + port_b.m_flow = 0;
    LoA*der(m_flow) = port_a.p - port_b.p - K*m_flow*sqrt(m_flow^2 + m_flow_small^2);
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end LineInertia;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p_suction, T_start=T);
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.Height head_nominal = 30 "Rated head";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Rated speed";
  parameter SI.Temperature T = 300 "Water temperature in both tanks";
  parameter SI.Pressure p_suction = 2e5 "Pump suction pressure at the rated point";
  parameter SI.Volume V = 0.01 "Fluid volume of the pump";
  parameter SI.Time t_close = 10 "The valve starts to close";
  final parameter SI.Density d_nominal = Medium.density_pTX(p_suction, T, Medium.X_default)
    "Density at the suction";
  final parameter SI.PressureDifference dp_nominal = d_nominal*Modelica.Constants.g_n*head_nominal
    "Rated pressure rise";
  final parameter SI.VolumeFlowRate V_flow_nominal = m_flow_nominal/d_nominal "Rated volume flow";
  parameter SI.PressureDifference dp_static = 0.5*dp_nominal "Discharge tank above the suction tank";
  parameter SI.PressureDifference dp_line = 0.25*dp_nominal "Suction line loss at the rated flow";
  parameter Real LoA(unit="1/m") = 20/(Modelica.Constants.pi/4*0.2^2)
    "Suction line length over flow area (20 m of 0.2 m pipe)";
  parameter SI.MassFlowRate m_flow_small = 0.01*m_flow_nominal "Loss turns linear below this flow";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_suction + dp_line, T=T, nPorts=1) "Suction tank";
  LineInertia line(redeclare package Medium = Medium, LoA=LoA,
    K=dp_line/(m_flow_nominal*sqrt(m_flow_nominal^2 + m_flow_small^2)),
    m_flow_small=m_flow_small, m_flow_start=m_flow_nominal) "Suction line";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_suction,
    T_a_start=T, V=V,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial, use_shaft=false,
    controlType="RPM", use_curve=true, V_flow_curve=V_flow_nominal*{0, 1, 1.5},
    head_curve=head_nominal*{2, 1, 0}, eta_curve=fill(0.8, 3))
    "Rated speed; user curve with efficiency data from zero flow";
  TRANSFORM.Fluid.Valves.ValveLinear valve(redeclare package Medium = Medium,
    dp_nominal=dp_nominal - dp_static - dp_line, m_flow_nominal=m_flow_nominal)
    "Discharge valve, sized for the rated point at full opening";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_suction + dp_line + dp_static, T=T, nPorts=1) "Discharge tank";
  Modelica.Blocks.Sources.Ramp opening(height=-1, duration=5, offset=1, startTime=t_close)
    "Valve closes to zero over 5 s";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pump.m_flow, pump.W,
    pump.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  der(pump.medium.p) = 0;
equation
  connect(inlet.ports[1], line.port_a);
  connect(line.port_b, pump.port_a);
  connect(pump.port_b, valve.port_a);
  connect(valve.port_b, outlet.ports[1]);
  connect(opening.y, valve.opening);
  annotation (experiment(StopTime=60, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with a fluid volume
at rated speed against a closing valve, through the shut-off band of its efficiency data to zero
flow, where all shaft power heats the fluid it holds.</p>
</html>"));
end Pump_FourQuadrant_ShutOff;
