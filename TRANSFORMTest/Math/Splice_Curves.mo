within TRANSFORMTest.Math;
model Splice_Curves "Smooth steps with the cosine, tanh and sigmoid functions"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter Integer pos=2 "Value after the step";
  parameter Real neg=-3 "Value before the step";
  Real x=2*time/t_ref - 1 "Argument, from -1 to 1";
  Real y_cos[4]={TRANSFORM.Math.smoothing_cosN(x, 1.2, n) for n in 1:4} "Step from -0.6 to 0.6";
  Real y_splice[4]={TRANSFORM.Math.spliceCosN(pos, neg, x, 1.2, n) for n in 1:4} "Step from -0.6 to 0.6";
  Real dy_cos(unit="1/s")=der(y_cos[4]) "Slope of a step";
  Real dy_splice(unit="1/s")=der(y_splice[1]) "Slope of a step";
  Real y_tanh=TRANSFORM.Math.spliceTanh(pos + x, neg*x, x, 0.6) "Step from -0.6 to 0.6 between two lines";
  Real y_sigmoid=TRANSFORM.Math.spliceSigmoid(pos, neg, x, 12) + TRANSFORM.Math.sigmoid(x, -8) "A rising and a falling step";
  Real tails_tanh=log10(TRANSFORM.Math.spliceTanh(1, 0, x, 0.6) + 1e-12) + 2*log10(TRANSFORM.Math.spliceTanh(0, 1, x, 0.6) + 1e-12) "Distance to the values before and after the step";
  Real tails_sigmoid=log10(TRANSFORM.Math.spliceSigmoid(1, 0, x, 40) + 1e-12) + 2*log10(TRANSFORM.Math.spliceSigmoid(0, 1, x, 40) + 1e-12) "The same";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=14, x={y_cos[1],y_cos[2],y_cos[3],y_cos[4],y_splice[1],y_splice[2],y_splice[3],y_splice[4],dy_cos,dy_splice,y_tanh,y_sigmoid,tails_tanh,tails_sigmoid})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.smoothing_cosN</code>, <code>spliceCosN</code>, <code>spliceTanh</code>, <code>spliceSigmoid</code> and
<code>sigmoid</code>. The argument goes from -1 to 1.</p>
<p>x[1] to x[4]: <code>smoothing_cosN</code> with <code>n</code> = 1 to 4, inside and outside a step of 1.2. x[5] to x[8]: <code>spliceCosN</code> the same
way. x[9], x[10]: time derivative of x[4] and x[5]. x[11]: <code>spliceTanh</code> between two lines. x[12]: sum of <code>spliceSigmoid</code> and a falling
<code>sigmoid</code>. x[13], x[14]: how closely <code>spliceTanh</code> and <code>spliceSigmoid</code> reach the values before and after the step, as the
logarithm of the distance, the distance after the step counted twice.</p>
<p>Status: validated (reference: numerical integral of the power of the cosine; tanh(tan) and logistic function calculated outside Modelica).</p>
</html>"));
end Splice_Curves;
