within TRANSFORMTest.Math;
model Easing_CircleEnds "Circular easing close to its steep end"
  extends TRANSFORM.Icons.Example;
  parameter Real s=1 - 5e-10 "Distance from the middle over half the width";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={
    1e5*TRANSFORM.Math.Easing.Circ.easeOut(1, 0, -s, 1),1e5*(1 - TRANSFORM.Math.Easing.Circ.easeIn(1, 0, s, 1)),
    TRANSFORM.Math.Easing.Circ.easeOut(1, 0, time - 1, 1),TRANSFORM.Math.Easing.Circ.easeIn(1, 0, time - 1, 1)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=2, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>x[1], x[2]: 1e5 times the distance from the end value, 5e-10 of half the width away from the steep end, of <code>easeOut</code> and <code>easeIn</code>.
x[3], x[4]: the two curves from end to end.</p>
<p>Status: validated (reference: equation of a circle, by hand: the root of 5e-10 is 2.236e-5).</p>
</html>"));
end Easing_CircleEnds;
