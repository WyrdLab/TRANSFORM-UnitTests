within TRANSFORMTest.Math;
model Digamma_Roots "Digamma function and cubic equations with roots of very different size"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real k=10^(-5 + 7.9*s) "Size of the roots";
  Real[3] re_one "The root k and twice 999 for the complex ones";
  Real[3] re_two "Roots k, k and -3*k";
  Real[3] re_tiny "The root 1e-16*(1 + s) and twice 999 for the complex ones";
  Real n_one "Number of real roots of x^3 - k^3";
  Real n_two "of (x - k)^2*(x + 3*k)";
  Real n_three "of (x - k)*(x - 2*k)*(x - 3*k)";
  Real[3] im_three "Imaginary parts of its roots";
  Real[3] im_pair "Imaginary parts of the roots of the last equation";
  Real im_size=max({abs(im_pair[1]),abs(im_pair[2]),abs(im_pair[3])})/(d*k) + 10*noEvent(if max({abs(im_three[1]),abs(im_three[2]),abs(im_three[3])}) > 0 then 1 else 0) + s "Of a pair and of three real roots";
  Real n_near "of (x - k)*(x - k*(1 + d))*(x + 3*k)";
  Real n_pair "of (x^2 - 2*k*x + k^2*(1 + d^2))*(x + 3*k)";
  parameter Real d=1e-6 "Relative distance of two roots, and imaginary part of a pair of roots";
  parameter Real x_psi[5]={0.3,2.5,10.2,47,-3.6} "Arguments of the digamma function";
  parameter Real psi_ref[5]={-3.502524222200133,0.7031566406452432,2.272567904845172,3.839471581084572,0.3926752844747129} "Its values";
  Real psi_error[5]={abs(TRANSFORM.Math.psi(x_psi[i]) - psi_ref[i]) for i in 1:5} "Errors";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x={TRANSFORM.Math.psi(0.4 + 60*s),TRANSFORM.Math.psi(-6.8 + 0.7*s, 3),n_one + s,n_two + s,n_three + s,n_near + 10*n_pair + s,log10(min(re_one)),max(re_two)/k,1e9*max(psi_error) + s,1e16*min(re_tiny),1e-17*TRANSFORM.Math.psi(-1e-17*(1 + s)),im_size})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (re_one,n_one) = TRANSFORM.Math.cubicRoots_Real(1, 0, 0, -k^3);
  (re_tiny,) = TRANSFORM.Math.cubicRoots_Real(1, 0, 0, -(1e-16*(1 + s))^3);
  (re_two,n_two) = TRANSFORM.Math.cubicRoots_Real(2, 2*k, -10*k^2, 6*k^3);
  (,n_three) = TRANSFORM.Math.cubicRoots_Real(1, -6*k, 11*k^2, -6*k^3);
  (,n_near) = TRANSFORM.Math.cubicRoots_Real(1, k*(1 - d), -k^2*(5 + 2*d), 3*k^3*(1 + d));
  (,n_pair) = TRANSFORM.Math.cubicRoots_Real(1, k, k^2*(d^2 - 5), 3*k^3*(1 + d^2));
  (,,,im_three) = TRANSFORM.Math.ComplexMath.ccubicRoots(1, -6*k, 11*k^2, -6*k^3);
  (,,,im_pair) = TRANSFORM.Math.ComplexMath.ccubicRoots(1, k, k^2*(d^2 - 5), 3*k^3*(1 + d^2));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.psi</code> and <code>Math.ComplexMath.ccubicRoots</code> with <code>cubicRoots_Real</code>.</p>
<p>x[1]: digamma function from 0.4 to 60.4. x[2]: between two of its poles, from -6.8 to -6.1. x[9]: largest error at five arguments, times 1e9, plus the time. x[11]: 1e-17 to 2e-17 below the pole at 0, times 1e-17. x[12]: imaginary part of the pair of complex roots over 1e-6 of their size (1), plus ten if one of the three real roots has an imaginary part, plus the time.</p>
<p>Cubic equations whose roots grow from 1e-5 to 794. x[3] to x[5]: number of distinct real roots, plus the time, for one real root (1), two equal roots (2) and three roots (3).
x[6]: the same for three roots of which two are 1e-6 of their size apart (3), plus ten times that for a pair of complex roots with an imaginary part of 1e-6 of their size (1). x[7]: decimal logarithm of the only real root. x[8]: the two equal roots over their size, 1. x[10]: a root of 1e-16 to 2e-16, times 1e16.</p>
<p>Status: validated (reference: x[1], x[2] scipy; x[11] -1/x, by hand; the others from the factored equations, by hand).</p>
</html>"));
end Digamma_Roots;
