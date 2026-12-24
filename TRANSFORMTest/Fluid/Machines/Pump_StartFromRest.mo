within TRANSFORMTest.Fluid.Machines;
model Pump_StartFromRest
  "Shaft-driven simple pumps started from rest by a constant torque"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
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
  parameter SI.MassFlowRate m_flow_nominal=40 "Nominal flow of each pump";
  parameter SI.PressureDifference dp_nominal=2.5e5 "Nominal pressure rise of each pump";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Nominal speed";
  parameter SI.Efficiency eta=0.75 "Pump efficiency";
  parameter SI.Torque tau_motor=70 "Motor torque";
  parameter SI.Pressure p=2e5 "Pressure at both ends of the line";
  TRANSFORM.Fluid.Machines.Pump_wShaft pumpA(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    p_a_start=p,
    p_b_start=p,
    T_start=300,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (eta_constant=eta)) "Quadratic head curve";
  TRANSFORM.Fluid.Machines.Pump_Mechanical pumpB(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    p_a_start=p,
    p_b_start=p,
    T_a_start=300,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta)) "Default flow curve";
  LineInertia line[2](
    redeclare each package Medium = Medium,
    each LoA=2000,
    each R=dp_nominal/m_flow_nominal) "Suction line with inertia and a linear loss";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(
    redeclare package Medium = Medium,
    p=p,
    T=300,
    nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p,
    T=300,
    nPorts=2);
  Modelica.Mechanics.Rotational.Components.Inertia inertia[2](
    each J=4,
    each phi(start=0, fixed=true),
    each w(start=0, fixed=true)) "Shaft at rest";
  Modelica.Mechanics.Rotational.Sources.ConstantTorque motor[2](each tau_constant=tau_motor);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={inertia[1].w,inertia[2].w,line[1].m_flow,line[2].m_flow,pumpA.shaft.tau,pumpB.shaft.tau})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(motor.flange, inertia.flange_a);
  connect(inertia[1].flange_b, pumpA.shaft);
  connect(inertia[2].flange_b, pumpB.shaft);
  connect(inlet.ports, line.port_a);
  connect(line[1].port_b, pumpA.port_a);
  connect(line[2].port_b, pumpB.port_a);
  connect(pumpA.port_b, outlet.ports[1]);
  connect(pumpB.port_b, outlet.ports[2]);
  annotation (experiment(StopTime=30, Interval=0.05, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Pump_wShaft</code> and <code>Pump_Mechanical</code> with a shaft that starts at rest. A constant torque of 70 N.m turns each pump, with an inertia
of 4 kg.m2, up to speed; a line with inertia and a linear loss joins its two ports. The pumps are outside their normal range at the start, which gives a warning, and the
shaft torque there is zero.</p>
<p>x[1], x[2]: shaft speed. x[3], x[4]: flow. x[5], x[6]: shaft torque.</p>
<p>Status: validated (reference: the two balances, of the shaft and of the line, integrated by hand with the head curve and the constant efficiency).</p>
</html>"));
end Pump_StartFromRest;
