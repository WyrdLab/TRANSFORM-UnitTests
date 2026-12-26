within TRANSFORMTest.Math;
model Bessel_Derivatives "Time derivatives of modified Bessel functions, of the hypergeometric function and of the rising factorial"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real y[6]={TRANSFORM.Math.besselI(0, 3*s - 1),TRANSFORM.Math.besselI(2, 3*s - 1),TRANSFORM.Math.besselK(0, 1 + 3*s),TRANSFORM.Math.besselK(3, 1 + 3*s),
      TRANSFORM.Math.hypergeometric2F1(1.2, 0.7, 2.3, 0.2 + 0.6*s, 30),TRANSFORM.Math.pochhammer(s + 0.5, 4)} "Values of the functions";
  Real dy[6](each unit="1/s")=der(y) "Their time derivatives";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={dy[1]*t_ref,dy[2]*t_ref,dy[3]*t_ref,dy[4]*t_ref,dy[5]*t_ref,dy[6]*t_ref,Modelica.Math.log10(TRANSFORM.Math.besselI_der(1, 705 + 8.9*s, 1e-300))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the time derivatives of <code>Math.besselI</code>, <code>besselK</code>, <code>hypergeometric2F1</code> and <code>pochhammer</code>.</p>
<p>x[1], x[2]: I of order 0 and 2, for an argument from -1 to 2. x[3], x[4]: K of order 0 and 3, from 1 to 4. x[5]: 2F1(1.2, 0.7; 2.3; z) for z from 0.2 to 0.8, with 30 terms. x[6]: the rising factorial of four factors. x[7]: decimal logarithm of the derivative of I of order 1 from 705 to 713.9, close to the largest number of a computer, for an argument that changes by 1e-300 per second.</p>
<p>Status: validated (reference: derivatives calculated outside Modelica with 30 digits).</p>
</html>"));
end Bessel_Derivatives;
