within TRANSFORMTest.Math;
model Parabola_BesselHighOrder "Quadratic curve with points in falling order, Bessel functions of high order and a sampled sequence"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={TRANSFORM.Math.quadraticCurve(1 + 3*s, {3,1.5,0}, {-1,-0.5,2}),TRANSFORM.Math.quadraticCurve(1 + 3*s, {3,1.5,0}, {-3,1,1.5}),log10(TRANSFORM.Math.besselK(1000, 1000 + 100*s)),log10(TRANSFORM.Math.besselI(2000, 1000 + 450*s)),log10(TRANSFORM.Math.besselK(1500, 1000 + 100*s)),sum(TRANSFORM.Math.max_len_seq_sine({1,1}, {0,3}, 0.5)) + s})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.quadraticCurve</code>, <code>besselK</code>, <code>besselI</code> and <code>max_len_seq_sine</code>.</p>
<p>x[1]: a convex curve whose points are given in falling order: it is kept at 0 or above. x[2]: a concave one, which is not. Above the largest abscissa, 3, both continue as a straight line.</p>
<p>x[3] to x[5]: decimal logarithm of K of order 1000, I of order 2000 and K of order 1500. On the way to these results the functions pass values that are too small or too large for a number.</p>
<p>x[6]: sum of nine samples of a sequence, plus the time. The sum of the cosines is 1 + cos(6*pi*t); it is exactly 0 in the middle sample, which has the lower level, and positive in the others.</p>
<p>Status: validated (reference: parabolas by hand; the recurrence and the series in logarithms outside Modelica, checked with scipy; the sequence by hand).</p>
</html>"));
end Parabola_BesselHighOrder;
