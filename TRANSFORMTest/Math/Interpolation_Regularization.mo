within TRANSFORMTest.Math;
model Interpolation_Regularization "Powers with a cubic near zero, Hermite splines and the Arrhenius equation"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter SI.Temperature T_start=300 "Temperature at the start";
  parameter SI.TemperatureDifference dT=500 "Rise of the temperature in t_ref";
  parameter Real x_data[4]={-0.8,-0.2,0.1,0.7} "Support points";
  parameter Real y_data[4]={1,3,2,5} "Values at the support points";
  parameter Real d_data[4]={1,0,2,-1} "Slopes at the support points";
  Real x=2*time/t_ref - 1 "Argument, from -1 to 1";
  Real y_root=TRANSFORM.Math.regRoot_cinterp(x, 0.3) "Square root";
  Real y_exp=TRANSFORM.Math.regExponent_cinterp(x, 0.3, 0.7) "Power below 1";
  Real y_square=TRANSFORM.Math.regExponent_cinterp(x, -0.3, 2) "Power above 1, negative interval";
  Real y_cubic=TRANSFORM.Math.cubicHermiteSpline(x, 1.5, -1.5, 3, 1, -1, 2) "One cubic, given from right to left";
  Real y_spline=TRANSFORM.Math.cspline(x, x_data, y_data, d_data) "Three cubics and a line on both sides";
  Real k=TRANSFORM.Math.arrheniusEquation(T=T_start + dT*time/t_ref, A=1e5, Ea=1e4, beta=2) "Rate";
  Real dy_root(unit="1/s")=der(y_root);
  Real dy_exp(unit="1/s")=der(y_exp);
  Real dy_spline(unit="1/s")=der(y_spline);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={y_root,dy_root,y_exp,dy_exp,y_square,y_cubic,y_spline,dy_spline,k})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.regRoot_cinterp</code>, <code>regExponent_cinterp</code>, their derivative functions, <code>cubicHermiteSpline</code>,
<code>cspline</code> and <code>arrheniusEquation</code>. The argument goes from -1 to 1.</p>
<p>x[1], x[2]: square root with a cubic within 0.3 of zero, and its time derivative. x[3], x[4]: the same for the power 0.7. x[5]: power 2. x[6]: one cubic
whose points are given from right to left. x[7], x[8]: <code>cspline</code> through four points, extended by lines, and its time derivative.
x[9]: rate at 300 to 800 K with the exponent 2.</p>
<p>The derivative of x[1] exactly at zero is not checked.</p>
<p>Status: validated (reference: the powers and the cubics with their end values and slopes, calculated outside Modelica).</p>
</html>"));
end Interpolation_Regularization;
