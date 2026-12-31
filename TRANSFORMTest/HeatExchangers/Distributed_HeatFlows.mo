within TRANSFORMTest.HeatExchangers;
model Distributed_HeatFlows "Heat flows in the summary of the distributed heat exchangers, from a start with heat flowing through the wall"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (
      nV=3,
      nR=2,
      dimension_tube=0.02,
      length_tube=3,
      th_wall=0.003,
      nTubes=4,
      dimension_shell=0.05,
      length_shell=3,
      nSurfaces_shell=2,
      surfaceArea_shell={4*Modelica.Constants.pi*0.026*3,0.5});
  model Alphas_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=3000);
  model Alphas_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=2000);
  parameter Dynamics dynamics[3]={Dynamics.FixedInitial,Dynamics.FixedInitial,Dynamics.SteadyStateInitial}
    "Fluids at their start temperatures, wall in balance with them";
  parameter Real nParallel=2 "Heat exchangers in parallel";
  TRANSFORM.HeatExchangers.GenericDistributed_HX hx(
    nParallel=nParallel,
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas_tube,
    redeclare model HeatTransfer_shell = Alphas_shell,
    adiabaticDims={false,true},
    energyDynamics=dynamics,
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=1,
    m_flow_a_start_shell=1.5) "Wall divided along and across" annotation (Placement(transformation(extent={{-20,40},{20,80}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hxM(
    nParallel=nParallel,
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas_tube,
    redeclare model HeatTransfer_shell = Alphas_shell,
    adiabaticDims={false,true},
    energyDynamics=dynamics,
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=1,
    m_flow_a_start_shell=1.5) "The same, the model with trace transfer" annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_Rwall hxR(
    nParallel=nParallel,
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas_tube,
    redeclare model HeatTransfer_shell = Alphas_shell,
    R_tubeWall=fill(log(0.026/0.02)/(2*Modelica.Constants.pi*20*1), 3),
    energyDynamics=dynamics,
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=1,
    m_flow_a_start_shell=1.5) "Wall as a resistance" annotation (Placement(transformation(extent={{-20,-80},{20,-40}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hxT(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry (nV=1),
    redeclare model HeatTransfer_tube = Alphas_tube,
    use_HeatTransfer_shell=false,
    adiabaticDims={false,true},
    energyDynamics=dynamics,
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=350,
    T_a_start_shell=300,
    m_flow_a_start_tube=1,
    m_flow_a_start_shell=1.5) "Without heat transfer to the shell side" annotation (Placement(transformation(extent={{40,-80},{80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in[4](
    redeclare package Medium = Medium,
    each m_flow=1,
    each T=370,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out[4](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=350,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in[4](
    redeclare package Medium = Medium,
    each m_flow=1.5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out[4](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat_shell[2,3](Q_flow={{4000,9000,6000},{7000,2000,5000}})
    "Heat into the second surface of the shell side of the first two" annotation (Placement(transformation(extent={{-60,80},{-40,100}})));
  SI.Energy E_wall[3](each start=0, each fixed=true) "Heat that the walls have taken up since the start";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={hx.summary.Q_flow_shell,hx.summary.Q_flow_tube,hxM.summary.Q_flow_shell,hxM.summary.Q_flow_tube,
        hxR.summary.Q_flow_shell,hxR.summary.Q_flow_tube,E_wall[1],E_wall[2],E_wall[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(E_wall) = {hx.summary.Q_flow_tubeWall,hxM.summary.Q_flow_tubeWall,hxT.summary.Q_flow_tubeWall};
  connect(tube_in[1].ports[1], hx.port_a_tube);
  connect(tube_in[2].ports[1], hxM.port_a_tube);
  connect(tube_in[3].ports[1], hxR.port_a_tube);
  connect(hx.port_b_tube, tube_out[1].ports[1]);
  connect(hxM.port_b_tube, tube_out[2].ports[1]);
  connect(hxR.port_b_tube, tube_out[3].ports[1]);
  connect(shell_in[1].ports[1], hx.port_a_shell);
  connect(shell_in[2].ports[1], hxM.port_a_shell);
  connect(shell_in[3].ports[1], hxR.port_a_shell);
  connect(hx.port_b_shell, shell_out[1].ports[1]);
  connect(hxM.port_b_shell, shell_out[2].ports[1]);
  connect(hxR.port_b_shell, shell_out[3].ports[1]);
  connect(tube_in[4].ports[1], hxT.port_a_tube);
  connect(hxT.port_b_tube, tube_out[4].ports[1]);
  connect(shell_in[4].ports[1], hxT.port_a_shell);
  connect(hxT.port_b_shell, shell_out[4].ports[1]);
  connect(heat_shell[1, :].port, hx.heatPorts_addShell[:, 1]);
  connect(heat_shell[2, :].port, hxM.heatPorts_addShell[:, 1]);
  annotation (experiment(StopTime=400, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat flows in <code>summary</code> of <code>GenericDistributed_HX</code>, <code>GenericDistributed_HX_withMass</code> and
<code>GenericDistributed_HX_Rwall</code>. Two exchangers in parallel with four tubes each, three volumes, counter flow. The tube side starts at 350 K and the
shell side at 300 K, and the wall in balance with both, so that heat flows from the first moment. Water at 370 K then enters the tubes. In the first two exchangers
heat also enters through the second surface of the shell side, which the summary leaves out. The fourth, a single one with one volume, has no heat
transfer to the shell side: its wall only warms from 350 K to 370 K.</p>
<p>x[1], x[2]: heat flow into the shell side and into the tube side of the first. x[3], x[4]: the same of the second. x[5], x[6]: the same of the third, whose
wall is a resistance. x[7] to x[9]: heat that the walls of the first, the second and the fourth have taken up since the start.</p>
<p>Status: validated at 0 s and 400 s (reference: thermal resistances and balances of the volumes, solved outside Modelica).</p>
</html>"));
end Distributed_HeatFlows;
