within TRANSFORMTest.Nuclear.CoreSubchannels;
model Assembly_DuctShapes "Six duct shapes with pins, whose width grows"
  extends TRANSFORM.Icons.Example;
  SI.Length w=0.05*(1 + 0.2*time) "Width of the duct";
  TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Assembly ducts[6](
    assemblyType={"Square","Hexagonal","Circular","Trapezoidal","Rhombic","Triangular"},
    each width_FtoF_inner=w,
    each rs_outer={0.004},
    each nPins=3,
    each nPins_nonFuel=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x=cat(1, ducts.crossArea, ducts.perimeter))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the duct shapes of <code>Assembly</code>: a width from 50 to 60 mm, three fuel pins and one other pin of 8 mm.</p>
<p>x[1] to x[6]: flow area in a square, a hexagon, a circle, and a half, a third and a sixth of the hexagon. x[7] to x[12]: wetted perimeter of the same.</p>
<p>Status: validated (reference: corner points of each shape, with area and perimeter of the polygon, calculated outside Modelica).</p>
</html>"));
end Assembly_DuctShapes;
