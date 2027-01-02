within TRANSFORMTest.Math;
model RegFun3_Slopes "Monotonic curve between two points with equal slopes, with small slopes and with a slope that falls all the way"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={TRANSFORM.Math.regFun3(1 + 2*s, 1, 3, -1, 3, 4, 4),TRANSFORM.Math.regFun3(-2 + 4*s, -2, 2, 1, -7, -0.8, -0.8),TRANSFORM.Math.regFun3(3*s, 0, 3, 0, -6, -9, -9),1e4*TRANSFORM.Math.regFun3(1e5*s, 0, 1e5, 0, 0.01, 5e-7, 4e-7),TRANSFORM.Math.regFun3(1 + 2*s, 1, 3, -1, 3, 0.5, 0.5),TRANSFORM.Math.regFun3(2 + 3*s, 2, 5, 1, 4, 2, 0.1),TRANSFORM.Math.regFun3(1e-8*s, 0, 1e-8, 0, 1, 4e8, 4e8),TRANSFORM.Math.regFun3(s, 0, 1, 0, 1, 3, 0.05),TRANSFORM.Math.regFun3(s, 0, 1, 0, 1, 0.05, 3),TRANSFORM.Math.regFun3(s, 0, 1, 0, -1, -3.2, 0)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.regFun3</code>.</p>
<p>Equal slopes at both points. x[1]: rising, slopes of 4 where the line between the points has 2: one cubic. x[2]: falling, -0.8 against -2: one cubic. x[3]: falling, -9 against -2, too steep for one monotonic cubic:
two cubics and a line between them, whose slope by the rule of the function is -0.375, a quarter of the slope of 1.5 that the single cubic would have in the middle, with the sign of the fall. x[5]: rising and flatter than the line between the points.</p>
<p>x[6]: from slope 2 to slope 0.1, between points on a line of slope 1: one cubic, whose slope falls all the way.</p>
<p>x[4]: the small slopes 5e-7 and 4e-7 over a width of 1e5, times 1e4.</p>
<p>x[7]: points only 1e-8 apart, with slopes of 4e8: the curve between points at a distance of 1 with slopes of 4.</p>
<p>x[8] and x[9]: almost flat at the upper and at the lower end, with the inflection point within 0.04 of this end: one cubic, flatter there than a tenth of the slope of the line between the points.
x[10]: falling and flat at the upper end, with the inflection point 0.06 from it: two cubics and a line between them, whose slope by the rule of the function is that distance, -0.056.</p>
<p>Status: validated (reference: cubics from the values and slopes at their ends, written out outside Modelica; x[3], x[4], x[7] and x[10] take the slope of the line from the rule of the function).</p>
</html>"));
end RegFun3_Slopes;
