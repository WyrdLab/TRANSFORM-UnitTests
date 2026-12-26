within TRANSFORMTest.Math;
model Parabola_Derivative "Time derivative of the parabola through three points, past its ends and at its limit"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.Math.quadraticCurve;
  Real t=time;
  Real y[4]={quadraticCurve(3 + t + t^2, {0,1,3}, {9,8,2}),quadraticCurve(-1 - t^2, {0,1,3}, {9,8,2}),quadraticCurve(4 + t + t^2, {0,1.9,4}, {4,-0.1,4}),quadraticCurve(
      1.9 + 0.2*t, {0,1.9,4}, {4,-0.1,4})} "Above and below the points; above the points of a convex curve; where the limit at 0 holds";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={der(y[1]),der(y[2]),der(y[3]),der(y[4])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the time derivative that a tool forms from <code>Math.quadraticCurve</code>. Only in OpenModelica: Dymola does not differentiate this function.</p>
<p>x[1], x[2]: past the last and before the first point of a falling curve. x[3]: past the last point of a convex curve. x[4]: where this curve is held at 0.</p>
<p>Status: validated (reference: derivative of the parabola and of its tangents, calculated outside Modelica with 30 digits).</p>
</html>"));
end Parabola_Derivative;
