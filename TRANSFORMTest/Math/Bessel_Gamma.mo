within TRANSFORMTest.Math;
model Bessel_Gamma "Bessel functions of the first and second kind and the gamma function"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  Real z=0.5 + 9*s "Argument, through 3, where the approximations change";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={TRANSFORM.Math.besselJ(0, z),TRANSFORM.Math.besselJ(1, -z),TRANSFORM.Math.besselJ(5, z),
      TRANSFORM.Math.besselJ(-3, z),TRANSFORM.Math.besselJ(2.5, 0.5 + 3*s),TRANSFORM.Math.besselY(0, z),TRANSFORM.Math.besselY(4, z),TRANSFORM.Math.gamma_Lanczos(-2.8 + 0.7*s),
      TRANSFORM.Math.gamma_Lanczos(0.2 + 5.8*s)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.besselJ</code>, <code>besselY</code> and <code>gamma_Lanczos</code>.</p>
<p>x[1] to x[4]: Bessel function of the first kind of order 0; of order 1 with a negative argument; of order 5 with arguments below and above 5, for which the recurrence
runs in different directions; and of order -3, with arguments from 0.5 to 9.5. x[5]: order 2.5, from the power series, up to an argument of 3.5. x[6], x[7]: second kind, orders 0 and 4.
x[8], x[9]: gamma function from -2.8 to -2.1 and from 0.2 to 6.</p>
<p>Orders that are not whole are covered only here, for a small order and small arguments: with an order of about 10, or with an argument far above the order, the power series
of <code>besselJ</code> is not accurate.</p>
<p>Status: validated (reference: the functions of scipy).</p>
</html>"));
end Bessel_Gamma;
