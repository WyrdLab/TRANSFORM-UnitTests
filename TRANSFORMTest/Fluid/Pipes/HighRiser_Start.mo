within TRANSFORMTest.Fluid.Pipes;
model HighRiser_Start "Start of high water pipes between two pressures, in each form of the flow equation"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  Modelica.Blocks.Sources.Ramp p_set(height=1e5, duration=5, offset=12e5, startTime=5) "Pressure at the bottom: 12 bar, then 13 bar; 2 bar at the top"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom_upstream_flow(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface upstream_flow(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05, length=100, dheight=100, nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(useUpstreamScheme=true),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=12e5, p_b_start=2e5, T_a_start=300, T_b_start=300)
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top_upstream_flow(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,50},{40,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom_upstream_pressure(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface upstream_pressure(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05, length=100, dheight=100, nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(useUpstreamScheme=true),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=12e5, p_b_start=2e5, T_a_start=300, T_b_start=300)
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top_upstream_pressure(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom_mean_flow(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface mean_flow(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05, length=100, dheight=100, nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(useUpstreamScheme=false),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=12e5, p_b_start=2e5, T_a_start=300, T_b_start=300)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top_mean_flow(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom_mean_pressure(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface mean_pressure(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05, length=100, dheight=100, nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(useUpstreamScheme=false),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=12e5, p_b_start=2e5, T_a_start=300, T_b_start=300)
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top_mean_pressure(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom_constant_flow(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface constant_flow(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05, length=100, dheight=100, nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(useUpstreamScheme=true, use_d_nominal=true, use_mu_nominal=true, d_nominal=996.9, mu_nominal=8.54e-4),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=12e5, p_b_start=2e5, T_a_start=300, T_b_start=300)
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top_constant_flow(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-70},{40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom_constant_pressure(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-100},{-40,-80}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface constant_pressure(
    redeclare package Medium = Medium,
    exposeState_a=false,
    exposeState_b=false,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05, length=100, dheight=100, nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(useUpstreamScheme=true, use_d_nominal=true, use_mu_nominal=true, d_nominal=996.9, mu_nominal=8.54e-4),
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_a_start=12e5, p_b_start=2e5, T_a_start=300, T_b_start=300)
    annotation (Placement(transformation(extent={{-10,-100},{10,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top_constant_pressure(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-100},{40,-80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={upstream_flow.port_a.m_flow, upstream_pressure.port_a.m_flow, mean_flow.port_a.m_flow, mean_pressure.port_a.m_flow, constant_flow.port_a.m_flow, constant_pressure.port_a.m_flow})
    annotation (Placement(transformation(extent={{70,-100},{90,-80}})));
equation
  connect(p_set.y, bottom_upstream_flow.p_in);
  connect(bottom_upstream_flow.ports[1], upstream_flow.port_a);
  connect(upstream_flow.port_b, top_upstream_flow.ports[1]);
  connect(p_set.y, bottom_upstream_pressure.p_in);
  connect(bottom_upstream_pressure.ports[1], upstream_pressure.port_a);
  connect(upstream_pressure.port_b, top_upstream_pressure.ports[1]);
  connect(p_set.y, bottom_mean_flow.p_in);
  connect(bottom_mean_flow.ports[1], mean_flow.port_a);
  connect(mean_flow.port_b, top_mean_flow.ports[1]);
  connect(p_set.y, bottom_mean_pressure.p_in);
  connect(bottom_mean_pressure.ports[1], mean_pressure.port_a);
  connect(mean_pressure.port_b, top_mean_pressure.ports[1]);
  connect(p_set.y, bottom_constant_flow.p_in);
  connect(bottom_constant_flow.ports[1], constant_flow.port_a);
  connect(constant_flow.port_b, top_constant_flow.ports[1]);
  connect(p_set.y, bottom_constant_pressure.p_in);
  connect(bottom_constant_pressure.ports[1], constant_pressure.port_a);
  connect(constant_pressure.port_b, top_constant_pressure.ports[1]);
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test of the start of high pipes. Six vertical water pipes (diameter 0.05 m, height 100 m, 4 volumes, 27 &deg;C) join 12 bar at the bottom and 2 bar at the top; from 5 to 10 s the pressure at the bottom rises to 13 bar. The flow starts in steady state. The pipes cover the forms of the flow equation of <code>SinglePhase_Developed_2Region_NumStable</code>: density and viscosity of the upstream volume, mean of both volumes, or constant, each with the flow calculated from the pressure drop and the pressure drop from the flow.</p>
<p>unitTests.x[1] to x[6] are the mass flow rates.</p>
<p>Status: validated (reference: hand calculation with the static head at 996.9 kg/m3 and the Colebrook friction factor for a roughness of 25 um: 1.979 kg/s at the start and 4.922 kg/s at the end).</p>
</html>"));
end HighRiser_Start;
