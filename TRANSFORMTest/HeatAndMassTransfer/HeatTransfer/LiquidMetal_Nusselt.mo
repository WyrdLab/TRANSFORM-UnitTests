within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model LiquidMetal_Nusselt "Nusselt numbers of liquid metal in a tube and along rod bundles"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase;
  parameter SI.PrandtlNumber Pr=0.005 "Prandtl number of sodium";
  SI.PecletNumber Pe=150 + 3850*time;
  SI.NusseltNumber Nu_T=F.InternalFlow.Nu_LiquidMetal_Developed_Circular(
      Pe/Pr,
      Pr,
      constantTwall=true) "Tube, constant wall temperature";
  SI.NusseltNumber Nu_H=F.InternalFlow.Nu_LiquidMetal_Developed_Circular(
      Pe/Pr,
      Pr,
      constantTwall=false) "Tube, constant heat flux";
  SI.NusseltNumber Nu_narrow=F.ExternalFlow.LiquidMetal.Nu_GraberRieger(
      Pe/Pr,
      Pr,
      PDratio=1.3) "Rod bundle, pitch-to-diameter ratio 1.3";
  SI.NusseltNumber Nu_wide=F.ExternalFlow.LiquidMetal.Nu_GraberRieger(
      Pe/Pr,
      Pr,
      PDratio=1.8) "Rod bundle, pitch-to-diameter ratio 1.8";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Nu_T,Nu_H,Nu_narrow,Nu_wide})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nu_LiquidMetal_Developed_Circular</code> and <code>Nu_GraberRieger</code> at Peclet numbers from
150 to 4000.</p>
<p>x[1]: tube with constant wall temperature. x[2]: tube with constant heat flux, always 2 larger. x[3], x[4]: rod bundles with a
pitch-to-diameter ratio of 1.3 and 1.8.</p>
<p>Status: validated (reference: Eq. 2, 3 and 7 of Pfrang and Struwe, FZKA 7352, 2007).</p>
</html>"));
end LiquidMetal_Nusselt;
