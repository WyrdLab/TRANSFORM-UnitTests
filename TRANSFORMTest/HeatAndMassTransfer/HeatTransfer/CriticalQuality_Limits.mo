within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model CriticalQuality_Limits "Critical heat flux and film boiling: small tubes, flow that reverses, no steam"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase;
  SI.Length D=0.003 + 0.010*time "Diameter";
  SI.HeatFlux q=2e5 + 6e5*time "Heat flux";
  Real x_low=F.CHF.Biasi_quality(3500, 90e5, 1.4, D, 1.38e6) "Both relations: high quality up to about 5.6 mm, low quality above, 3 to 13 mm";
  Real x_high=F.CHF.Biasi_quality(-700, 40e5, 1.1, 0.7*D, 1.71e6) "High quality relation, reversed flow, 2.1 to 9.1 mm";
  Real x_reversal=F.CHF.Biasi_quality(2000 - 4000*time, 60e5, 1.9, 0.014, 1.57e6) "Flow that reverses";
  Real x_EPRI=F.CHF.EPRI_quality(q, 0.8*q, G=0, P_red=0.6, K_g=1.4, cwall=true) "Critical quality at rest";
  SI.HeatFlux q_EPRI=F.CHF.EPRI_flux(q, 0.8*q, 0.25, 0, -0.05, 0.4, 1.2) "Critical heat flux at rest";
  SI.CoefficientOfHeatTransfer alpha=F.PostCHF.alpha_Groeneveld(0.008, 5.03e-5, 0.0503, max(0, 0.4*time - 0.2), 1.9e-5, 739.7, 36.5, 0.063, 0.95)
    "Film boiling, no steam until 0.5 s";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={x_low,x_high,x_reversal,x_EPRI,q_EPRI,alpha})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Biasi_quality</code>, <code>EPRI_quality</code>, <code>EPRI_flux</code> and <code>alpha_Groeneveld</code> at the ends of their use.</p>
<p>x[1], x[2]: critical quality of Biasi while the diameter rises from 3 to 13 mm (the high quality relation decides up to about 5.6 mm, the low quality
relation above) and from 2.1 to 9.1 mm (high quality relation, reversed
flow). The exponent of the diameter changes at 10 mm. x[3]: the same function while the flow goes from 2000 to -2000 kg/(m2.s); the quality jumps at 300 kg/(m2.s).
x[4], x[5]: EPRI correlation without flow, which counts as 1 kg/(m2.s), for a rising heat flux. x[6]: heat transfer coefficient of film boiling at 1000 kg/(m2.s),
without steam until 0.5 s, then up to a quality of 0.2.</p>
<p>Status: validated (reference: the published correlations written out outside Modelica; for x[1] to x[3] the critical heat flux solved with the heat balance of the tube).</p>
</html>"));
end CriticalQuality_Limits;
