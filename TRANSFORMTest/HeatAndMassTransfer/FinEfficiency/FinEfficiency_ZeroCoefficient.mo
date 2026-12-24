within TRANSFORMTest.HeatAndMassTransfer.FinEfficiency;
model FinEfficiency_ZeroCoefficient "All fins while the heat transfer coefficient falls to zero"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.FinEfficiency;
  SI.CoefficientOfHeatTransfer alpha=max(0, 400*(1 - time)) "Falls to 0 at 1 s and stays there";
  F.GenericFin generic(alpha=alpha, lambda=200, perimeter=0.022, crossArea=1e-5, L=0.04);
  F.GenericFin generic_tip(alpha=alpha, lambda=200, perimeter=0.022, crossArea=1e-5, L=0.04, use_adiabaticTip=false);
  F.StraightRectangular rectangular(alpha=alpha, lambda=200, th=0.002, L=0.04, W=1);
  F.StraightTriangular triangular(alpha=alpha, lambda=200, th=0.002, L=0.04, W=1);
  F.StraightParabolic parabolic(alpha=alpha, lambda=200, th=0.002, L=0.04, W=1);
  F.SpineRectangular pin(alpha=alpha, lambda=200, D=0.004, L=0.04);
  F.SpineTriangular cone(alpha=alpha, lambda=200, D=0.004, L=0.04);
  F.RectangleAnnular annular(alpha=alpha, lambda=200, r_inner=0.01, r_outer=0.03, th=0.001, pitch=0.005);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={generic.eta,generic_tip.eta,rectangular.eta,triangular.eta,parabolic.eta,pin.eta,cone.eta,annular.eta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1.2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the fin efficiencies while the heat transfer coefficient falls from 400 W/(m2.K) to 0 at 1 s and stays there. Without heat
transfer a fin has the temperature of its base all over, so its efficiency is 1.</p>
<p>x[1], x[2]: <code>GenericFin</code> without and with heat at the tip. x[3] to x[5]: straight fins, rectangular, triangular and parabolic.
x[6], x[7]: round pin and cone. x[8]: annular fin.</p>
<p>Status: validated (reference: textbook formulas written out outside Modelica, and the limit 1).</p>
</html>"));
end FinEfficiency_ZeroCoefficient;
