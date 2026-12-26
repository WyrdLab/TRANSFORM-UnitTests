within TRANSFORMTest.Fluid.Machines;
model Pump_TripAtRest
  "Shaft-driven simple pumps with an efficiency stay at zero flow after a motor trip, also after a small rise of the back pressure"
  extends TRANSFORM.Icons.Example;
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
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.MassFlowRate m_flow_nominal=50 "Nominal flow of each pump";
  parameter SI.PressureDifference dp_nominal=3e5 "Nominal pressure rise of each pump";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1500 "Nominal speed";
  parameter SI.Efficiency eta=0.8 "Pump efficiency";
  parameter SI.Pressure p=5e5 "Pressure at the inlet";
  parameter SI.PressureDifference dp_static=1.5e5 "Outlet above the inlet";
  parameter SI.PressureDifference dp_step=1000 "Rise of the outlet pressure at 100 s";
  final parameter SI.AngularVelocity omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal) "Nominal speed";
  final parameter SI.Torque tau_nominal=m_flow_nominal/995.586*dp_nominal/eta/omega_nominal "Shaft torque at the nominal point";
  TRANSFORM.Fluid.Machines.Pump_wShaft pumpA(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    p_a_start=p + dp_static - dp_nominal,
    p_b_start=p + dp_static,
    T_start=300,
    m_flow_start=m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (eta_constant=eta));
  TRANSFORM.Fluid.Machines.Pump_Mechanical pumpB(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    p_a_start=p + dp_static - dp_nominal,
    p_b_start=p + dp_static,
    T_a_start=300,
    m_flow_start=m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta));
  LineInertia line[2](
    redeclare each package Medium = Medium,
    each LoA=100/(Modelica.Constants.pi/4*0.25^2),
    each R=(dp_nominal - dp_static)/m_flow_nominal,
    each m_flow_start=m_flow_nominal) "Suction line, 100 m of 0.25 m pipe";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(
    redeclare package Medium = Medium,
    p=p,
    T=300,
    nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=300,
    nPorts=2);
  Modelica.Blocks.Sources.Step p_out(
    height=dp_step,
    offset=p + dp_static,
    startTime=100) "Outlet pressure";
  Modelica.Mechanics.Rotational.Components.Inertia inertia[2](
    each J=5,
    each phi(start=0, fixed=true),
    each w(start=omega_nominal, fixed=true)) "Shaft at nominal speed";
  Modelica.Mechanics.Rotational.Sources.Torque motor[2];
  Modelica.Blocks.Sources.Step tau[2](
    each height=-tau_nominal,
    each offset=tau_nominal,
    each startTime=10) "Motor torque, 0 after the trip";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={inertia[1].w,inertia[2].w,line[1].m_flow,line[2].m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_out.y, outlet.p_in);
  connect(tau.y, motor.tau);
  connect(motor.flange, inertia.flange_a);
  connect(inertia[1].flange_b, pumpA.shaft);
  connect(inertia[2].flange_b, pumpB.shaft);
  connect(inlet.ports, line.port_a);
  connect(line[1].port_b, pumpA.port_a);
  connect(line[2].port_b, pumpB.port_a);
  connect(pumpA.port_b, outlet.ports[1]);
  connect(pumpB.port_b, outlet.ports[2]);
  annotation (experiment(StopTime=200, Interval=0.05, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Pump_wShaft</code> and <code>Pump_Mechanical</code> with a constant efficiency after a motor trip at 10 s. The outlet is 1.5 bar above the inlet.
The pumps coast down to the speed at which their head at zero flow equals this pressure difference, and the flow stays at zero. At 100 s the outlet pressure rises by 1000 Pa.
The small reverse flow that follows drives the shafts, whose speed rises until the flow is zero again. If a small reverse flow took power from the shaft instead, the pumps
would end at rest with 25 kg/s of reverse flow. The absence of flow gives a warning.</p>
<p>x[1], x[2]: shaft speed of <code>Pump_wShaft</code> and <code>Pump_Mechanical</code>. x[3], x[4]: their flow.</p>
<p>Status: validated (reference: the balances of the shaft and of the line integrated outside the library, with the flow from the head curve).</p>
</html>"));
end Pump_TripAtRest;
