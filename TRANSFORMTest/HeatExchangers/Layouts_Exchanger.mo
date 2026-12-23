within TRANSFORMTest.HeatExchangers;
model Layouts_Exchanger
  "Heat exchanger of the tests PlateChannels_Layouts and PrintedCircuit_Layouts: water at 350 K in the tube channels, at 300 K in the shell channels, coefficients given"
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (nV=2, nR=2)
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX;
  parameter SI.CoefficientOfHeatTransfer alpha_tube=15;
  parameter SI.CoefficientOfHeatTransfer alpha_shell=5;
  parameter SI.MassFlowRate m_flow=0.05;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=350,
    nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out(
    redeclare package Medium = Medium,
    p=2e5,
    T=350,
    nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=300,
    nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out(
    redeclare package Medium = Medium,
    p=2e5,
    T=300,
    nPorts=1);
  TRANSFORM.HeatExchangers.GenericDistributed_HX hx(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316,
    p_a_start_tube=2e5,
    p_b_start_tube=2e5,
    p_a_start_shell=2e5,
    p_b_start_shell=2e5,
    T_a_start_tube=350,
    T_b_start_tube=350,
    T_a_start_shell=300,
    T_b_start_shell=300,
    m_flow_a_start_tube=m_flow,
    m_flow_a_start_shell=m_flow,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha_tube),
    redeclare model HeatTransfer_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha_shell));
  SI.HeatFlowRate Q_flow=-sum(hx.tube.heatPorts.Q_flow) "Heat from the tube to the shell channels";
  SI.PressureDifference dp_tube=hx.port_a_tube.p - hx.port_b_tube.p;
  SI.PressureDifference dp_shell=hx.port_a_shell.p - hx.port_b_shell.p;
equation
  connect(tube_in.ports[1], hx.port_a_tube);
  connect(tube_out.ports[1], hx.port_b_tube);
  connect(shell_in.ports[1], hx.port_a_shell);
  connect(shell_out.ports[1], hx.port_b_shell);
  annotation (Documentation(info="<html>
<p>Water at 350 K enters the tube channels and at 300 K the shell channels, with given heat transfer coefficients. Used by
<code>PlateChannels_Layouts</code> and <code>PrintedCircuit_Layouts</code>.</p>
</html>"));
end Layouts_Exchanger;
