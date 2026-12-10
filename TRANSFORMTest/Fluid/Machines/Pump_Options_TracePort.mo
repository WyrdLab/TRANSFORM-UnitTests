within TRANSFORMTest.Fluid.Machines;
model Pump_Options_TracePort
  "Trace-substance port of TurboPump, with and without a fluid volume, flow forced to zero and back: trace substance balances"
  extends TRANSFORM.Icons.Example;
  // Two groups of nParallel TurboPumps at design speed, each in its own line from a mass flow
  // source to a fixed outlet pressure, each with use_TraceMassPort = true and the trace
  // substance n_flow into it (into the group, as at port_a and port_b):
  // with a fluid volume V (pumpV) and without (pump0). Water with one trace substance, C_in in
  // the water entering. The flow falls from the design flow at 10 s to zero at 30 s, stays at
  // zero until 50 s and returns to the design flow at 70 s. With V > 0 the trace substance goes
  // into the held water; with V = 0 into the water leaving, and near zero flow (below
  // m_flow_small) the part the flow does not carry is reported in mC_lost.
  //   unitTests.x[1]: the trace substance balance error of pumpV, mC - mC(0) minus the time
  //   integral of the trace substance flows in; must stay within +-mC_tol.
  //   unitTests.x[2]: the trace substance balance error of pump0, the trace substance flows in
  //   minus mC_lost; must stay within +-mC_flow_tol.
  //   unitTests.x[3..5]: pump0.mC_lost (n_flow*MMs at zero flow, 0 above m_flow_small), the
  //   trace substance held in pumpV, C, and the trace substance of the water leaving pump0,
  //   compared with the baseline.
  //   unitTests.x[6]: the rise of C over pump0 against n_flow*MM over the whole flow, where the
  //   flow is not regularized (0 elsewhere); must stay within +-dC_tol. Unlike x[2] it does not
  //   use dC, so it fails if the rise misses nParallel.
  // Not checked: flow reversal, the port's concentration.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"tracer"});
  parameter SI.Pressure p_out = 20e5 "Outlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 10 "Design mass flow rate of one pump";
  parameter Integer nParallel = 2 "Number of pumps in each group";
  parameter SI.AngularVelocity omega_nominal = 157 "Design speed (1500 rpm)";
  parameter SI.Temperature T = 300 "Water temperature at the boundaries";
  parameter SI.Volume V = 2e-3 "Fluid volume of pumpV";
  parameter Real C_in = 1 "Trace substance of the water entering";
  parameter SI.MolarFlowRate n_flow = 1 "Trace substance into each pump";
  parameter Real MM = 1 "Molar mass of the trace substance (MMs of the pumps; unitless, as MMs)";
  parameter Real mC_tol = 1e-3 "Bound of unitTests.x[1]";
  parameter Real mC_flow_tol(unit="1/s") = 1e-6 "Bound of unitTests.x[2]";
  parameter Real dC_tol = 1e-8 "Bound of unitTests.x[6]";
  TRANSFORM.Fluid.Machines.TurboPump pumpV(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, V=V,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial, p_a_start=p_out - dp_nominal,
    p_b_start=p_out, T_a_start=T, m_flow_start=nParallel*m_flow_nominal, C_start={C_in},
    nParallel=nParallel,
    use_TraceMassPort=true, MMs={MM}) "With a volume";
  TRANSFORM.Fluid.Machines.TurboPump pump0(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T,
    m_flow_start=nParallel*m_flow_nominal, nParallel=nParallel, use_TraceMassPort=true,
    MMs={MM}) "Without a volume";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speedV(w_fixed=omega_nominal);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed0(w_fixed=omega_nominal);
  Modelica.Blocks.Sources.TimeTable f(table=[0, 1; 10, 1; 30, 0; 50, 0; 70, 1; 80, 1])
    "Fraction of the design flow";
  Modelica.Blocks.Sources.RealExpression m_flow(y=nParallel*m_flow_nominal*f.y)
    "Flow through each group";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcV(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, C={C_in}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T src0(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, C={C_in}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T, C={C_in}, nPorts=2);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow trace[2](each nC=1,
    each n_flow={n_flow}) "Trace substance into pumpV and pump0";
  // Trace substance balances. The flow never reverses at port_a; at port_b it may for a moment,
  // when the held water contracts, so the trace substance entering there is the outlet's.
  Real mC_flow_V(unit="1/s") = n_flow*MM + pumpV.port_a.m_flow*srcV.ports[1].C_outflow[1]
    + pumpV.port_b.m_flow*noEvent(if pumpV.port_b.m_flow > 0 then outlet.ports[1].C_outflow[1]
    else pumpV.port_b.C_outflow[1]) "Trace substance into pumpV";
  Real mC_flow_0(unit="1/s") = n_flow*MM + pump0.port_a.m_flow*src0.ports[1].C_outflow[1]
    + pump0.port_b.m_flow*pump0.port_b.C_outflow[1] "Trace substance into pump0";
  Real mC_in_V(start=0, fixed=true) "Trace substance into pumpV since the start";
  parameter Real mC_V0(fixed=false) "Trace substance held in pumpV at the start";
  Real dmC_V = pumpV.mC[1] - mC_V0 - mC_in_V "Trace substance balance error with V > 0";
  Real dmC_flow_0(unit="1/s") = mC_flow_0 - pump0.mC_lost[1]
    "Trace substance balance error with V = 0";
  Real dC_0 = noEvent(if abs(pump0.m_flow) >= pump0.m_flow_small then pump0.port_b.C_outflow[1]
     - C_in - n_flow*MM/abs(pump0.port_a.m_flow) else 0)
    "Rise of C over pump0 against the whole flow, where it is not regularized";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={dmC_V, dmC_flow_0,
    pump0.mC_lost[1], pumpV.C[1], pump0.port_b.C_outflow[1], dC_0})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  mC_V0 = pumpV.mC[1];
equation
  der(mC_in_V) = mC_flow_V;
  connect(speedV.flange, pumpV.shaft);
  connect(speed0.flange, pump0.shaft);
  connect(m_flow.y, srcV.m_flow_in);
  connect(m_flow.y, src0.m_flow_in);
  connect(srcV.ports[1], pumpV.port_a);
  connect(src0.ports[1], pump0.port_a);
  connect(pumpV.port_b, outlet.ports[1]);
  connect(pump0.port_b, outlet.ports[2]);
  connect(trace[1].port, pumpV.traceMassPort);
  connect(trace[2].port, pump0.traceMassPort);
  annotation (experiment(StopTime=80, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the trace-substance port of <code>TRANSFORM.Fluid.Machines.TurboPump</code>,
with and without a fluid volume, through zero flow.</p>
</html>"));
end Pump_Options_TracePort;
