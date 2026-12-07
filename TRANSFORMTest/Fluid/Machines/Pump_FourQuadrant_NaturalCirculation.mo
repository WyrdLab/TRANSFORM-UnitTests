within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_NaturalCirculation
  "Pump_FourQuadrant on a shaft in a closed loop with a heater below a cooler: the motor trips and the flow settles into natural circulation through the freewheeling pump"
  extends TRANSFORM.Icons.Example;
  // A closed water loop: pump (bottom) -> heater -> riser (H_loop up) -> cooler -> downcomer
  // (H_loop down) -> loop loss -> pump, pressurized at the pump suction through a surge line. The
  // pump (rated point only, reference set Radial, no friction) runs at rated speed on a shaft; the
  // loop loss is sized so that the rated head drives the rated flow. The heater adds the power that
  // heats the rated flow by dT_forced and stays on after the trip; the cooler gives it to a sink set
  // so that the cold leg is at T in forced flow. At t_trip the motor torque drops to 0: the pump
  // coasts down and the flow falls until the buoyancy of the hot riser against the cold downcomer
  // drives it alone, through the pump, which the flow keeps turning forwards (freewheeling). The
  // riser and downcomer use the mean-property flow model (useUpstreamScheme = false).
  //   unitTests.x: the loop flow, the shaft speed, the heater outlet temperature and the pump
  //   discharge pressure.
  // Not checked: a pump held at zero speed, flow reversal, shaft friction.
  model LineInertia
    "Fluid line with inertia L/A and a quadratic loss (linear below m_flow_small), no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real LoA(unit="1/m") "Length over flow area";
    parameter Real K(unit="1/(kg.m)")
      "Loss coefficient: dp = K*m_flow*sqrt(m_flow^2 + m_flow_small^2)";
    parameter SI.MassFlowRate m_flow_small "Below this flow the loss turns linear (smoothly)";
    parameter SI.MassFlowRate m_flow_start "Mass flow rate at the start (fixed)";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow(start=m_flow_start, fixed=true, stateSelect=StateSelect.prefer);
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
  inner TRANSFORM.Fluid.System system(p_start=p_sys, T_start=T);
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.Height head_nominal = 30 "Rated head";
  parameter SI.AngularVelocity omega_nominal = Modelica.Units.Conversions.from_rpm(1500)
    "Rated speed";
  parameter SI.MomentOfInertia J = 5 "Inertia of motor, shaft and impeller";
  parameter SI.Temperature T = 300 "Cold-leg temperature in forced flow";
  parameter SI.Pressure p_sys = 3e5 "Pressurizer pressure, at the pump suction";
  parameter SI.Length H_loop = 10 "Elevation of the cooler above the heater";
  parameter SI.Length D_loop = 0.2 "Riser and downcomer diameter";
  parameter Integer nV = 5 "Volumes in the riser and in the downcomer";
  parameter SI.TemperatureDifference dT_forced = 5 "Heater temperature rise at the rated flow";
  parameter SI.ThermalConductance G_cooler = 1e6 "Cooler conductance to its sink";
  parameter SI.Volume V_hx = 0.1 "Heater and cooler fluid volume";
  parameter Real LoA(unit="1/m") = 20/(Modelica.Constants.pi/4*D_loop^2)
    "Inertia of the loop loss: 20 m of the loop's pipe, length over flow area";
  parameter SI.Time t_trip = 100 "Motor trip";
  final parameter SI.Density d_nominal = Medium.density_pTX(p_sys, T, Medium.X_default)
    "Density at the rated point";
  final parameter SI.PressureDifference dp_nominal = d_nominal*Modelica.Constants.g_n*head_nominal
    "Rated pressure rise";
  final parameter SI.MassFlowRate m_flow_small = 0.01*m_flow_nominal
    "The loop loss turns linear below this flow";
  final parameter SI.SpecificHeatCapacity cp = Medium.specificHeatCapacityCp(
    Medium.setState_pTX(p_sys, T, Medium.X_default));
  final parameter SI.HeatFlowRate Q_heater = m_flow_nominal*cp*dT_forced
    "Heater power, kept on after the trip";
  final parameter SI.Pressure p_hot = p_sys + dp_nominal "Pump discharge and heater pressure";
  final parameter SI.Pressure p_top = p_hot - d_nominal*Modelica.Constants.g_n*H_loop
    "Cooler pressure";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, d_nominal=d_nominal,
    omega_nominal=omega_nominal, p_a_start=p_sys, T_a_start=T)
    "Rated point only, no friction, no fluid volume";
  TRANSFORM.Fluid.Volumes.SimpleVolume heater(redeclare package Medium = Medium,
    p_start=p_hot, T_start=T + dT_forced, use_HeatPort=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V_hx))
    "Heater, at the bottom";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface riser(redeclare package Medium = Medium,
    exposeState_a=false, exposeState_b=false, p_a_start=p_hot, p_b_start=p_top,
    T_a_start=T + dT_forced, m_flow_a_start=m_flow_nominal,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
      dimension=D_loop, length=H_loop, angle=Modelica.Constants.pi/2, nV=nV),
    redeclare model FlowModel =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
      (useUpstreamScheme=false)) "Hot leg, up";
  TRANSFORM.Fluid.Volumes.SimpleVolume cooler(redeclare package Medium = Medium,
    p_start=p_top, T_start=T, use_HeatPort=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V_hx))
    "Cooler, at the top";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface downcomer(redeclare package Medium =
      Medium, exposeState_a=false, exposeState_b=true, p_a_start=p_top, p_b_start=p_hot,
    T_a_start=T, m_flow_a_start=m_flow_nominal,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
      dimension=D_loop, length=H_loop, angle=-Modelica.Constants.pi/2, nV=nV),
    redeclare model FlowModel =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
      (useUpstreamScheme=false)) "Cold leg, down";
  LineInertia line(redeclare package Medium = Medium, LoA=LoA,
    K=dp_nominal/(m_flow_nominal*sqrt(m_flow_nominal^2 + m_flow_small^2)),
    m_flow_small=m_flow_small, m_flow_start=m_flow_nominal)
    "Loop loss (quadratic) and fluid inertia, sized so that the rated head drives the rated flow";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT pressurizer(redeclare package Medium = Medium,
    p=p_sys, T=T, nPorts=1) "Pressurizer";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance surge(redeclare package Medium =
      Medium, R=1e3) "Surge line";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat(Q_flow=Q_heater)
    "Heater power";
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance coolerG(R_val=1/G_cooler)
    "Cooler conductance";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature sink(T=T - Q_heater/G_cooler)
    "Cooler sink, so that the cooler outlet is at T in forced flow";
  Modelica.Mechanics.Rotational.Components.Inertia inertia(J=J, phi(start=0, fixed=true),
    w(start=omega_nominal, fixed=true)) "Motor, shaft and impeller";
  Modelica.Mechanics.Rotational.Sources.Torque motor "Motor torque";
  Modelica.Blocks.Sources.Step trip(height=-pump.tau_shaft_nominal,
    offset=pump.tau_shaft_nominal, startTime=t_trip) "Shaft torque of the rated point, then 0";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pump.m_flow, pump.omega,
    heater.medium.T, pump.port_b.p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(pump.port_b, heater.port_a);
  connect(heater.port_b, riser.port_a);
  connect(riser.port_b, cooler.port_a);
  connect(cooler.port_b, downcomer.port_a);
  connect(downcomer.port_b, line.port_a);
  connect(line.port_b, pump.port_a);
  connect(pressurizer.ports[1], surge.port_a);
  connect(surge.port_b, pump.port_a);
  connect(heat.port, heater.heatPort);
  connect(cooler.heatPort, coolerG.port_a);
  connect(coolerG.port_b, sink.port);
  connect(trip.y, motor.tau);
  connect(motor.flange, inertia.flange_a);
  connect(inertia.flange_b, pump.shaft);
  annotation (experiment(StopTime=1500, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    // OpenModelica (1.27) starts with global homotopy whenever a model contains homotopy()
    // (here through the pipes' flow models), and that start fails on this loop (IF97 called with
    // negative pressures); a start without homotopy works. Dymola ignores this flag.
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> on a shaft in a closed
loop heated below and cooled above: after a motor trip the flow settles into natural circulation
through the freewheeling pump.</p>
</html>"));
end Pump_FourQuadrant_NaturalCirculation;
