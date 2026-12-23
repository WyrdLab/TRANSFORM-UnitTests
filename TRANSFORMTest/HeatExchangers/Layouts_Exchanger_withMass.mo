within TRANSFORMTest.HeatExchangers;
model Layouts_Exchanger_withMass
  "The same with the heat exchanger that also transfers trace substances"
  extends Layouts_Boundaries;
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hx(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.SS316,
    p_a_start_tube=2e5,
    p_b_start_tube=2e5,
    p_a_start_shell=2e5,
    p_b_start_shell=2e5,
    T_a_start_tube=T_start_tube,
    T_b_start_tube=T_start_tube,
    T_a_start_shell=300,
    T_b_start_shell=300,
    m_flow_a_start_tube=m_flow,
    m_flow_a_start_shell=m_flow,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha_tube),
    redeclare model HeatTransfer_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=alpha_shell));
  SI.HeatFlowRate Q_flow=-sum(hx.tube.heatPorts.Q_flow) "Heat from the tube to the shell channels";
  SI.Energy E_wall(start=0, fixed=true) "Heat stored in the wall since the start";
  SI.PressureDifference dp_tube=hx.port_a_tube.p - hx.port_b_tube.p;
  SI.PressureDifference dp_shell=hx.port_a_shell.p - hx.port_b_shell.p;
equation
  der(E_wall) = Q_flow - sum(hx.shell.heatPorts.Q_flow);
  connect(tube_in.ports[1], hx.port_a_tube);
  connect(tube_out.ports[1], hx.port_b_tube);
  connect(shell_in.ports[1], hx.port_a_shell);
  connect(shell_out.ports[1], hx.port_b_shell);
  annotation (Documentation(info="<html>
<p><code>GenericDistributed_HX_withMass</code> between the boundaries of <code>Layouts_Boundaries</code>. Used by the tests of plate and printed circuit
channels.</p>
</html>"));
end Layouts_Exchanger_withMass;
