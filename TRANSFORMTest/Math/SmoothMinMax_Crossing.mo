within TRANSFORMTest.Math;
model SmoothMinMax_Crossing "Smooth maximum and minimum of two lines that cross, and a line held between two limits"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real x1=-2 + 5*s "First argument, rising";
  Real x2=1 - 1.5*s "Second argument, falling, equal to the first at s = 6/13";
  Real dx=0.6 + 0.5*s "Width of the transition, growing";
  Real y_max=TRANSFORM.Math.smoothMax_exponential(x1, x2, dx) "Smooth maximum";
  Real dy_max(unit="1/s")=der(y_max) "Its time derivative, from smoothMax_exponential_der";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={y_max,dy_max,TRANSFORM.Math.smoothMax_exponential(2000 + x1, 2000 + x2, dx) - 2000,
      TRANSFORM.Math.smoothMax_splice(x1, x2, dx),TRANSFORM.Math.smoothMin_exponential(x1 - 2000, x2 - 2000, dx) + 2000,TRANSFORM.Math.smoothMin_cubic(x1, x2, 2*dx),
      TRANSFORM.Math.smoothMin_quadratic(x1, x2, 2*dx),TRANSFORM.Math.smoothMin_splice(x1, x2, dx),TRANSFORM.Math.clamp(x1, -0.7, 1.9)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.smoothMax_exponential</code> with <code>smoothMax_exponential_der</code>, <code>smoothMax_splice</code>,
<code>smoothMin_exponential</code>, <code>smoothMin_cubic</code>, <code>smoothMin_quadratic</code>, <code>smoothMin_splice</code> and
<code>clamp</code>. One argument rises from -2 to 3, the other falls from 1 to -0.5, and the width of the transition grows.</p>
<p>x[1], x[2]: maximum by the exponential form and its time derivative. x[3]: the same with 2000 added to both arguments and taken off again, where the plain form
would overflow. x[4]: maximum by a splice. x[5]: minimum by the exponential form, far below zero. x[6], x[7]: minimum with a cubic and with a quadratic term.
x[8]: minimum by a splice. x[9]: the first argument held between -0.7 and 1.9.</p>
<p>Status: validated (reference: the logarithm of a sum of exponentials, the polynomial forms of Quilez, <i>Smooth minimum</i>, and
(1 + tanh(tan(pi*x/(2*dx))))/2, written out outside Modelica; the derivative from difference quotients of that maximum).</p>
</html>"));
end SmoothMinMax_Crossing;
