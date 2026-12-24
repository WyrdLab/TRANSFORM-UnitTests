within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model Plane_SideAreas "Side areas of a plane wall divided in x, and in x and y"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  SI.Length length_x=0.1*(1 + time) "Thickness";
  Geo.Plane_1D g1(nX=3, length_x=length_x, length_y=2, length_z=3);
  Geo.Plane_2D g2(nX=3, nY=2, length_x=length_x, length_y=2, length_z=3);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={sum(g1.surfaceAreas_2a),sum(g1.surfaceAreas_2b),sum(g1.surfaceAreas_3a),sum(g1.surfaceAreas_3b),
        sum(g2.surfaceAreas_3a)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the areas of the sides across which a plane wall is not divided. The wall is 2 m high (y) and 3 m wide (z), and its
thickness (x) grows from 0.1 to 0.2 m.</p>
<p>x[1], x[2]: sides 2a and 2b (at constant y) of <code>Plane_1D</code>. x[3], x[4]: its sides 3a and 3b (at constant z). x[5]: side 3a of
<code>Plane_2D</code>, which is the same face.</p>
<p>Status: validated (reference: thickness times width, thickness times height).</p>
</html>"));
end Plane_SideAreas;
