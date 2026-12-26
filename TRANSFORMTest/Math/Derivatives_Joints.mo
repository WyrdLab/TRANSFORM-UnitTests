within TRANSFORMTest.Math;
model Derivatives_Joints "Time derivatives where the terms of a function overflow or two branches meet"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s(unit="1")=time/t_ref "Input, from 0 to 1";
  Real y_sig=TRANSFORM.Math.sigmoid(-20 + 40*s, 100) "Step that is far away at the start";
  Real y_soft=TRANSFORM.Math.sigmoid(-20 + 40*s, 0.2) "Wide step";
  Real y_max2=TRANSFORM.Math.smoothMax_quadratic(3*s, s, 0.5) "Values that are equal at the start";
  Real y_max3=TRANSFORM.Math.smoothMax_cubic(3*s, s, 0.5);
  Real y_min2=TRANSFORM.Math.smoothMin_quadratic(-3*s, -s, 0.5);
  Real y_min3=TRANSFORM.Math.smoothMin_cubic(-3*s, -s, 0.5);
  Real y_pow=TRANSFORM.Math.regExponent_cinterp(-1 + 2*s, 0.6, 4.5) "Power above 3";
  Real d_sig(unit="1/s")=der(y_sig);
  Real d_soft(unit="1/s")=der(y_soft);
  Real d_max2(unit="1/s")=der(y_max2);
  Real d_max3(unit="1/s")=der(y_max3);
  Real d_min2(unit="1/s")=der(y_min2);
  Real d_min3(unit="1/s")=der(y_min3);
  Real d_pow(unit="1/s")=der(y_pow);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={y_sig,d_soft,d_max2,d_max3,d_min2,d_min3,y_pow,d_pow,d_sig})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the time derivatives of <code>Math.sigmoid</code>, <code>smoothMax_quadratic</code>, <code>smoothMax_cubic</code>, <code>smoothMin_quadratic</code>, <code>smoothMin_cubic</code>
and <code>regExponent_cinterp</code>.</p>
<p>x[1], x[9]: a narrow step at half time and its derivative; at the start <code>k*x</code> is -2000. x[2]: derivative of a wide step.</p>
<p>x[3] to x[6]: derivatives of the smooth maximum and minimum of two values that rise from 0 with the slopes 3 and 1 (fall, for the minimum). At the start, where the values are equal, it is the mean of both.</p>
<p>x[7], x[8]: a power of 4.5 and its derivative, also inside the range around zero in which smaller powers are replaced by a cubic.</p>
<p>Status: validated (reference: derivatives by hand).</p>
</html>"));
end Derivatives_Joints;
