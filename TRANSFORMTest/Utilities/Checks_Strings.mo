within TRANSFORMTest.Utilities;
model Checks_Strings "A check of two signals that must not stop the run, and joined strings"
  extends TRANSFORM.Icons.Example;
  import Modelica.Utilities.Strings;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter String parts[3]={"p","T","m_flow"} "Strings to join";
  final parameter String joined[4]={TRANSFORM.Utilities.Strings.concatenate(parts, ", ", i) for i in 0:3} "The four choices of the outer delimiter";
  final parameter String expected[4]={"p, T, m_flow",", p, T, m_flow","p, T, m_flow, ",", p, T, m_flow, "};
  Modelica.Blocks.Sources.RealExpression u1(y=2*time/t_ref) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  Modelica.Blocks.Sources.RealExpression u2(y=1 + time/t_ref) annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Utilities.Diagnostics.AssertInequality late(startTime=1.2) "Wrong before the check begins"
    annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Utilities.Diagnostics.AssertInequality tolerant(threshold=1.1) "Wrong by less than the threshold"
    annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={u1.y - u2.y,sum(if Strings.isEqual(joined[i], expected[i]) then 1 else 0 for i in 1:4),Strings.length(joined[4]),if Strings.isEqual(TRANSFORM.Utilities.Strings.concatenate({"only"}, "-"), "only") then 1 else 0})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(u1.y, late.u1) annotation (Line(points={{-39,30},{-20,30},{-20,36},{-2,36}}, color={0,0,127}));
  connect(u2.y, late.u2) annotation (Line(points={{-39,-10},{-20,-10},{-20,24},{-2,24}}, color={0,0,127}));
  connect(u1.y, tolerant.u1) annotation (Line(points={{-39,30},{-30,30},{-30,-4},{-2,-4}}, color={0,0,127}));
  connect(u2.y, tolerant.u2) annotation (Line(points={{-39,-10},{-20,-10},{-20,-16},{-2,-16}}, color={0,0,127}));
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Utilities.Diagnostics.AssertInequality</code> and <code>Utilities.Strings.concatenate</code>. The first signal is smaller than
the second until 1 s, by 1 at the start. One check begins at 1.2 s, the other allows 1.1, so neither may stop the run. That a check does stop a run is not tested here.</p>
<p>x[1]: difference of the signals; the run must reach 2 s. x[2]: how many of the four choices of <code>delimeterBound</code> give the expected string.
x[3]: length of the string with a delimiter on both sides. x[4]: 1 if a single string comes back unchanged.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Checks_Strings;
