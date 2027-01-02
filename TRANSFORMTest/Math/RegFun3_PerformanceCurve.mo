within TRANSFORMTest.Math;
model RegFun3_PerformanceCurve "Monotonic curve between two points with given slopes, and a pump curve at a changing speed, with time derivatives"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real y_cubic "One cubic is enough";
  Real c_cubic "Slope of this cubic at one point, by the rule of the function";
  Real y_steep "Two cubics with a straight line between them";
  Real c_steep "Slope of the straight line, by the rule of the function";
  Real y_falling "Falling, flat at one end";
  Real c_falling "Slope of the straight line";
  Real dy_steep(unit="1/s")=der(y_steep) "Time derivative";
  Real r_N=0.9 - 1.1*s "Relative speed, down through the range below delta to a reversed speed";
  Real volume=-0.2 + 0.6*s "Abscissa, from below the first to beyond the last point of the curve";
  Real head=TRANSFORM.Math.PerformanceCurve(
      x=volume,
      x_curve={0,1,2.5},
      y_curve={10,8,1},
      d={-1,-3,-6},
      r_N=r_N,
      delta=0.2) "Value of the pump curve";
  Real dhead(unit="1/s")=der(head) "Its time derivative, from PerformanceCurve_der";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={y_cubic,c_cubic,y_steep,c_steep,dy_steep,y_falling,c_falling,head,dhead})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (y_cubic,c_cubic) = TRANSFORM.Math.regFun3(1 + 2*s, 1, 3, 2, 5 + 0.5*s, 1.2, 2.5);
  (y_steep,c_steep) = TRANSFORM.Math.regFun3(2*s, 0, 2, 1, 2, 5, 4);
  (y_falling,c_falling) = TRANSFORM.Math.regFun3(-1 + 4*s, -1, 3, 2, -6, 0, -9.5);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.regFun3</code> and for <code>Math.PerformanceCurve</code> with <code>PerformanceCurve_der</code>.</p>
<p>x[1], x[2]: a curve between two points that is one cubic, whose upper end moves, and its slope at one point: at the inflection point until this leaves the interval at 0.53 s, then at the point whose distance from the middle, times that of the inflection point, is the square of half the width. x[3], x[4], x[5]: a curve with slopes of 5 and 4 at its ends, between which the mean slope is only 0.5:
two cubics with a straight line between them, the slope of this line, and the time derivative. x[6], x[7]: a falling curve that is flat at one end and steep at the other, and the slope of its line. x[8], x[9]: a pump curve of three points while the
flow rises and the speed falls from 0.9 to -0.2 of the nominal one, and its time derivative.</p>
<p>The slope of the straight line is a choice of the function, not a result of the conditions at the two points: a quarter of the smaller one of the mean slope and the slope of the single cubic at its inflection point, but at least
a tenth of the mean slope, and at least the slope at which the cubics fill the interval. The reference takes this rule from the function. x[4] and x[7] therefore only lock the rule against change, x[2] checks the slope of the cubic at the point that the rule names, and x[3], x[5] and x[6] check
the curve that follows from it.</p>
<p>Status: validated (reference: cubics from the values and slopes at their ends and the similarity laws, written out outside Modelica; derivatives from difference quotients of these), except x[4] and x[7], which follow the
own rule of the function and are regression-locked only.</p>
</html>"));
end RegFun3_PerformanceCurve;
