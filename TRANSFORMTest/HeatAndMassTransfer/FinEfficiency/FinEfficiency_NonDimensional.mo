within TRANSFORMTest.HeatAndMassTransfer.FinEfficiency;
model FinEfficiency_NonDimensional "The seven fins with the fin parameter given and without alpha and lambda"
  extends TRANSFORM.Icons.Example;
  package Fins = TRANSFORM.HeatAndMassTransfer.FinEfficiency;
  Real mL=0.4 + time "Fin parameter";
  Fins.GenericFin generic(use_NonDimensional=true, use_adiabaticTip=false, mL=mL, perimeter=0.09, L=0.03, crossArea=2e-4);
  Fins.StraightRectangular rectangular(use_NonDimensional=true, mL=mL, th=0.002, L=0.03, W=0.4);
  Fins.StraightTriangular triangular(use_NonDimensional=true, mL=1.2*mL, th=0.004, L=0.05, W=0.3);
  Fins.StraightParabolic parabolic(use_NonDimensional=true, mL=0.9*mL, th=0.006, L=0.04, W=0.5);
  Fins.SpineRectangular pin(use_NonDimensional=true, mL=0.8*mL, D=0.008, L=0.06);
  Fins.SpineTriangular cone(use_NonDimensional=true, mL=1.1*mL, D=0.01, L=0.07);
  Fins.RectangleAnnular annular(use_NonDimensional=true, mr_inner=0.7*mL, mr_outer=1.6*mL, r_inner=0.014, r_outer=0.031, th=0.002, pitch=0.007);
  Fins.RectangleAnnular flat(use_NonDimensional=true, mr_inner=mL, mr_outer=mL, r_inner=0.014, r_outer=0.014, th=0.002, pitch=0.007) "Ring without height";
  Fins.RectangleAnnular low(use_NonDimensional=true, mr_inner=2 - 1e-7, mr_outer=2 + 2e-7, r_inner=0.014, r_outer=0.015, th=0.002, pitch=0.007) "Ring of almost no height";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={generic.eta*generic.surfaceArea,rectangular.eta*rectangular.surfaceArea,triangular.eta*triangular.surfaceArea,
        parabolic.eta*parabolic.surfaceArea,pin.eta*pin.surfaceArea + cone.eta*cone.surfaceArea,annular.eta_overall*annular.surfaceArea_total,flat.eta + low.eta*time})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>use_NonDimensional = true</code> of the fins in <code>HeatAndMassTransfer.FinEfficiency</code>: the fin parameter and the sizes are given,
the heat transfer coefficient and the conductivity are not.</p>
<p>Efficiency times area, with a fin parameter that rises: x[1]: fin with a convective tip. x[2]: rectangular fin. x[3]: triangular fin. x[4]: parabolic fin. x[5]: sum of
the round and the conical pin. x[6]: annular fin with the open tube. x[7]: efficiency of an annular fin without height, plus the time multiplied by that of one with a height of 1.5e-7 of its radius: both are 1.</p>
<p>Status: validated (reference: textbook formulas with hyperbolic and modified Bessel functions, calculated outside Modelica).</p>
</html>"));
end FinEfficiency_NonDimensional;
