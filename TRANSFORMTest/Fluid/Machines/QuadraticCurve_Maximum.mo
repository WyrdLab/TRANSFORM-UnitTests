within TRANSFORMTest.Fluid.Machines;
model QuadraticCurve_Maximum
  "TRANSFORM.Math.quadraticCurveMaximum: the highest value of a parabola between, at and beyond its points"
  extends TRANSFORM.Icons.Example;
  // Function that the quadratic efficiency characteristics of the pumps use to warn of an efficiency
  // above 1. With y = c1 + c2*x + c3*x^2 through three points the vertex is at -c2/(2*c3).
  //   y_between: {0, 1, y3} at x = {0, 1, 1.5}, y3 from 0.5 to 1. With b = (1.5 - y3)/0.75 the curve is
  //     (1 + b)*x - b*x^2 and its highest value (1 + b)^2/(4*b): 49/48 at y3 = 0.5, 1 at y3 = 0.75
  //     (vertex on the middle point), 25/24 at y3 = 1.
  //   y_beyond: {0, 0.6, 0.8} at the same x: the vertex, x = 2.75, lies beyond the points, so the
  //     highest value is that of the last point, 0.8.
  //   y_upward: {1, 0.2, 0.9} at x = {0, 1, 2}: the parabola opens upward, so the highest value is that
  //     of the first point, 1.
  //   y_falling: the points of y_between at y3 = 0.5 in falling order of x, 49/48.
  //   y_negative: {-1, -2, -1 + 1.5*time} at x = {0, 1, 2}: opens upward, where quadraticCurve is held at 0, so
  //     the highest value is 0, or the last point where it is above.
  // The function does not exist in TRANSFORM 1.3.0.
  Real y3 = 0.5 + 0.5*time "Third value of the first curve";
  Real y_between = TRANSFORM.Math.quadraticCurveMaximum({0, 1, 1.5}, {0, 1, y3});
  Real y_beyond = TRANSFORM.Math.quadraticCurveMaximum({0, 1, 1.5}, {0, 0.6, 0.8});
  Real y_upward = TRANSFORM.Math.quadraticCurveMaximum({0, 1, 2}, {1, 0.2, 0.9});
  Real y_falling = TRANSFORM.Math.quadraticCurveMaximum({1.5, 1, 0}, {0.5, 1, 0});
  Real y_negative = TRANSFORM.Math.quadraticCurveMaximum({0, 1, 2}, {-1, -2, -1 + 1.5*time});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={y_between, y_beyond, y_upward,
    y_falling,y_negative})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the highest value of the parabola through three points, with its vertex between the points, on the middle point and beyond the last point, opening upward, with negative values, and with the points in falling order. Status: validated (reference: the vertex of the parabola, by hand).</p>
</html>"));
end QuadraticCurve_Maximum;
