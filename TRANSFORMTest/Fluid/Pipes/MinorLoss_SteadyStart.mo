within TRANSFORMTest.Fluid.Pipes;
model MinorLoss_SteadyStart "Steady start and flow reversal of pipes with large loss coefficients"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  Modelica.Blocks.Sources.Ramp p_set(height=-6e5, duration=1, offset=9e5, startTime=20) "Pressure at port_a: 9 bar, then 3 bar; 6 bar at port_b"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT a_steady_momentum(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface steady_momentum(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(50, steady_momentum.nFM), Ks_ba=fill(80, steady_momentum.nFM)),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=9e5, p_b_start=6e5, T_a_start=300, T_b_start=350)
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b_steady_momentum(redeclare package Medium = Medium, p=6e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT a_dynamic_momentum(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface dynamic_momentum(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(50, dynamic_momentum.nFM), Ks_ba=fill(80, dynamic_momentum.nFM)),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=9e5, p_b_start=6e5, T_a_start=300, T_b_start=350)
    annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b_dynamic_momentum(redeclare package Medium = Medium, p=6e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{60,-20},{40,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={steady_momentum.port_a.m_flow, dynamic_momentum.port_a.m_flow,
    steady_momentum.mediums[5].T, dynamic_momentum.mediums[5].T})
    annotation (Placement(transformation(extent={{70,-100},{90,-80}})));
equation
  connect(p_set.y, a_steady_momentum.p_in);
  connect(a_steady_momentum.ports[1], steady_momentum.port_a);
  connect(steady_momentum.port_b, b_steady_momentum.ports[1]);
  connect(p_set.y, a_dynamic_momentum.p_in);
  connect(a_dynamic_momentum.ports[1], dynamic_momentum.port_a);
  connect(dynamic_momentum.port_b, b_dynamic_momentum.ports[1]);
  annotation (experiment(StopTime=40, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of a steady-state start of pipes with large loss coefficients. Two horizontal water pipes (diameter 0.03 m, length 10 m, 10 volumes, loss coefficients 50 and 80 on each of the 11 flow segments) sit between two pressures, one with a steady and one with a dynamic momentum balance. They start in steady state with the losses in place, so the flow does not change before t = 20 s, when the pressure at <code>port_a</code> drops from 9 bar to 3 bar within 1 s and the flow reverses.</p>
<p>unitTests.x[1] and x[2] are the mass flow rates, x[3] and x[4] the temperatures in the middle of the pipes.</p>
<p>Status: validated (reference: hand calculation with sum(K) plus the Colebrook friction factor for a roughness of 25 um and IAPWS-97 properties: 0.7317 kg/s before the pressure change and -0.5735 kg/s at t = 40 s).</p>
</html>"));
end MinorLoss_SteadyStart;
