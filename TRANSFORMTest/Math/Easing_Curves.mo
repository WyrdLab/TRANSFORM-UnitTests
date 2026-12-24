within TRANSFORMTest.Math;
model Easing_Curves "The 27 easing functions, one after the other"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter Integer pos=2 "Value after a step";
  parameter Real neg=-3 "Value before a step";
  parameter Real deltax=0.5 "Half the width of a step";
  Real x[3]={time/t_ref - 0.6*(2*i - 1) for i in 1:3} "Arguments of easeIn, easeOut and easeInOut";
  Real y[9]={
    TRANSFORM.Math.Easing.Sine.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Sine.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Sine.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Quad.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Quad.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Quad.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Cubic.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Cubic.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Cubic.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Quart.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Quart.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Quart.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Quint.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Quint.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Quint.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Expo.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Expo.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Expo.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Circ.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Circ.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Circ.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Back.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Back.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Back.easeInOut(pos, neg, x[3], deltax),
    TRANSFORM.Math.Easing.Elastic.easeIn(pos, neg, x[1], deltax) + TRANSFORM.Math.Easing.Elastic.easeOut(pos, neg, x[2], deltax) + TRANSFORM.Math.Easing.Elastic.easeInOut(pos, neg, x[3], deltax)} "One family of curves each";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x=y)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=3.6, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.Easing</code>. Each value adds the three functions of one family, whose steps from -3 to 2 follow one another:
<code>easeIn</code> from 0.1 to 1.1 s, <code>easeOut</code> from 1.3 to 2.3 s, <code>easeInOut</code> from 2.5 to 3.5 s.</p>
<p>x[1] to x[9]: Sine, Quad, Cubic, Quart, Quint, Expo, Circ, Back, Elastic.</p>
<p>Status: validated (reference: the curves of easings.net, with a cubic taken off <code>Expo</code> and <code>Elastic</code> so that they start with
value and slope zero, and <code>Back</code> with the coefficients 4 and 3, calculated outside Modelica).</p>
</html>"));
end Easing_Curves;
