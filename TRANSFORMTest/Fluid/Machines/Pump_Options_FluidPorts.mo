within TRANSFORMTest.Fluid.Machines;
model Pump_Options_FluidPorts
  "Extra fluid ports of Pump_FourQuadrant: a leak from the held water and warmer water injected while the speed falls; mass and energy balances, efficiency"
  extends TRANSFORM.Icons.Example;
  // A Pump_FourQuadrant with a fluid volume V and two extra fluid ports (use_FluidPorts = true)
  // pumps from an inlet tank through a discharge resistance to a tank dp_static higher; the
  // resistance takes the rest of the design pressure rise at the design flow. From the first
  // extra fluid port a leak line (a linear resistance) returns water to a sink at the inlet
  // pressure; into the second a source injects m_flow_inj of water at T_inj.
  // The pump starts in steady state at design speed; from 10 s to 20 s its speed falls by 30 %
  // and the pressure of the held water, the main flow and the leak all fall with it.
  //   unitTests.x[1..2]: the leak flow and the flow through the pump's port_a, compared with
  //   the baseline.
  //   unitTests.x[3]: the mass balance error, m - m(0) minus the time integral of the flows in
  //   through port_a, port_b and the leak; must stay within +-m_tol.
  //   unitTests.x[4]: the energy balance error, U - U(0) minus the time integral of the shaft
  //   power and the enthalpy flows in; must stay within +-E_tol.
  //   unitTests.x[5]: eta_is minus dh_ideal*m_flow/W in steady flow (5-10 s and after 25 s; 0
  //   elsewhere): with the injected water's enthalpy left out of dh the two are equal; must
  //   stay within +-eta_tol.
  // Not checked: nParallel > 1.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_in = 2e5 "Inlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.PressureDifference dp_static = 0.25*dp_nominal "Discharge tank above the inlet";
  parameter SI.MassFlowRate m_flow_nominal = 10 "Design mass flow rate";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Design speed";
  parameter SI.Temperature T = 300 "Water temperature at the boundaries";
  parameter SI.Volume V = 2e-3 "Fluid volume of the pump";
  parameter Real R_leak(unit="1/(m.s)") = 1e6 "Resistance of the leak line";
  parameter SI.MassFlowRate m_flow_inj = 0.5 "Water injected through the second extra port";
  parameter SI.Temperature T_inj = 350 "Temperature of the water injected";
  parameter SI.Mass m_tol = 1e-5 "Bound of unitTests.x[3]";
  parameter SI.Energy E_tol = 10 "Bound of unitTests.x[4]";
  parameter Real eta_tol = 1e-3 "Bound of unitTests.x[5]";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), use_shaft=false,
    controlType="RPM", N_input=N_nominal*(1 - 0.3*ramp.y), V=V,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial, p_a_start=p_in,
    T_a_start=T, use_FluidPorts=true, nFluidPorts=2) "With two extra fluid ports";
  Modelica.Blocks.Sources.Ramp ramp(height=1, duration=10, startTime=10)
    "Fraction of the speed drop";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Inlet tank";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package
      Medium = Medium, R=(dp_nominal - dp_static)/m_flow_nominal) "Discharge resistance";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in + dp_static, T=T, nPorts=1) "Discharge tank";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance leak(redeclare package Medium =
        Medium, R=R_leak) "Leak line";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Leak sink";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inj(redeclare package Medium = Medium,
    m_flow=m_flow_inj, T=T_inj, nPorts=1) "Injection";
  // Balances. The flows do not reverse: in at port_a and through the injection, out at port_b
  // and through the leak.
  SI.MassFlowRate m_flow_in = pump.port_a.m_flow + pump.port_b.m_flow - leak.port_a.m_flow
    - inj.ports[1].m_flow "Mass into the pump";
  SI.Power P_in = pump.nParallel*pump.W + pump.port_a.m_flow*inlet.ports[1].h_outflow
    + pump.port_b.m_flow*resistance.port_b.h_outflow - leak.port_a.m_flow*leak.port_b.h_outflow
    - inj.ports[1].m_flow*inj.ports[1].h_outflow "Energy into the pump";
  Real M_in(unit="kg", start=0, fixed=true) "Mass into the pump since the start";
  SI.Energy E_in(start=0, fixed=true) "Energy into the pump since the start";
  parameter SI.Mass m0(fixed=false) "Mass held at the start";
  parameter SI.Energy U0(fixed=false) "Internal energy held at the start";
  Real dm(unit="kg") = pump.m - m0 - M_in "Mass balance error";
  SI.Energy dU = pump.U - U0 - E_in "Energy balance error";
  Real deta = noEvent(if time > 5 and time < 10 or time > 25 then pump.eta_is - pump.dh_ideal*
    pump.m_flow/pump.W else 0) "Efficiency against that from the shaft power, in steady flow";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={leak.port_a.m_flow,
    pump.port_a.m_flow, dm, dU, deta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  der(pump.medium.p) = 0;
  m0 = pump.m;
  U0 = pump.U;
equation
  der(M_in) = m_flow_in;
  der(E_in) = P_in;
  connect(inlet.ports[1], pump.port_a);
  connect(pump.port_b, resistance.port_a);
  connect(resistance.port_b, outlet.ports[1]);
  connect(pump.fluidPorts[1], leak.port_a);
  connect(leak.port_b, sink.ports[1]);
  connect(inj.ports[1], pump.fluidPorts[2]);
  annotation (experiment(StopTime=30, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: an extra fluid port of <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code>
with a fluid volume, a leak from the held water.</p>
</html>"));
end Pump_Options_FluidPorts;
