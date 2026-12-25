within TRANSFORMTest.Fluid.Machines;
model Pump_StartInFlow
  "Shaft-driven simple pumps started from rest while fluid already flows through them, forward and in reverse"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.MassFlowRate m_flow_nominal=40 "Nominal flow of each pump";
  parameter SI.PressureDifference dp_nominal=2.5e5 "Nominal pressure rise of each pump";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Nominal speed";
  parameter SI.Efficiency eta=0.75 "Pump efficiency";
  parameter SI.Torque tau_motor=70 "Motor torque";
  parameter SI.Pressure p=5e5 "Pressure at the inlet";
  parameter SI.PressureDifference dp_ends[4]={1e5,-1e5,1e5,-1e5}
    "Inlet minus outlet pressure: forward flow at rest for the first pump of each pair, reverse flow for the second";
  TRANSFORM.Fluid.Machines.Pump_wShaft pumpA[2](
    redeclare each package Medium = Medium,
    each N_nominal=N_nominal,
    each m_flow_nominal=m_flow_nominal,
    each dp_nominal=dp_nominal,
    each p_a_start=p,
    each p_b_start=p,
    each T_start=300,
    redeclare each model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.Quadratic,
    redeclare each model EfficiencyChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (eta_constant=eta)) "Forward, reverse";
  TRANSFORM.Fluid.Machines.Pump_Mechanical pumpB[2](
    redeclare each package Medium = Medium,
    each N_nominal=N_nominal,
    each m_flow_nominal=m_flow_nominal,
    each dp_nominal=dp_nominal,
    each p_a_start=p,
    each p_b_start=p,
    each T_a_start=300,
    redeclare each model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Quadratic,
    redeclare each model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta)) "Forward, reverse";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance line[4](
    redeclare each package Medium = Medium,
    each R=dp_nominal/m_flow_nominal) "Discharge line with a linear loss";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(
    redeclare package Medium = Medium,
    p=p,
    T=300,
    nPorts=4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[4](
    redeclare each package Medium = Medium,
    p=p .- dp_ends,
    each T=300,
    each nPorts=1);
  Modelica.Mechanics.Rotational.Components.Inertia inertia[4](
    each J=4,
    each phi(start=0, fixed=true),
    each w(start=0, fixed=true)) "Shaft at rest";
  Modelica.Mechanics.Rotational.Sources.ConstantTorque motor[4](each tau_constant=tau_motor);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={inertia[1].w,inertia[2].w,inertia[3].w,inertia[4].w,line[1].m_flow,line[2].m_flow,line[3].m_flow,line[4].m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(motor.flange, inertia.flange_a);
  connect(inertia[1:2].flange_b, pumpA.shaft);
  connect(inertia[3:4].flange_b, pumpB.shaft);
  connect(inlet.ports[1:2], pumpA.port_a);
  connect(inlet.ports[3:4], pumpB.port_a);
  connect(pumpA.port_b, line[1:2].port_a);
  connect(pumpB.port_b, line[3:4].port_a);
  connect(line.port_b, outlet.ports[1]);
  annotation (experiment(StopTime=30, Interval=0.05, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Pump_wShaft</code> and <code>Pump_Mechanical</code> with a shaft that starts at rest while a pressure difference of 1 bar drives water through
the pump, forward and in reverse. A constant torque of 70 N.m turns each pump, with an inertia of 4 kg.m2 and a quadratic head curve, up to speed against a linear loss. The
pumps are outside their normal range at the start, which gives a warning.</p>
<p>x[1] to x[4]: shaft speed of <code>Pump_wShaft</code> (forward, reverse) and <code>Pump_Mechanical</code> (forward, reverse). x[5] to x[8]: their flow.</p>
<p>Status: validated (reference: the balance of the shaft integrated outside the library, with the flow from the head curve and the loss).</p>
</html>"));
end Pump_StartInFlow;
