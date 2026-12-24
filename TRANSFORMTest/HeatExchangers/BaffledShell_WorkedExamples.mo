within TRANSFORMTest.HeatExchangers;
model BaffledShell_WorkedExamples
  "Bell-Delaware functions of a baffled shell: heat transfer coefficient, and pressure loss with its parts"
  extends TRANSFORM.Icons.Example;
  import Modelica.Constants.pi;
  import Losses = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
  import TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BellDelaware_BaffledShell;
  import TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell;
  // Water at 60 degC and 1 bar, and at the wall at 50 degC
  parameter SI.Density d=983.2;
  parameter SI.DynamicViscosity mu=0.4660e-3;
  parameter SI.ThermalConductivity lambda=0.6507;
  parameter SI.PrandtlNumber Pr=4185*0.4660e-3/0.6507;
  parameter SI.PrandtlNumber Pr_w=4182*0.5465e-3/0.6406;
  parameter BaffledShell shell_heat(D_i=0.310, D_l=0.307, H=0.076, nBaffles=4, S=0.184, S_E_a=0.184, d_o=0.025, d_B=0.026, s1=0.032, s2=0.0277, n_T=66, n_W=25,
    DB=0.285, e1=0.0125, nes=8, n_MR=5, n_MRE=7.5, n_RW=2.5, d_N_a=0.2) "66 tubes, 4 baffles";
  parameter BaffledShell shell_loss(D_i=0.597, D_l=0.59, H=0.1345, nBaffles=8, S=0.25, S_E_a=0.315, d_o=0.025, d_B=0.026, s1=0.032, s2=0.0277, n_T=258, n_W=82,
    DB=0.56, e1=0.029, nes=16, n_MR=11, n_MRE=15.5, n_RW=4.5, d_N_a=0.21) "258 tubes, 8 baffles";
  Real share=0.75 + 0.25*time "Share of the volume flow rate";
  SI.MassFlowRate m_flow_heat=share*20/3600*d;
  SI.MassFlowRate m_flow_loss=share*60/3600*d;
  SI.CoefficientOfHeatTransfer alpha=Nu_BellDelaware_BaffledShell(
      shell_heat,
      m_flow_heat*pi/2*shell_heat.d_o/(shell_heat.D_i*shell_heat.S*mu),
      Pr,
      Pr_w)*lambda/(pi/2*shell_heat.d_o);
  SI.PressureDifference dp=Losses.dp_of_m_flow(shell_loss, d, mu, mu, m_flow_loss);
  SI.PressureDifference dp_central=k*Losses.fRe2_CentralCross(
      toggleStaggered=true, d_B=0.026, D_i=0.597, D_l=0.59, DB=0.56, H=0.1345, s1=0.032, s2=0.0277, S=0.25, e1=0.029, nes=16, n_W=82, n_T=258, n_MR=11, n_s=0,
      mu=mu, mu_w=mu, m_flow=m_flow_loss, d_o=0.025);
  SI.PressureDifference dp_end=k*Losses.fRe2_EndCross(
      toggleStaggered=true, d_o=0.025, D_i=0.597, DB=0.56, s1=0.032, s2=0.0277, S=0.25, S_E=0.315, e1=0.029, nes=16, n_MR=11, n_MRE=15.5, n_s=0,
      mu=mu, mu_w=mu, m_flow=m_flow_loss);
  SI.PressureDifference dp_window=k*Losses.fRe2_Window(
      toggleStaggered=true, d_B=0.026, d_o=0.025, D_i=0.597, D_l=0.59, H=0.1345, s1=0.032, s2=0.0277, S=0.25, e1=0.029, nes=16, n_RW=4.5, n_W=82, n_T=258,
      mu=mu, mu_w=mu, m_flow=m_flow_loss);
  SI.PressureDifference dp_inlet=k*(0.025/0.21)^2*Losses.fRe2_Nozzle(
      d_N=0.21, d_o=0.025, n_T=258, D_i=0.597, D_BE=0.56, mu=mu, m_flow=m_flow_loss, isReducingNozzle=true);
  SI.PressureDifference dp_outlet=k*(0.025/0.21)^2*Losses.fRe2_Nozzle(
      d_N=0.21, d_o=0.025, n_T=258, D_i=0.597, D_BE=0.56, mu=mu, m_flow=m_flow_loss, isReducingNozzle=false);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={alpha,dp,dp_central,dp_end,dp_window,dp_inlet,dp_outlet})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  parameter Real k(unit="Pa")=mu^2/(2*d*0.025^2) "Pressure loss for fRe2 = 1, based on d_o";
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nu_BellDelaware_BaffledShell</code> and for the functions of <code>BellDelawareSTHX_ShellSide</code>, with water at 60 degC:
two staggered bundles of 25 mm tubes, while the flow rises from 75 % to 100 % of 20 m3/h (heat transfer) and 60 m3/h (pressure loss). The dimensions
and the targets at full flow, 3324 W/(m2.K) and 3200 Pa, are those typed in the older examples of
<code>TRANSFORM.Obsolete.HeatExchangers.BellDelaware_STHX.Examples.Verification</code>; they were not confirmed from the book named there.</p>
<p>x[1]: heat transfer coefficient, wall at 50 degC. x[2]: pressure loss from nozzle to nozzle. x[3] to x[7]: one central cross flow, one end cross flow, one
window, the inlet and the outlet nozzle.</p>
<p>Status: validated (reference: own calculation of the published equations outside Modelica; both targets are met within 1 %).</p>
</html>"));
end BaffledShell_WorkedExamples;
