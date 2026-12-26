within TRANSFORMTest.Math;
model Bessel_Orders "Bessel functions of orders that are not whole, negative or high, and the gamma function of large numbers"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={TRANSFORM.Math.besselJ(10.5, 5 + 15*s),TRANSFORM.Math.besselJ(3.5, 20 + 20*s),TRANSFORM.Math.besselJ(-0.5, 0.5 + 9*s),
      TRANSFORM.Math.besselJ(-7.3, 2 + 8*s),TRANSFORM.Math.besselJ(40.25, 20 + 30*s)/1e-3,TRANSFORM.Math.besselJ(5, 1e-22*(1 + s))/1e-113,TRANSFORM.Math.besselI(200, 100 + 20*s)/1e-30,
      Modelica.Math.log10(TRANSFORM.Math.gamma_Lanczos(141.5 + 29*s)),Modelica.Math.log10(-TRANSFORM.Math.gamma_Lanczos(-150.9 + 0.8*s)),
      Modelica.Math.log10(TRANSFORM.Math.besselI(0, 700 + 12*s)),s + TRANSFORM.Math.gamma_Lanczos(-190.5 - 100*s)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.besselJ</code> with orders and arguments beyond those of <code>Bessel_Gamma</code>, for <code>besselI</code> of a high order and for <code>gamma_Lanczos</code> of large numbers.</p>
<p>x[1] to x[5]: Bessel function of the first kind of the orders 10.5, 3.5, -0.5, -7.3 and 40.25 (this one in 1e-3), with arguments below and above the order. x[6]: order 5 with an argument of 1e-22 to 2e-22, in 1e-113.
x[7]: modified Bessel function of the first kind of order 200 with arguments from 100 to 120, in 1e-30. x[8]: decimal logarithm of the gamma function from 141.5 to 170.5. x[9]: that of its negative value from -150.9 to -150.1.
x[10]: decimal logarithm of the modified Bessel function of order 0 from 700 to 712, close to the largest number of a computer. x[11]: gamma function from -190.5 to -290.5, where it is smaller than the smallest number of a computer, plus the time.</p>
<p>Not covered: the messages for arguments that <code>besselJ</code> refuses, because they stop the run.</p>
<p>Status: validated (reference: mpmath with 60 digits).</p>
</html>"));
end Bessel_Orders;
