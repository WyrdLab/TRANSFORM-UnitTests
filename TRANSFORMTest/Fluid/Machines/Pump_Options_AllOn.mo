within TRANSFORMTest.Fluid.Machines;
model Pump_Options_AllOn
  "The five pumps of PartialPump_Simple with a fluid volume and every option on: heat port, trace-substance port and an extra fluid port"
  extends TRANSFORM.Icons.Example;
  // Pump_Controlled (pumpC), Pump_Mechanical (pumpM), TurboPump (pumpT),
  // TurboPump_homologouscurves (pumpH) and Pump_FourQuadrant (pumpQ), each in its own line
  // between two pressure boundaries at the design pressure rise, at design speed, with a fluid
  // volume V and use_HeatPort, use_TraceMassPort and use_FluidPorts (one port). Water with one
  // trace substance; the water entering carries none. From 5 s to 15 s the heat into each pump
  // ramps from 0 to Q and the trace substance from 0 to n_flow; through the extra fluid port each
  // pump loses a small leak to a sink at the inlet pressure.
  //   unitTests.x: the temperature of the held water medium.T of each pump and the trace
  //   substance held in pumpQ, compared with the baseline.
  // Not checked: the balances (Pump_Options_HeatPort, Pump_Options_TracePort and
  // Pump_Options_FluidPorts check them), V = 0, flow reversal.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"tracer"});
  parameter SI.Pressure p_in = 2e5 "Inlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 10 "Design mass flow rate";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Design speed";
  parameter SI.Temperature T = 300 "Water temperature at the boundaries";
  parameter SI.Volume V = 2e-3 "Fluid volume of each pump";
  parameter SI.HeatFlowRate Q = 20e3 "Heat into each pump, after the ramp";
  parameter SI.MolarFlowRate n_flow = 1e-3 "Trace substance into each pump, after the ramp";
  parameter Real R_leak(unit="1/(m.s)") = 1e6 "Resistance of each leak line";
  final parameter SI.AngularVelocity omega_nominal = Modelica.Units.Conversions.from_rpm(N_nominal)
    "Design speed";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpC(redeclare package Medium = Medium,
    controlType="RPM", N_nominal=N_nominal, m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal, V=V, p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T,
    m_flow_start=m_flow_nominal, use_HeatPort=true, use_TraceMassPort=true,
    use_FluidPorts=true, nFluidPorts=1) "Pump_Controlled";
  TRANSFORM.Fluid.Machines.Pump_Mechanical pumpM(redeclare package Medium = Medium,
    N_nominal=N_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, V=V,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal,
    use_HeatPort=true, use_TraceMassPort=true, use_FluidPorts=true, nFluidPorts=1)
    "Pump_Mechanical";
  TRANSFORM.Fluid.Machines.TurboPump pumpT(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, V=V,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal,
    use_HeatPort=true, use_TraceMassPort=true, use_FluidPorts=true, nFluidPorts=1)
    "TurboPump";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, V=V,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal,
    use_HeatPort=true, use_TraceMassPort=true, use_FluidPorts=true, nFluidPorts=1)
    "TurboPump_homologouscurves";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pumpQ(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, omega_nominal=omega_nominal,
    use_shaft=false, controlType="RPM", V=V, p_a_start=p_in, T_a_start=T,
    use_HeatPort=true, use_TraceMassPort=true, use_FluidPorts=true, nFluidPorts=1)
    "Pump_FourQuadrant";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speedM(w_fixed=omega_nominal);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speedT(w_fixed=omega_nominal);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speedH(w_fixed=omega_nominal);
  Modelica.Blocks.Sources.Ramp ramp(height=1, duration=10, startTime=5)
    "Fraction of the heat and the trace substance";
  Modelica.Blocks.Sources.RealExpression Q_flow(y=Q*ramp.y) "Heat into each pump";
  Modelica.Blocks.Sources.RealExpression n_flows[1](each y=n_flow*ramp.y)
    "Trace substance into each pump";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat[5](each use_port=true)
    "Heat into the pumps C, M, T, H, Q";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow trace[5](each nC=1,
    each use_port=true) "Trace substance into the pumps C, M, T, H, Q";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=5);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in + dp_nominal, T=T, nPorts=5);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance leak[5](
    redeclare each package Medium = Medium, each R=R_leak) "Leak lines of the pumps C, M, T, H, Q";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=5) "Leak sink";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={pumpC.medium.T, pumpM.medium.T,
    pumpT.medium.T, pumpH.medium.T, pumpQ.medium.T, pumpQ.mC[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:5 loop
    connect(Q_flow.y, heat[i].Q_flow_ext);
    connect(n_flows.y, trace[i].n_flow_ext);
    connect(leak[i].port_b, sink.ports[i]);
  end for;
  connect(speedM.flange, pumpM.shaft);
  connect(speedT.flange, pumpT.shaft);
  connect(speedH.flange, pumpH.shaft);
  connect(inlet.ports[1], pumpC.port_a);
  connect(inlet.ports[2], pumpM.port_a);
  connect(inlet.ports[3], pumpT.port_a);
  connect(inlet.ports[4], pumpH.port_a);
  connect(inlet.ports[5], pumpQ.port_a);
  connect(pumpC.port_b, outlet.ports[1]);
  connect(pumpM.port_b, outlet.ports[2]);
  connect(pumpT.port_b, outlet.ports[3]);
  connect(pumpH.port_b, outlet.ports[4]);
  connect(pumpQ.port_b, outlet.ports[5]);
  connect(heat[1].port, pumpC.heatPort);
  connect(heat[2].port, pumpM.heatPort);
  connect(heat[3].port, pumpT.heatPort);
  connect(heat[4].port, pumpH.heatPort);
  connect(heat[5].port, pumpQ.heatPort);
  connect(trace[1].port, pumpC.traceMassPort);
  connect(trace[2].port, pumpM.traceMassPort);
  connect(trace[3].port, pumpT.traceMassPort);
  connect(trace[4].port, pumpH.traceMassPort);
  connect(trace[5].port, pumpQ.traceMassPort);
  connect(pumpC.fluidPorts[1], leak[1].port_a);
  connect(pumpM.fluidPorts[1], leak[2].port_a);
  connect(pumpT.fluidPorts[1], leak[3].port_a);
  connect(pumpH.fluidPorts[1], leak[4].port_a);
  connect(pumpQ.fluidPorts[1], leak[5].port_a);
  annotation (experiment(StopTime=30, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the five pumps of <code>TRANSFORM.Fluid.Machines.BaseClasses.PartialPump_Simple</code>
with a fluid volume and the heat port, the trace-substance port and one extra fluid port.</p>
</html>"));
end Pump_Options_AllOn;
