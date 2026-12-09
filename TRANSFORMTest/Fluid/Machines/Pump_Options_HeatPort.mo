within TRANSFORMTest.Fluid.Machines;
model Pump_Options_HeatPort
  "Heat port of Pump_Controlled and Pump_FourQuadrant, with and without a fluid volume, flow forced to zero and back: energy balances"
  extends TRANSFORM.Icons.Example;
  // Four pumps at design speed, each in its own line from a mass flow source to a fixed outlet
  // pressure, each with use_HeatPort = true and the heat Q into it: two parallel Pump_Controlled
  // with a constant efficiency 0.7, with a fluid volume V (pumpCV) and without (pumpC0), and
  // Pump_FourQuadrant with V (pumpQV) and without (pumpQ0). The flow falls from the design flow
  // at 10 s to zero at 30 s, stays at zero until 50 s and returns to the design flow at 70 s.
  // With V > 0 the heat goes into the held water; with V = 0 into the water leaving, and near
  // zero flow (below m_flow_small) the part the flow does not carry is reported in Q_lost.
  //   unitTests.x[1]: the largest energy balance error of pumpCV and pumpQV, (U - U(0)) minus
  //   the time integral of heat, shaft power and enthalpy flows in; must stay below E_tol.
  //   unitTests.x[2]: the largest energy balance error of pumpC0 and pumpQ0, heat, shaft power
  //   and enthalpy flows in minus W_lost and Q_lost; must stay below P_tol.
  //   unitTests.x[4]: eta_is of pumpQV minus that of pumpQ0 in steady flow (5-10 s and after
  //   75 s; 0 elsewhere): with the heat left out of dh the two are equal; must stay within
  //   +-eta_tol. In transients eta_is with V > 0 also carries the change of the held energy.
  //   unitTests.x[3], x[5..6], compared with the baseline: Q_lost of pumpC0 (Q at zero flow, 0
  //   above m_flow_small); the held water's temperature of pumpQV; the heat port's temperature
  //   of pumpQ0, that of the water leaving (the outlet is at T_out, so a port showing the other
  //   side's water would read about T_out - T higher).
  // Not checked: flow reversal.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_out = 20e5 "Outlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 10 "Design mass flow rate of one pump";
  parameter Real nParallel = 2 "Number of Pump_Controlled in parallel";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Design speed";
  parameter SI.Temperature T = 300 "Water temperature at the sources";
  parameter SI.Temperature T_out = 330 "Water temperature at the outlet";
  parameter SI.Volume V = 2e-3 "Fluid volume of pumpCV and pumpQV";
  parameter SI.HeatFlowRate Q = 20e3 "Heat into each pump";
  parameter SI.Energy E_tol = 100 "Bound of unitTests.x[1]";
  parameter SI.Power P_tol = 1 "Bound of unitTests.x[2]";
  parameter Real eta_tol = 1e-3 "Bound of unitTests.x[4]";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpCV(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=N_nominal, m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal, nParallel=nParallel, V=V,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial, p_a_start=p_out - dp_nominal,
    p_b_start=p_out, T_a_start=T, T_b_start=T, m_flow_start=nParallel*m_flow_nominal,
    redeclare model EfficiencyChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (
      eta_constant=0.7), use_HeatPort=true) "Pump_Controlled with a volume";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpC0(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=N_nominal, m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal, nParallel=nParallel, p_a_start=p_out - dp_nominal,
    p_b_start=p_out, T_a_start=T, m_flow_start=nParallel*m_flow_nominal,
    redeclare model EfficiencyChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (
      eta_constant=0.7), use_HeatPort=true) "Pump_Controlled without a volume";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pumpQV(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), use_shaft=false,
    controlType="RPM", V=V, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_a_start=p_out - dp_nominal, T_a_start=T, T_b_start=T, use_HeatPort=true)
    "Pump_FourQuadrant with a volume";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pumpQ0(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), use_shaft=false,
    controlType="RPM", p_a_start=p_out - dp_nominal, T_a_start=T, use_HeatPort=true)
    "Pump_FourQuadrant without a volume";
  Modelica.Blocks.Sources.TimeTable f(table=[0, 1; 10, 1; 30, 0; 50, 0; 70, 1; 80, 1])
    "Fraction of the design flow";
  Modelica.Blocks.Sources.RealExpression m_flow_C(y=nParallel*m_flow_nominal*f.y)
    "Flow through the Pump_Controlled groups";
  Modelica.Blocks.Sources.RealExpression m_flow_Q(y=m_flow_nominal*f.y)
    "Flow through the Pump_FourQuadrant";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcCV(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcC0(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcQV(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcQ0(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T_out, nPorts=4);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat[4](each Q_flow=Q)
    "Heat into pumpCV, pumpC0, pumpQV, pumpQ0";
  // Energy balances. The flow never reverses at port_a; at port_b it may for a moment, when the
  // held water cools and contracts, so the enthalpy entering there is the outlet's.
  SI.Power P_CV = Q + pumpCV.nParallel*pumpCV.W + pumpCV.port_a.m_flow*srcCV.ports[1].h_outflow
    + pumpCV.port_b.m_flow*noEvent(if pumpCV.port_b.m_flow > 0 then outlet.ports[1].h_outflow
    else pumpCV.port_b.h_outflow) "Energy into pumpCV";
  SI.Power P_C0 = Q + pumpC0.nParallel*pumpC0.W + pumpC0.port_a.m_flow*srcC0.ports[1].h_outflow
    + pumpC0.port_b.m_flow*pumpC0.port_b.h_outflow "Energy into pumpC0";
  SI.Power P_QV = Q + pumpQV.nParallel*pumpQV.W + pumpQV.port_a.m_flow*srcQV.ports[1].h_outflow
    + pumpQV.port_b.m_flow*noEvent(if pumpQV.port_b.m_flow > 0 then outlet.ports[3].h_outflow
    else pumpQV.port_b.h_outflow) "Energy into pumpQV";
  SI.Power P_Q0 = Q + pumpQ0.nParallel*pumpQ0.W + pumpQ0.port_a.m_flow*srcQ0.ports[1].h_outflow
    + pumpQ0.port_b.m_flow*pumpQ0.port_b.h_outflow "Energy into pumpQ0";
  SI.Energy E_CV(start=0, fixed=true) "Energy into pumpCV since the start";
  SI.Energy E_QV(start=0, fixed=true) "Energy into pumpQV since the start";
  parameter SI.Energy U_CV0(fixed=false) "Internal energy held in pumpCV at the start";
  parameter SI.Energy U_QV0(fixed=false) "Internal energy held in pumpQV at the start";
  SI.Energy dE_V = max(abs(pumpCV.U - U_CV0 - E_CV), abs(pumpQV.U - U_QV0 - E_QV))
    "Largest energy balance error with V > 0";
  SI.Power dP_0 = max(abs(P_C0 - pumpC0.W_lost - pumpC0.Q_lost), abs(P_Q0 - pumpQ0.W_lost
    - pumpQ0.Q_lost)) "Largest energy balance error with V = 0";
  Real deta_V = noEvent(if time > 5 and time < 10 or time > 75 then pumpQV.eta_is - pumpQ0.eta_is
     else 0) "Efficiency with V > 0 against V = 0, in steady flow";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={dE_V, dP_0, pumpC0.Q_lost,
    deta_V, pumpQV.medium.T, heat[4].port.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  U_CV0 = pumpCV.U;
  U_QV0 = pumpQV.U;
equation
  der(E_CV) = P_CV;
  der(E_QV) = P_QV;
  connect(m_flow_C.y, srcCV.m_flow_in);
  connect(m_flow_C.y, srcC0.m_flow_in);
  connect(m_flow_Q.y, srcQV.m_flow_in);
  connect(m_flow_Q.y, srcQ0.m_flow_in);
  connect(srcCV.ports[1], pumpCV.port_a);
  connect(srcC0.ports[1], pumpC0.port_a);
  connect(srcQV.ports[1], pumpQV.port_a);
  connect(srcQ0.ports[1], pumpQ0.port_a);
  connect(pumpCV.port_b, outlet.ports[1]);
  connect(pumpC0.port_b, outlet.ports[2]);
  connect(pumpQV.port_b, outlet.ports[3]);
  connect(pumpQ0.port_b, outlet.ports[4]);
  connect(heat[1].port, pumpCV.heatPort);
  connect(heat[2].port, pumpC0.heatPort);
  connect(heat[3].port, pumpQV.heatPort);
  connect(heat[4].port, pumpQ0.heatPort);
  annotation (experiment(StopTime=80, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the heat port of <code>TRANSFORM.Fluid.Machines.Pump_Controlled</code> and
<code>Pump_FourQuadrant</code>, with and without a fluid volume, through zero flow.</p>
</html>"));
end Pump_Options_HeatPort;
