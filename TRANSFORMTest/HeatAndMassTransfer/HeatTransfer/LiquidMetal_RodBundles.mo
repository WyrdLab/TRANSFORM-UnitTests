within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model LiquidMetal_RodBundles "Nusselt numbers of liquid metal along rod bundles that get wider"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.PrandtlNumber Pr=0.006 "Prandtl number of sodium";
  SI.PecletNumber Pe=50 + 950*time/t_end;
  Real PD=1.12 + 0.3*time/t_end "Ratio of rod pitch to rod diameter";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={F.Nu_Borishanskii(
        Pe/Pr,
        Pr,
        PD),F.Nu_FFTF(
        Pe/Pr,
        Pr,
        PD),F.Nu_modifiedSchad(
        Pe/Pr,
        Pr,
        PD)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nu_Borishanskii</code> (x[1]), <code>Nu_FFTF</code> (x[2]) and <code>Nu_modifiedSchad</code> (x[3]) while the Peclet number goes
from 50 to 1000 and the pitch-to-diameter ratio from 1.12 to 1.42. The first equation changes at a Peclet number of 200, the third at 150.</p>
<p>Status: validated (reference: the published equations, written out outside Modelica).</p>
</html>"));
end LiquidMetal_RodBundles;
