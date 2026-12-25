within TRANSFORMTest.Math;
model AreaShares_CubicRoots
  "Shares of a moving division of an area in a fixed one, and cubic equations with evenly spaced or equal roots"
  extends TRANSFORM.Icons.Example;
  parameter Real[3] fixed={0.5,0.3,0.2} "Fixed areas";
  Real a=time "Part of the area that the first two variable areas share equally";
  Real[3,3] f "Shares of the fixed areas";
  Real[3,3] fA "Shares of the variable areas";
  Real k=if time < 0.5 then 1 else 2 "Factor on the roots of the cubic equations";
  Real[3] re_even "Roots of (x - 10*k)*(x - 20*k)*(x - 30*k)";
  Real[3] re_equal "Roots of (x - 2*k)^3";
  Real[3] re_flat "Real parts of the roots of x^3 + 1e-6*x + k";
  Real[3] re_near "Real parts of the roots of x^3 + 2e-5*x + k";
  Real[3] real_pair "Real roots of (x + 13*k)*(x^2 - 13*k*x + 155*k^2), 999 for a complex one";
  Real re_bound=TRANSFORM.Math.cubicRoots_SingleReal(1, 0, -7*k^2, 6*k^3, 2*k, Modelica.Constants.inf) "Root of (x - 2*k)*(x - k)*(x + 3*k) at the lower bound of an interval without upper limit";
  Real re_single=TRANSFORM.Math.cubicRoots_SingleReal(1, -500*k, 1, -500*k, 300, 3000) "Real root of (x - 500*k)*(x^2 + 1); the two others are complex";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=13, x={f[2, 1],f[3, 2],sum(f[:, 1]),fA[2, 1],max(re_even),sum(re_even) - max(re_even) - min(re_even),max(re_equal),min(re_equal),min(re_flat),min(re_near),min(real_pair),re_bound,re_single})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (fA,f) = TRANSFORM.Math.meanFactor({0.5*a,0.5*a,1 - a}, fixed);
  (,,re_even,) = TRANSFORM.Math.ComplexMath.ccubicRoots(1, -60*k, 1100*k^2, -6000*k^3);
  (,,re_equal,) = TRANSFORM.Math.ComplexMath.ccubicRoots(1, -6*k, 12*k^2, -8*k^3);
  (,,re_flat,) = TRANSFORM.Math.ComplexMath.ccubicRoots(1, 0, 1e-6, k);
  (,,re_near,) = TRANSFORM.Math.ComplexMath.ccubicRoots(1, 0, 2e-5, k);
  (real_pair,) = TRANSFORM.Math.cubicRoots_Real(1, 0, -14*k^2, 2015*k^3);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.variableFactor</code>, <code>Math.meanFactor</code> and <code>Math.ComplexMath.ccubicRoots</code>.</p>
<p>Areas: three fixed areas of 0.5, 0.3 and 0.2 and three variable ones of <code>time/2</code>, <code>time/2</code> and <code>1 - time</code>, so
that at first two variable areas lie in one fixed area, and at the start and the end some have the size 0. x[1], x[2]: shares of two fixed areas.
x[3]: sum of the shares of the first fixed area, 1. x[4]: share of the second variable area in the first fixed one.</p>
<p>Roots: x[5], x[6]: largest and middle root of a cubic with the roots 10, 20 and 30, which double at half time. x[7], x[8]: largest and smallest root of
<code>(x - 2)^3</code>, also doubled. x[9]: the real root of <code>x^3 + 1e-6*x + 1</code>, with 2 instead of 1 in the second half. x[10]: the same with <code>2e-5*x</code>. x[11]: the real root of
<code>(x + 13)*(x^2 - 13*x + 155)</code>, which has two complex ones, doubled in the second half. x[12]: the root 2 of <code>(x - 2)*(x - 1)*(x + 3)</code> searched for from 2 upwards, also doubled. x[13]: the only real root of <code>(x - 500)*(x^2 + 1)</code> between 300 and 3000, also doubled.</p>
<p>Status: validated (reference: overlap of the areas and factored cubics, by hand).</p>
</html>"));
end AreaShares_CubicRoots;
