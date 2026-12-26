within TRANSFORMTest.Math;
model Arrays_Sequences "Evenly spaced arrays, integral of a table, parabola through three points, rising factorial, hypergeometric function and test sequences"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real single[1]=TRANSFORM.Math.linspace_1D(3, 8 + s, 1) "One point is the mean";
  Real columns[4,2]=TRANSFORM.Math.linspaceRepeat_1D({1,10}, {4,-2 - 3*s}, 4) "Two columns";
  Real layers[3,2,2]=TRANSFORM.Math.linspaceRepeat_1D_multi([1,2; 3,4], [5,6 + s; 7,0], 3) "Four lines";
  Real integral=TRANSFORM.Math.integral_TrapezoidalRule({0,1,3,3.5}, {1,3 + s,7,-2}) "Uneven steps";
  Real c[3]=TRANSFORM.Math.quadraticCoefficients({4,1,2}, {27 - 6*s,3,7}) "Points in any order";
  Real factorial=TRANSFORM.Math.pochhammer(-2.5 + 5*s, 3) "Rising factorial, with a zero and a sign change";
  final parameter Real ternary[80]=TRANSFORM.Math.max_len_seq_ternary({-1,1,1,0}, {2,1,1,1}, 2) "Three levels, four digits";
  final parameter Real binary[64]=TRANSFORM.Math.max_len_seq_sine({1,0.8,-0.5}, {1,3,-8}, 0.25) "Sign of a sum of cosines, to which the sign of a harmonic does not matter";
  final parameter Real switches[12]=TRANSFORM.Math.max_len_seq__sine_time({1,0.8,-0.5}, {1,3,8}, 0.4) "Times of change in binary, with another bias";
  final parameter Real lengths[12]=TRANSFORM.Math.max_len_seq__sine_time({1,0.8,-0.5}, {1,3,8}, 0.4, false) "Lengths between these changes";
  Real correlation=sum((ternary[i] - 2)*(ternary[mod(i + 39, 80) + 1] - 2) for i in 1:80) "Of ternary with itself half a period later";
  Real h_log=TRANSFORM.Math.hypergeometric2F1(1, 1, 2, 0.6*s - 0.3) "-ln(1 - z)/z";
  Real h_atan=TRANSFORM.Math.hypergeometric2F1(0.5, 1, 1.5, -(0.7*s)^2, 40) "arctan(z)/z, more terms";
  Real h_many=TRANSFORM.Math.hypergeometric2F1(1, 1, 2, 0.5 + 0.3*s, 200) "-ln(1 - z)/z, 200 terms";
  Real h_ends=TRANSFORM.Math.hypergeometric2F1(1.5, -2, -4, 0.5 + s) "1 + 3/4*z + 5/16*z^2, a series that ends before it divides by zero";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=14, x={single[1],columns[3,2],layers[2,1,2],integral,c[2],factorial,correlation,sum(binary),switches[3] + s*switches[12],h_log,h_atan,lengths[3] + s*lengths[11],h_many,h_ends})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.linspace_1D</code>, <code>linspaceRepeat_1D</code>, <code>linspaceRepeat_1D_multi</code>,
<code>integral_TrapezoidalRule</code>, <code>quadraticCoefficients</code>, <code>pochhammer</code>, <code>max_len_seq_ternary</code>,
<code>max_len_seq_sine</code>, <code>max_len_seq__sine_time</code> and <code>hypergeometric2F1</code>.</p>
<p>x[1]: the mean as the only point. x[2]: a point of the second column. x[3]: a point of a matrix of lines. x[4]: integral over a table with uneven
steps. x[5]: linear coefficient of a parabola. x[6]: (q)(q + 1)(q + 2) for q from -2.5 to 2.5. x[7]: a ternary sequence of 80 values times itself
half a period later, which is minus the number of values that are not zero. x[8]: sum of a binary sequence of 64 values, with a harmonic of -8. x[9]: its third time of change
plus, multiplied by the input, its first value, with a bias of 0.4. x[10]: 2F1(1, 1; 2; z) for z from -0.3 to 0.3. x[11]: 2F1(0.5, 1; 1.5; -z^2) for z
from 0 to 0.7, with 40 terms. x[12]: the length before the third change of the same sequence plus, multiplied by the input, that of the last one.
x[13]: 2F1(1, 1; 2; z) for z from 0.5 to 0.8, with 200 terms. x[14]: 2F1(1.5, -2; -4; z) for z from 0.5 to 1.5, a series of three terms.</p>
<p>Status: validated (reference: by hand; for x[7] the known properties of a sequence of maximum length, 27, 26 and 27 values of each level, the second half the
first with the opposite sign; for x[8] the sign of the cosine sum at 64 points and for x[9] and x[12] its roots, calculated outside Modelica; for x[10], x[11] and x[13] -ln(1 - z)/z and
arctan(z)/z, to which the series must add up; for x[14] the three terms by hand).</p>
</html>"));
end Arrays_Sequences;
