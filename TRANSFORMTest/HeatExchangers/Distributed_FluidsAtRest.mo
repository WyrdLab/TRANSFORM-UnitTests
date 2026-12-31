within TRANSFORMTest.HeatExchangers;
model Distributed_FluidsAtRest "Distributed heat exchangers that start with both fluids at rest and without heat transfer"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (
      nV=3,
      nR=2,
      dimension_tube=0.02,
      length_tube=3,
      th_wall=0.003,
      nTubes=4,
      dimension_shell=0.05,
      length_shell=3);
  model Alphas = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas;
  Real running=min(1, max(0, (time - 20)/20)) "Flows and heat transfer coefficients over their final values";
  TRANSFORM.HeatExchangers.GenericDistributed_HX hx(
    nParallel=2,
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas (alpha0=3000*running),
    redeclare model HeatTransfer_shell = Alphas (alpha0=2000*running),
    adiabaticDims={false,true},
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3),
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=0,
    m_flow_a_start_shell=0) "Wall divided along and across" annotation (Placement(transformation(extent={{-20,40},{20,80}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hxM(
    nParallel=2,
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas (alpha0=3000*running),
    redeclare model HeatTransfer_shell = Alphas (alpha0=2000*running),
    adiabaticDims={false,true},
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3),
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=0,
    m_flow_a_start_shell=0) "The same, the model with trace transfer" annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_Rwall hxR(
    nParallel=2,
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas (alpha0=3000*running),
    redeclare model HeatTransfer_shell = Alphas (alpha0=2000*running),
    R_tubeWall=fill(log(0.026/0.02)/(2*Modelica.Constants.pi*20*1), 3),
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3),
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=0,
    m_flow_a_start_shell=0) "Wall as a resistance" annotation (Placement(transformation(extent={{-20,-80},{20,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in[3](
    redeclare package Medium = Medium,
    each use_m_flow_in=true,
    each T=370,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out[3](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=350,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in[3](
    redeclare package Medium = Medium,
    each use_m_flow_in=true,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out[3](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={hx.summary.Q_flow_shell,hxM.summary.Q_flow_shell,hxR.summary.Q_flow_shell,hx.summary.R_shell,hxM.summary.R_tube,hxR.summary.R_shell,1/hx.summary.R_shell})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  tube_in.m_flow_in = fill(running, 3);
  shell_in.m_flow_in = fill(1.5*running, 3);
  connect(tube_in[1].ports[1], hx.port_a_tube);
  connect(hx.port_b_tube, tube_out[1].ports[1]);
  connect(shell_in[1].ports[1], hx.port_a_shell);
  connect(hx.port_b_shell, shell_out[1].ports[1]);
  connect(tube_in[2].ports[1], hxM.port_a_tube);
  connect(hxM.port_b_tube, tube_out[2].ports[1]);
  connect(shell_in[2].ports[1], hxM.port_a_shell);
  connect(hxM.port_b_shell, shell_out[2].ports[1]);
  connect(tube_in[3].ports[1], hxR.port_a_tube);
  connect(hxR.port_b_tube, tube_out[3].ports[1]);
  connect(shell_in[3].ports[1], hxR.port_a_shell);
  connect(hxR.port_b_shell, shell_out[3].ports[1]);
  annotation (experiment(StopTime=500, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>GenericDistributed_HX</code>, <code>GenericDistributed_HX_withMass</code> and <code>GenericDistributed_HX_Rwall</code>: both
fluids are at rest at the start and no heat goes from them to the wall, so the thermal resistances in <code>summary</code> have no finite value. From 20 s to 40 s the flows and
the heat transfer start. The run then reaches the steady state.</p>
<p>x[1] to x[3]: heat flow into the shell side of the three at the end. x[4], x[6]: resistance between shell and wall of the first and the third. x[5]: resistance
between tube and wall of the second. x[7]: conductance between shell and wall of the first, zero at the start.</p>
<p>Status: validated (reference: thermal resistances and balances of the volumes, solved outside Modelica).</p>
</html>"));
end Distributed_FluidsAtRest;
