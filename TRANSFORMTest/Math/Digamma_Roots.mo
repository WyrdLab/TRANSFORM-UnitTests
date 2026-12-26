within TRANSFORMTest.Math;
model Digamma_Roots "Digamma function and cubic equations with roots of very different size"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real k=10^(-5 + 7.9*s) "Size of the roots";
  Real[3] re_one "The root k and twice 999 for the complex ones";
  Real[3] re_two "Roots k, k and -3*k";
  Real n_one "Number of real roots of x^3 - k^3";
  Real n_two "of (x - k)^2*(x + 3*k)";
  Real n_three "of (x - k)*(x - 2*k)*(x - 3*k)";
  Real n_near "of (x - k)*(x - 1.001*k)*(x - 1.002*k)";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={TRANSFORM.Math.psi(0.4 + 60*s),TRANSFORM.Math.psi(-6.8 + 0.7*s, 3),n_one + s,n_two + s,n_three + s,n_near + s,log10(min(re_one)),max(re_two)/k})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (re_one,n_one) = TRANSFORM.Math.cubicRoots_Real(1, 0, 0, -k^3);
  (re_two,n_two) = TRANSFORM.Math.cubicRoots_Real(2, 2*k, -10*k^2, 6*k^3);
  (,n_three) = TRANSFORM.Math.cubicRoots_Real(1, -6*k, 11*k^2, -6*k^3);
  (,n_near) = TRANSFORM.Math.cubicRoots_Real(1, -3.003*k, 3.006002*k^2, -1.003002*k^3);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.psi</code> and <code>Math.ComplexMath.ccubicRoots</code> with <code>cubicRoots_Real</code>.</p>
<p>x[1]: digamma function from 0.4 to 60.4. x[2]: between two of its poles, from -6.8 to -6.1.</p>
<p>Cubic equations whose roots grow from 1e-5 to 794. x[3] to x[6]: number of distinct real roots, plus the time, for one real root (1), two equal roots (2), three roots (3) and three roots that are
0.1 % apart (3). x[7]: decimal logarithm of the only real root. x[8]: the two equal roots over their size, 1.</p>
<p>Status: validated (reference: x[1], x[2] scipy; the others from the factored equations, by hand).</p>
</html>"));
end Digamma_Roots;
