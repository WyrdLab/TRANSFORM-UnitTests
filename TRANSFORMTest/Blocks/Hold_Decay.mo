within TRANSFORMTest.Blocks;
model Hold_Decay "Blocks that latch, hold, count time and decay, and comparisons of two signals"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input";
  Boolean pulse=time > 3.3*t_ref and time < 4*t_ref or time > 7*t_ref "True twice";
  Boolean early=time < 1.5*t_ref or time > 3*t_ref and time < 4.4*t_ref or time > 8*t_ref "True from the start, then twice more";
  Modelica.Blocks.Sources.RealExpression rising(y=2*s - 0.1*s^2) annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  Modelica.Blocks.Sources.RealExpression falling(y=3 - 0.7*s) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Sources.BooleanExpression pulseSignal(y=pulse) annotation (Placement(transformation(extent={{-80,15},{-60,35}})));
  Modelica.Blocks.Sources.BooleanExpression earlySignal(y=early) annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.Blocks.Logical.Latch latch annotation (Placement(transformation(extent={{-20,70},{0,90}})));
  TRANSFORM.Blocks.Logical.LatchHold hold annotation (Placement(transformation(extent={{-20,40},{0,60}})));
  TRANSFORM.Blocks.Logical.SwitchHold switch annotation (Placement(transformation(extent={{-20,10},{0,30}})));
  TRANSFORM.Blocks.TimerTotal timer annotation (Placement(transformation(extent={{-20,-40},{0,-20}})));
  TRANSFORM.Blocks.Sources.ExponentialDecay decay(lambda=0.4, offset=5, frac=0.2, startTime=2.5)
    annotation (Placement(transformation(extent={{-20,-70},{0,-50}})));
  TRANSFORM.Blocks.RealExpression named annotation (Placement(transformation(extent={{40,-70},{60,-50}})));
  TRANSFORM.Utilities.Diagnostics.CheckEquality difference(threshold=1.5) annotation (Placement(transformation(extent={{40,40},{60,60}})));
  TRANSFORM.Utilities.Diagnostics.AssertEquality late(startTime=9.7, threshold=11.5) "Wrong by more than the threshold before the check begins"
    annotation (Placement(transformation(extent={{40,10},{60,30}})));
  TRANSFORM.Utilities.Diagnostics.AssertEquality tolerant(threshold=13.1) "Wrong by less than the threshold"
    annotation (Placement(transformation(extent={{40,-20},{60,0}})));
  Modelica.Blocks.Sources.RealExpression far(y=rising.y + (if time < 5*t_ref then 20 else 11)) annotation (Placement(transformation(extent={{0,-5},{20,15}})));
  Modelica.Blocks.Sources.RealExpression shifted(y=falling.y + 13) annotation (Placement(transformation(extent={{0,-25},{20,-5}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={if latch.y then 1 + s else 0,hold.y,switch.y,timer.y,decay.y,3*named.y - 1,difference.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(pulseSignal.y, latch.u) annotation (Line(points={{-59,25},{-40,25},{-40,80},{-22,80}}, color={255,0,255}));
  connect(pulseSignal.y, hold.trigger) annotation (Line(points={{-59,25},{-40,25},{-40,56},{-22,56}}, color={255,0,255}));
  connect(rising.y, hold.u) annotation (Line(points={{-59,50},{-22,50}}, color={0,0,127}));
  connect(rising.y, switch.u1) annotation (Line(points={{-59,50},{-50,50},{-50,28},{-22,28}}, color={0,0,127}));
  connect(pulseSignal.y, switch.u2) annotation (Line(points={{-59,25},{-40,25},{-40,20},{-22,20}}, color={255,0,255}));
  connect(falling.y, switch.u3) annotation (Line(points={{-59,0},{-30,0},{-30,12},{-22,12}}, color={0,0,127}));
  connect(earlySignal.y, timer.u) annotation (Line(points={{-59,-30},{-22,-30}}, color={255,0,255}));
  connect(decay.y, named.u) annotation (Line(points={{1,-60},{38,-60}}, color={0,0,127}));
  connect(rising.y, difference.u1) annotation (Line(points={{-59,50},{-50,50},{-50,64},{20,64},{20,56},{38,56}}, color={0,0,127}));
  connect(falling.y, difference.u2) annotation (Line(points={{-59,0},{-10,0},{-10,34},{16,34},{16,44},{38,44}}, color={0,0,127}));
  connect(rising.y, late.u1) annotation (Line(points={{-59,50},{-50,50},{-50,64},{20,64},{20,26},{38,26}}, color={0,0,127}));
  connect(far.y, late.u2) annotation (Line(points={{21,5},{28,5},{28,14},{38,14}}, color={0,0,127}));
  connect(falling.y, tolerant.u1) annotation (Line(points={{-59,0},{-10,0},{-10,-4},{38,-4}}, color={0,0,127}));
  connect(shifted.y, tolerant.u2) annotation (Line(points={{21,-15},{30,-15},{30,-16},{38,-16}}, color={0,0,127}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Latch</code>, <code>LatchHold</code> and <code>SwitchHold</code> of <code>Blocks.Logical</code>, for <code>Blocks.TimerTotal</code>, <code>Blocks.Sources.ExponentialDecay</code>
and <code>Blocks.RealExpression</code>, and for <code>AssertEquality</code> and <code>CheckEquality</code> of <code>Utilities.Diagnostics</code>.</p>
<p>x[1]: 1 plus the time once a signal has been true, which is first at 3.3 s; 0 before. x[2]: a curved signal that is held from 3.3 to 4 s and from 7 s on. x[3]: the value of one of two signals at the last change of a third.
x[4]: time for which a signal has been true, which it is at the start and twice more. x[5]: decay from 5 to 1 that begins at 2.5 s. x[6]: an expression with this value taken by name. x[7]: difference of two signals, 0
while it is below 1.5.</p>
<p>Two <code>AssertEquality</code> must let the run reach its end: one begins late, when the signals differ by less than its threshold, the other has a threshold just above the difference. That it does stop a
run is not tested here.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Hold_Decay;
