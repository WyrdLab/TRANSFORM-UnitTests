within TRANSFORMTest.Fluid.Pipes;
model Refinement_HotWall "Outlet temperature of a pipe with a hot wall against the exact solution, with 5 to 40 volumes"
  extends TRANSFORM.Icons.Example;

  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;

  parameter SI.Length dimension=0.02 "Diameter of the pipe";
  parameter SI.Length length=10 "Length of the pipe";
  parameter SI.MassFlowRate m_flow=0.1 "Mass flow rate";
  parameter SI.CoefficientOfHeatTransfer alpha=1000 "Coefficient of heat transfer";
  parameter SI.Temperature T_in=293.15 "Inlet temperature";
  parameter SI.Temperature T_wall=353.15 "Wall temperature";
  final parameter Real NTU=alpha*Modelica.Constants.pi*dimension*length/(m_flow*Medium.cp_const) "Number of transfer units";
  final parameter SI.Temperature T_exact=T_wall - (T_wall - T_in)*exp(-NTU) "Outlet temperature of the exact solution";

  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_5(redeclare package Medium = Medium, m_flow=m_flow, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_5(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=dimension, length=length, nV=5),
    use_HeatTransfer=true,
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha),
    p_a_start=1.2e5, T_a_start=T_in, m_flow_a_start=m_flow) "5 volumes"
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_5(redeclare package Medium = Medium, p=1e5, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{60,50},{40,70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_5[5](each T=T_wall)
    annotation (Placement(transformation(extent={{-40,68},{-20,88}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_10(redeclare package Medium = Medium, m_flow=m_flow, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_10(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=dimension, length=length, nV=10),
    use_HeatTransfer=true,
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha),
    p_a_start=1.2e5, T_a_start=T_in, m_flow_a_start=m_flow) "10 volumes"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_10(redeclare package Medium = Medium, p=1e5, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{60,10},{40,30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_10[10](each T=T_wall)
    annotation (Placement(transformation(extent={{-40,28},{-20,48}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_20(redeclare package Medium = Medium, m_flow=m_flow, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_20(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=dimension, length=length, nV=20),
    use_HeatTransfer=true,
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha),
    p_a_start=1.2e5, T_a_start=T_in, m_flow_a_start=m_flow) "20 volumes"
    annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_20(redeclare package Medium = Medium, p=1e5, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_20[20](each T=T_wall)
    annotation (Placement(transformation(extent={{-40,-12},{-20,8}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_40(redeclare package Medium = Medium, m_flow=m_flow, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_40(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=dimension, length=length, nV=40),
    use_HeatTransfer=true,
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha),
    p_a_start=1.2e5, T_a_start=T_in, m_flow_a_start=m_flow) "40 volumes"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_40(redeclare package Medium = Medium, p=1e5, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{60,-70},{40,-50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_40[40](each T=T_wall)
    annotation (Placement(transformation(extent={{-40,-52},{-20,-32}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={
    pipe_5.mediums[5].T - T_exact,
    pipe_10.mediums[10].T - T_exact,
    pipe_20.mediums[20].T - T_exact,
    pipe_40.mediums[40].T - T_exact,
    log(max(abs(pipe_20.mediums[20].T - T_exact), 1e-6)/max(abs(pipe_40.mediums[40].T - T_exact), 1e-6))/log(2)})
    "Error of the outlet temperature with 5, 10, 20 and 40 volumes; observed order of convergence from 20 to 40 volumes"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source_5.ports[1], pipe_5.port_a);
  connect(pipe_5.port_b, sink_5.ports[1]);
  connect(wall_5.port, pipe_5.heatPorts[:, 1]);
  connect(source_10.ports[1], pipe_10.port_a);
  connect(pipe_10.port_b, sink_10.ports[1]);
  connect(wall_10.port, pipe_10.heatPorts[:, 1]);
  connect(source_20.ports[1], pipe_20.port_a);
  connect(pipe_20.port_b, sink_20.ports[1]);
  connect(wall_20.port, pipe_20.heatPorts[:, 1]);
  connect(source_40.ports[1], pipe_40.port_a);
  connect(pipe_40.port_b, sink_40.ports[1]);
  connect(wall_40.port, pipe_40.heatPorts[:, 1]);
  annotation (experiment(StopTime=400, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Water with constant properties flows past a wall of constant temperature. The exact outlet temperature follows from the energy equation of the flow, <code>T_wall - (T_wall - T_in)*exp(-NTU)</code>. The pipe is calculated with 5, 10, 20 and 40 volumes; with twice the volumes the error halves.</p>
<p>Status: validated (reference: exact solution of the energy equation).</p>
</html>"));
end Refinement_HotWall;
