within TRANSFORMTest.Blocks;
model OffTimer_Transition "Timer that a slope resets, a smooth transition and a linear combination"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_unit=1;
  parameter SI.Time period=8 "The signal rises until 2 s, falls until 6 s and rises until 10 s";
  Modelica.Blocks.Sources.BooleanTable input_on(table={1,3,7,9}) "true from 1 to 3 s and from 7 to 9 s";
  TRANSFORM.Blocks.OffTimer_DerivativeInformed rising "Reset while the signal rises";
  TRANSFORM.Blocks.OffTimer_DerivativeInformed falling(positiveDerivative=false) "Reset while the signal falls";
  TRANSFORM.Blocks.SmoothTransition transition(deltax=4) "From 4 to 12 s, centered on 8 s";
  TRANSFORM.Blocks.LinearDependency combination(
    k0=2,
    k1=-0.5*time/t_unit,
    k2=3);
  Real s=2*sin(2*Modelica.Constants.pi*time/period) "Signal whose slope counts";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={rising.y,falling.y,transition.y,combination.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(input_on.y, rising.u);
  connect(input_on.y, falling.u);
  rising.s = s;
  falling.s = s;
  transition.u1 = 10;
  transition.u2 = 3 - 0.5*time/t_unit;
  transition.x = time/t_unit - 8;
  combination.u1 = 4;
  combination.u2 = 1 + time/t_unit;
  annotation (experiment(StopTime=16, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>OffTimer_DerivativeInformed</code>, <code>SmoothTransition</code> and <code>LinearDependency</code> of <code>TRANSFORM.Blocks</code>.</p>
<p>x[1]: time since the input was last false while the signal began to rise, reset at 6, 9 and 14 s. x[2]: the same for a falling signal, reset at 3 and
10 s. x[3]: passage from a falling line to 10. x[4]: combination of two inputs with a factor that changes.</p>
<p>Status: validated (reference: the times at which both conditions become true, and the formulas, by hand).</p>
</html>"));
end OffTimer_Transition;
