within TRANSFORMTest.Math;
model Splice_Curves "Smooth steps with the cosine, tanh and sigmoid functions"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter Integer pos=2 "Value after the step";
  parameter Real neg=-3 "Value before the step";
  Real x=time/t_ref - 0.5 "Argument, from -0.5 to 0.5";
  Real y_cos[3]={TRANSFORM.Math.smoothing_cosN(x, 1.25, n) for n in 1:3} "Inside the step";
  Real y_splice[3]={TRANSFORM.Math.spliceCosN(pos, neg, x, 1.25, n) for n in 1:3} "Inside the step";
  Real y_narrow=TRANSFORM.Math.spliceCosN(pos, neg, x, 0.4) "Step from -0.2 to 0.2";
  Real y_tanh=TRANSFORM.Math.spliceTanh(pos + x, neg*x, x, 0.3) "Step from -0.3 to 0.3 between two lines";
  Real y_sigmoid=TRANSFORM.Math.spliceSigmoid(pos, neg, x, 12) + TRANSFORM.Math.sigmoid(x, -8) "A rising and a falling step";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={y_cos[1],y_cos[2],y_cos[3],y_splice[1],y_splice[2],y_splice[3],y_narrow,y_tanh,y_sigmoid})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.smoothing_cosN</code>, <code>spliceCosN</code>, <code>spliceTanh</code>, <code>spliceSigmoid</code> and
<code>sigmoid</code>. The argument goes from -0.5 to 0.5.</p>
<p>x[1] to x[3]: <code>smoothing_cosN</code> with <code>n</code> = 1 to 3, inside a step of 1.25. x[4] to x[6]: <code>spliceCosN</code> the same way. x[7]:
<code>spliceCosN</code> with its default <code>n</code>, inside and outside a step of 0.4. x[8]: <code>spliceTanh</code> between two lines. x[9]: sum of
<code>spliceSigmoid</code> and a falling <code>sigmoid</code>.</p>
<p>Not covered: <code>n</code> = 4, and <code>n</code> = 1 and 3 outside the step.</p>
<p>Status: validated (reference: numerical integral of the power of the cosine; tanh(tan) and logistic function calculated outside Modelica).</p>
</html>"));
end Splice_Curves;
