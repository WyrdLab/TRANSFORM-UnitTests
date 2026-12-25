within TRANSFORMTest.Math;
model Arrays_Spacing "Arrays filled from corners, faces and ends, and running sums"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real sums[4]=TRANSFORM.Math.cumulativeSum({0.5,-2,3 + s,4}) "Running sums";
  Real corners[3,4]=TRANSFORM.Math.linspace_2Dcorner(1, 4 + s, -2, 9, 3, 4) "Matrix from its four corners";
  Real faces[3,4,5]=TRANSFORM.Math.linspace_3Dface(1, 2, 3, 5, 7, 11 + s, 3, 4, 5) "Array from its six faces";
  Real points[4] "Negative points, the same ratio from each to the next";
  Real steps[3] "Differences of points";
  Real steps_only[4]=TRANSFORM.Math.logspace_dx(0.5, 40 + 10*s, 5) "Differences of five positive points";
  Real radii[5]=TRANSFORM.Math.radialspace(1, 3 + s, 5) "Radii of four rings of equal area";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={sums[3],corners[2, 3],faces[2, 3, 2],faces[1, 3, 5],faces[3, 1, 1],points[3],steps[2],steps_only[4],radii[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (points,steps) = TRANSFORM.Math.logspace(-2, -50 - 10*s, 4);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.cumulativeSum</code>, <code>linspace_2Dcorner</code>, <code>linspace_3Dface</code>, <code>logspace</code>,
<code>logspace_dx</code> and <code>radialspace</code>.</p>
<p>x[1]: third running sum of four values. x[2]: a point inside a 3 x 4 matrix between its corners. x[3], x[4], x[5]: a point inside a 3 x 4 x 5 array, one on an edge,
where two faces meet, and one in a corner, where three meet. x[6], x[7]: third of four points between two negative values and the step before it. x[8]: last step of five points.
x[9]: second radius of a cylinder with a hole that is cut into four rings.</p>
<p>Status: validated (reference: by hand; bilinear interpolation for x[2], mean of the lines between opposite faces for x[3] and mean of the faces for x[4] and x[5],
geometric sequence, equal ring areas).</p>
</html>"));
end Arrays_Spacing;
