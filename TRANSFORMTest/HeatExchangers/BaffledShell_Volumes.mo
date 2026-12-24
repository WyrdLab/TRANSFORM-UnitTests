within TRANSFORMTest.HeatExchangers;
model BaffledShell_Volumes
  "Heat exchanger with a baffled shell and 1, 5 and 20 volumes: same loss, coefficient and mass, also in reverse flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell(D_i=0.597, D_l=0.59, H=0.1345, nBaffles=8, S=0.25, S_E_a=0.315, d_o=0.025, d_B=0.026,
    s1=0.032, s2=0.0277, n_T=258, n_W=82, DB=0.56, e1=0.029, nes=16, n_MR=11, n_MRE=15.5, n_RW=4.5, d_N_a=0.21, d_N_b=0.17);
  parameter SI.Length length=2*0.315 + 7*0.25 "Length between the tube sheets";
  SI.MassFlowRate m_flow=16*cos(Modelica.Constants.pi*time/100) "Shell side flow, reversed during the run";
  model Exchanger "Heat exchanger between flow sources and outlets"
    parameter Integer nV;
    parameter Boolean from_dp;
    parameter SI.Length length;
    parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell;
    input SI.MassFlowRate m_flow;
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in(redeclare package Medium = Medium, m_flow=30, T=300, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in(redeclare package Medium = Medium, use_m_flow_in=true, T=330, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out(redeclare package Medium = Medium, p=2e5, T=330, nPorts=1);
    TRANSFORM.HeatExchangers.GenericDistributed_HX hx(
      redeclare package Medium_tube = Medium,
      redeclare package Medium_shell = Medium,
      redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316,
      p_a_start_tube=2e5,
      p_b_start_tube=2e5,
      p_a_start_shell=2e5,
      p_b_start_shell=2e5,
      T_a_start_tube=300,
      T_a_start_shell=330,
      m_flow_a_start_tube=30,
      m_flow_a_start_shell=16,
      energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3),
      redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.ShellAndTubeHX (
          nV=nV, nR=2, D_o_shell=shell.D_i, length_shell=length, nTubes=shell.n_T, length_tube=length, th_wall=0.002, dimension_tube=0.021),
      redeclare model FlowModel_shell =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.BaffledShell_BellDelaware (shell=shell, from_dp=from_dp),
      redeclare model HeatTransfer_shell =
          TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaffledShell_BellDelaware (shell=shell),
      redeclare model FlowModel_tube =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=1000, m_flow_nominal=30/shell.n_T),
      redeclare model HeatTransfer_tube =
          TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=3000));
    SI.PressureDifference dp=hx.port_a_shell.p - hx.port_b_shell.p;
    SI.CoefficientOfHeatTransfer alpha=sum(hx.shell.heatTransfer.alphas)/nV "Mean over the volumes";
    SI.Mass m=sum(hx.shell.ms) "Water in the shell";
  equation
    connect(tube_in.ports[1], hx.port_a_tube);
    connect(tube_out.ports[1], hx.port_b_tube);
    connect(shell_in.ports[1], hx.port_a_shell);
    connect(shell_out.ports[1], hx.port_b_shell);
    shell_in.m_flow_in = m_flow;
  end Exchanger;
  Exchanger oneVolume(nV=1, from_dp=true, length=length, shell=shell, m_flow=m_flow);
  Exchanger fiveVolumes(nV=5, from_dp=false, length=length, shell=shell, m_flow=m_flow);
  Exchanger twentyVolumes(nV=20, from_dp=true, length=length, shell=shell, m_flow=m_flow);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={oneVolume.dp,fiveVolumes.dp,twentyVolumes.dp,oneVolume.alpha,fiveVolumes.alpha,twentyVolumes.alpha,
        oneVolume.m,fiveVolumes.m,twentyVolumes.m})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the shell side models <code>BaffledShell_BellDelaware</code> in <code>GenericDistributed_HX</code>, with 1, 5 and 20 volumes for a shell with
8 baffles. The shell side flow changes from 16 kg/s forward to 16 kg/s in reverse; the two nozzles differ, so the loss depends on the direction. The
second heat exchanger calculates the loss from the flow, the others the flow from the loss. The properties of the water are constant.</p>
<p>x[1] to x[3]: pressure loss of the shell side with 1, 5 and 20 volumes. x[4] to x[6]: its heat transfer coefficient. x[7] to x[9]: mass of the water in the shell.</p>
<p>Status: validated (reference: own calculation of the published equations outside Modelica; mass from the free volume between tubes and shell).</p>
</html>"));
end BaffledShell_Volumes;
