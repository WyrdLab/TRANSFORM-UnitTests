within TRANSFORMTest.Fluid.Machines;
model PumpCurve_OldPathDerivative
  "A pump curve called by its deprecated path and differentiated in time"
  extends TRANSFORM.Icons.Example;
  // Fluid.ClosureRelations.PumpCharacteristics.Functions.PerformanceCurve is a deprecated alias of
  // Math.PerformanceCurve. A model that still calls the old path must keep the analytic derivative
  // (PerformanceCurve_der); without it a tool differentiates splineDerivatives and fails to build.
  // The curve is read from below its first point to past its last, while the speed ratio falls
  // from 1 into the low-speed band near zero (r_N < 0.05). z_old integrates der(y_old), so it
  // follows y_old - y_old(0) only if the derivative is right.
  parameter Real x_curve[3]={0,1,1.5} "Flow points";
  parameter Real y_curve[3]={2,1.6,0.4} "Head points";
  Real x=-0.1 + 1.8*time "Flow, through and past the data";
  Real r_N=1 - 0.99*time "Speed ratio, down into the low-speed band";
  Real y_old=TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Functions.PerformanceCurve(
      x, x_curve, y_curve, r_N=r_N) "The curve by its deprecated path";
  Real z_old(start=0, fixed=true) "Integral of der(y_old)";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={y_old, z_old})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(z_old) = der(y_old);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: a pump curve called by its deprecated path keeps its analytic time
derivative.</p>
</html>"));
end PumpCurve_OldPathDerivative;
