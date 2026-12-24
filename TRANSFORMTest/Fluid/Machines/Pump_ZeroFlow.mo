within TRANSFORMTest.Fluid.Machines;
model Pump_ZeroFlow
  "Pump (nParallel = 2) with and without a volume, its flow held at exactly zero and then reversed"
  extends TRANSFORM.Icons.Example;
  // Three groups of two parallel Pumps (nParallel = 2) at their design speed in water carrying a
  // trace substance. The flow is imposed at port_a: the design flow of both pumps until 10 s, a
  // ramp to exactly zero at 40 s, zero until 50 s, then a ramp to -0.5 times the design flow at
  // 65 s. The outlet is a fixed pressure; the inflow carries C = 1 at port_a and C = 0 at port_b.
  //   pumpA: power curve (W = 0.6, 1.25, 1.5 times the ideal design power at 0, 1, 1.5 times the
  //          design volume flow), no volume (V = 0). Below m_flow_small (1 % of m_flow_nominal) its
  //          balances are regularized, so at zero flow the fluid it lets out takes the upstream
  //          state (the mean of both inflows at exactly zero flow) plus W_total/(nParallel*
  //          m_flow_small/2).
  //   pumpB: pumpA with a volume V = 1 L: the held water takes all the shaft power and heats
  //          while the flow is zero.
  //   pumpC: a power curve with 0 W at zero flow, V = 0: its efficiency eta = W_ideal/W is
  //          reported as 0 where |W| <= W_small.
  //   unitTests.x: pumpA.medium.T, the temperature of the water pumpA lets out (either
  //   direction), about 8.7 K above the inlet while the flow is zero; pumpA.W_lost, all of the
  //   shaft power of both pumps while the flow is zero (2*0.6*W_nominal), 0 outside the band;
  //   pumpA.C[1], the trace substance it lets out, 1 in forward flow, 0.5 at zero flow, 0 in
  //   reverse flow; pumpC.eta, 0 at zero flow (about 2 just before); pumpB.medium.T, the held
  //   water's temperature, about 47 K above the inlet after the 10 s at zero flow. Compared with
  //   the baseline.
  // On TRANSFORM main before the zero-flow fix of Pump it does not translate (W_lost is new);
  // without W_lost both tools stop at t = 40 s, when the flow reaches zero.
  // Not checked: zero speed (Pump_SpeedToZero), a shaft (Pump_wShaft_Trip), an efficiency
  // characteristic, nParallel = 1.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"tracer"});
  parameter Integer nParallel = 2 "Pumps in each group";
  parameter SI.Pressure p_out = 20e5 "Outlet pressure, high enough for every head on the way";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise of one pump";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Design mass flow rate of one pump";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  parameter Real C_in = 1 "Trace substance of the water entering at port_a";
  parameter SI.Volume V = 1e-3 "Fluid volume of pumpB";
  TRANSFORM.Fluid.Machines.Pump pumpA(redeclare package Medium = Medium, nParallel=nParallel,
    N_nominal=1500, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_start=T, C_start={C_in},
    m_flow_start=nParallel*m_flow_nominal, use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve (
      V_flow_curve={0, 1, 1.5}*pumpA.V_flow_nominal, W_curve={0.6, 1.25, 1.5}*pumpA.W_nominal))
    "Power curve, no volume";
  TRANSFORM.Fluid.Machines.Pump pumpB(redeclare package Medium = Medium, nParallel=nParallel,
    V=V, N_nominal=1500, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_start=T, C_start={C_in},
    m_flow_start=nParallel*m_flow_nominal, use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve (
      V_flow_curve={0, 1, 1.5}*pumpB.V_flow_nominal, W_curve={0.6, 1.25, 1.5}*pumpB.W_nominal))
    "Power curve, with a volume";
  TRANSFORM.Fluid.Machines.Pump pumpC(redeclare package Medium = Medium, nParallel=nParallel,
    N_nominal=1500, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_start=T, C_start={C_in},
    m_flow_start=nParallel*m_flow_nominal, use_powerCharacteristic=true,
    redeclare model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve (
      W_curve={0, 1, 2}*pumpC.W_nominal))
    "Power curve with 0 W at zero flow, no volume";
  Modelica.Blocks.Sources.TimeTable r(table=[0, 1; 10, 1; 40, 0; 50, 0; 65, -0.5; 80, -0.5])
    "Fraction of the design flow: 1, exactly 0 from 40 to 50 s, then -0.5";
  Modelica.Blocks.Sources.RealExpression m_flow(y=nParallel*m_flow_nominal*r.y)
    "Flow of each group";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inA(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, C={C_in}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inB(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, C={C_in}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inC(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, C={C_in}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T, C={0}, nPorts=3);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={pumpA.medium.T, pumpA.W_lost,
    pumpA.C[1], pumpC.eta, pumpB.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, inA.m_flow_in);
  connect(m_flow.y, inB.m_flow_in);
  connect(m_flow.y, inC.m_flow_in);
  connect(inA.ports[1], pumpA.port_a);
  connect(inB.ports[1], pumpB.port_a);
  connect(inC.ports[1], pumpC.port_a);
  connect(pumpA.port_b, outlet.ports[1]);
  connect(pumpB.port_b, outlet.ports[2]);
  connect(pumpC.port_b, outlet.ports[3]);
  annotation (experiment(StopTime=80, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump</code> without a volume passes exactly
zero flow and reverses, with a trace substance and two pumps in parallel; with the default power
curve its efficiency stays finite at zero flow.</p>
</html>"));
end Pump_ZeroFlow;
