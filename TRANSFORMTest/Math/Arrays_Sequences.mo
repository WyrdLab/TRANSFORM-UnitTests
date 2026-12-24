within TRANSFORMTest.Math;
model Arrays_Sequences "Evenly spaced arrays, integral of a table, parabola through three points, rising factorial and test sequences"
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
  final parameter Real binary[64]=TRANSFORM.Math.max_len_seq_sine({1,0.8,-0.5}, {1,3,8}, 0.25) "Sign of a sum of cosines";
  final parameter Real switches[12]=TRANSFORM.Math.max_len_seq__sine_time({1,0.8,-0.5}, {1,3,8}, 0.25) "Times of change in binary";
  Real correlation=sum((ternary[i] - 2)*(ternary[mod(i + 39, 80) + 1] - 2) for i in 1:80) "Of ternary with itself half a period later";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={single[1],columns[3,2],layers[2,1,2],integral,c[2],factorial,correlation,sum(binary),switches[3] + s*switches[12]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.linspace_1D</code>, <code>linspaceRepeat_1D</code>, <code>linspaceRepeat_1D_multi</code>,
<code>integral_TrapezoidalRule</code>, <code>quadraticCoefficients</code>, <code>pochhammer</code>, <code>max_len_seq_ternary</code>,
<code>max_len_seq_sine</code> and <code>max_len_seq__sine_time</code>.</p>
<p>x[1]: the mean as the only point. x[2]: a point of the second column. x[3]: a point of a matrix of lines. x[4]: integral over a table with uneven
steps. x[5]: linear coefficient of a parabola. x[6]: (q)(q + 1)(q + 2) for q from -2.5 to 2.5. x[7]: a ternary sequence of 80 values times itself
half a period later, which is minus the number of values that are not zero. x[8]: sum of a binary sequence of 64 values. x[9]: its third time of change
plus, multiplied by the input, its first value.</p>
<p>Status: validated (reference: by hand; for x[7] the known properties of a sequence of maximum length, 27, 26 and 27 values of each level, the second half the
first with the opposite sign; for x[8] and x[9] the sign of the cosine sum at 64 points, calculated outside Modelica).</p>
</html>"));
end Arrays_Sequences;
