within TRANSFORMTest.Fluid.Machines;
model Pump_SmallReverseFlow
  "Pumps with an efficiency and no volume, their flow forced through zero: the water takes the shaft power also in a small reverse flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter Integer nParallel=2 "Pumps in each group";
  parameter SI.MassFlowRate m_flow_nominal=25 "Nominal flow of each pump";
  parameter SI.PressureDifference dp_nominal=4e5 "Nominal pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Nominal speed";
  parameter SI.MassFlowRate m_flow_small=0.5 "Reverse flow at which the shaft power changes sign";
  parameter SI.Efficiency eta=0.7 "Pump efficiency";
  parameter SI.Pressure p=20e5 "Pressure at port_b";
  parameter SI.Temperature T=300 "Temperature of the water that enters";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpA(
    redeclare package Medium = Medium,
    nParallel=nParallel,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=Medium.d_const,
    m_flow_small=m_flow_small,
    controlType="RPM",
    p_a_start=p - 2*dp_nominal,
    p_b_start=p,
    T_a_start=T,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta));
  TRANSFORM.Fluid.Machines.Pump_Mechanical pumpB(
    redeclare package Medium = Medium,
    nParallel=nParallel,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=Medium.d_const,
    m_flow_small=m_flow_small,
    p_a_start=p - 2*dp_nominal,
    p_b_start=p,
    T_a_start=T,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta));
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed shaft(w_fixed=Modelica.Units.Conversions.from_rpm(N_nominal));
  Modelica.Blocks.Sources.Ramp m_flow(offset=nParallel*1.5, height=-nParallel*3, duration=10) "Flow of each group";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[2](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    each T=T,
    each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p,
    T=T,
    nPorts=2);
  SI.Power Ps_water[2]=-{pumpA.port_a.m_flow*actualStream(pumpA.port_a.h_outflow) + pumpA.port_b.m_flow*actualStream(pumpA.port_b.h_outflow),
      pumpB.port_a.m_flow*actualStream(pumpB.port_a.h_outflow) + pumpB.port_b.m_flow*actualStream(pumpB.port_b.h_outflow)}
    "Power that the water takes in each group";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Ps_water[1],Ps_water[2],nParallel*pumpA.W,nParallel*pumpB.W})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source[1].m_flow_in);
  connect(m_flow.y, source[2].m_flow_in);
  connect(source[1].ports[1], pumpA.port_a);
  connect(source[2].ports[1], pumpB.port_a);
  connect(pumpA.port_b, outlet.ports[1]);
  connect(pumpB.port_b, outlet.ports[2]);
  connect(shaft.flange, pumpB.shaft);
  annotation (experiment(StopTime=10, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the energy balance of <code>Pump_Controlled</code> and <code>Pump_Mechanical</code> with an efficiency and without a volume. The flow of two parallel pumps at
nominal speed falls from 6 % of the nominal flow through zero to as much reverse flow. In reverse flow the shaft power changes its sign at
<code>m_flow_small</code>; the water takes or gives the same power.</p>
<ul>
<li>x[1], x[2]: power that the water takes in <code>Pump_Controlled</code> and <code>Pump_Mechanical</code>, from the flows and enthalpies at the ports.</li>
<li>x[3], x[4]: their shaft powers.</li>
</ul>
<p>Status: validated (reference: head curve, efficiency and energy balance by hand).</p>
</html>"));
end Pump_SmallReverseFlow;
