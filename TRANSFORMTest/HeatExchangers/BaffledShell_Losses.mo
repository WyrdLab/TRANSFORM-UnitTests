within TRANSFORMTest.HeatExchangers;
model BaffledShell_Losses
  "Baffled shell with wider ends, with loose tube holes and with in-line tubes: loss and coefficient in both flow directions"
  extends TRANSFORM.Icons.Example;
  import Modelica.Constants.pi;
  import Losses = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
  import TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BellDelaware_BaffledShell;
  import TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell;
  SI.Density d=976 - 10*time;
  SI.DynamicViscosity mu=0.38e-3*(1 + 0.2*time);
  SI.DynamicViscosity mu_w=0.60e-3*(1 - 0.1*time) "Wall colder than the fluid";
  parameter BaffledShell wideEnds(D_i=0.310, D_l=0.307, H=0.076, nBaffles=4, S=0.184, S_E_a=1.25*0.184, S_E_b=1.6*0.184, d_o=0.025, d_B=0.026, s1=0.032, s2=0.0277,
    n_T=66, n_W=25, DB=0.285, e1=0.0125, nes=8, n_MR=5, n_MRE=7.5, n_RW=2.5, n_s=1, d_N_a=0.2, d_N_b=0.15) "Ends and nozzles differ";
  parameter BaffledShell looseHoles(D_i=0.2002, D_l=0.2002, H=0.05, nBaffles=9, S=0.048, S_E_a=0.067, d_o=0.012, d_B=0.01224, s1=0.018, s2=0.0115,
    n_T=85, n_W=22, DB=0.177, e1=0.0131, nes=9, n_MR=7, n_MRE=9, n_RW=2, d_N_a=0) "No gap at the shell, loose tube holes, narrowest gap to the next tube row";
  parameter BaffledShell inLine(D_i=0.4, D_l=0.396, H=0.1, nBaffles=5, S=0.2, S_E_a=0.24, toggleStaggered=false, d_o=0.02, d_B=0.0205, s1=0.03, s2=0.028,
    n_T=96, n_W=36, DB=0.36, e1=0.025, nes=11, n_MR=7, n_MRE=10, n_RW=1, d_N_a=0.12) "In-line tubes, few of them in the windows";
  Real s=(time - 1)^3 "Flow, from -1 to 1";
  SI.MassFlowRate m_flows[3]={5*s,3*s,8*s};
  SI.PressureDifference dps[3]={Losses.dp_of_m_flow(wideEnds, d, mu, mu_w, m_flows[1]),Losses.dp_of_m_flow(looseHoles, d, mu, mu_w, m_flows[2]),Losses.dp_of_m_flow(inLine, d, mu, mu_w, m_flows[3])};
  SI.MassFlowRate m_flows_inverse[3]={Losses.m_flow_of_dp(wideEnds, d, mu, mu_w, dps[1]),Losses.m_flow_of_dp(looseHoles, d, mu, mu_w, dps[2]),Losses.m_flow_of_dp(inLine, d, mu, mu_w, dps[3])};
  SI.PressureDifference dp_integral "First loss from its derivative";
  SI.MassFlowRate m_flow_integral "First flow from the derivative of the inverse";
  SI.CoefficientOfHeatTransfer alpha=Nu_BellDelaware_BaffledShell(
      wideEnds,
      abs(m_flows[1])*pi/2*wideEnds.d_o/(wideEnds.D_i*wideEnds.S*mu),
      2.4,
      4.0)*0.66/(pi/2*wideEnds.d_o);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x=cat(1, dps, m_flows_inverse, {dp_integral,m_flow_integral,alpha}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  dp_integral = dps[1];
  m_flow_integral = m_flows_inverse[1];
equation
  der(dp_integral) = der(dps[1]);
  der(m_flow_integral) = der(m_flows_inverse[1]);
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the shell side functions of the Bell-Delaware method where the worked examples do not reach. The flow goes from full reverse
through zero to full forward flow; the wall is colder than the fluid, and the properties change in time. Shells: ends 1.25 and 1.6 times as wide as the central baffle spacing,
with a pair of sealing strips and two sizes of nozzles; no gap between baffles and shell but loose tube holes, without nozzles, and with rows so close that the gap to the next row limits the flow; in-line tubes, with one row in a window.</p>
<p>x[1] to x[3]: pressure loss of the three shells. x[4] to x[6]: the flow calculated back from these losses. x[7], x[8]: the first loss and
the first flow, integrated from their derivatives, also across the join at a Reynolds number of 100. x[9]: heat transfer coefficient of the first shell, which does not depend on the end spacings.</p>
<p>Status: validated (reference: own calculation of the published equations outside Modelica).</p>
</html>"));
end BaffledShell_Losses;
