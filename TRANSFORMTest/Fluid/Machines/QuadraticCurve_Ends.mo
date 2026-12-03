within TRANSFORMTest.Fluid.Machines;
model QuadraticCurve_Ends
  "TRANSFORM.Math.quadraticCurve for four shapes of data, read from below the first to past the last point"
  extends TRANSFORM.Icons.Example;
  // TRANSFORM.Math.quadraticCurve, used by the five quadratic efficiency characteristics (pump and
  // turbine) and by power_quadraticCurve (no head or flow characteristic calls it), for four sets
  // of y at x_curve = {0, 1, 1.5}. x is ramped from -0.5 at 0 s to 2.5 at 30 s, so it leaves the
  // data at both ends (x = 0 at 5 s, x = 1.5 at 20 s). Inside the data the result is the
  // quadratic through the three points; outside it continues along the quadratic's tangent at the
  // end it leaves, and for a convex curve (slope rising) it is not less than 0.
  //   y_falling {60, 50, 35}: falling data, concave, as a head curve: 58.33 at x = -0.5, -1.67 at
  //   x = 2.5.
  //   y_humped {0.1, 0.8, 0.5}: concave with a maximum, as an efficiency curve: -0.68 at x = -0.5,
  //   -0.53 at x = 2.5.
  //   y_convex {10, 4, 2.5}: falling and convex: 14 at x = -0.5, 0.5 at x = 2.5.
  //   y_rising {1, 2, 4}: rising and convex, its minimum (0.875) at x = 0.25: 1.5 at x = -0.5, 9 at
  //   x = 2.5.
  //   unitTests.x: the four results, compared with the baseline.
  // On TRANSFORM main before the curve-end fix, outside the data the line restarted from the
  // highest or lowest y of the data instead of the end it left, and a convex curve took the slope of
  // the other end: y_humped jumped from 0.1 to 0.8 below x = 0 and from 0.5 to 0.1 above x = 1.5,
  // y_convex and y_rising jumped at both ends. y_falling is the same before and after.
  // Not checked: x_curve not in rising order, a convex curve whose line falls below 0.
  parameter Real x_curve[3] = {0, 1, 1.5} "Abscissa of the three points";
  parameter Real y_falling_curve[3] = {60, 50, 35} "Falling, concave (a head curve)";
  parameter Real y_humped_curve[3] = {0.1, 0.8, 0.5} "Concave with a maximum (an efficiency curve)";
  parameter Real y_convex_curve[3] = {10, 4, 2.5} "Falling, convex";
  parameter Real y_rising_curve[3] = {1, 2, 4} "Rising, convex";

  Modelica.Blocks.Sources.Ramp x(height=3, duration=30, offset=-0.5, startTime=0)
    "Abscissa: -0.5 at 0 s, ramped to 2.5 at 30 s";

  Real y_falling = TRANSFORM.Math.quadraticCurve(x.y, x_curve, y_falling_curve);
  Real y_humped = TRANSFORM.Math.quadraticCurve(x.y, x_curve, y_humped_curve);
  Real y_convex = TRANSFORM.Math.quadraticCurve(x.y, x_curve, y_convex_curve);
  Real y_rising = TRANSFORM.Math.quadraticCurve(x.y, x_curve, y_rising_curve);

  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={y_falling, y_humped, y_convex,
    y_rising})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=30, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Math.quadraticCurve</code> continues the quadratic through its
three points along the tangent at the end it leaves.</p>
</html>"));
end QuadraticCurve_Ends;
