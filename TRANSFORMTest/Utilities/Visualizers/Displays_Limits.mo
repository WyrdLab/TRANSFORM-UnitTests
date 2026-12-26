within TRANSFORMTest.Utilities.Visualizers;
model Displays_Limits "Displays with values and scales at their limits"
  extends TRANSFORM.Icons.Example;
  package V = TRANSFORM.Utilities.Visualizers;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  V.PlotMap.PlotMap_2D_2points map(
    log_scale={true,true},
    x_scale={0,49},
    y_scale={0.5,200},
    x=3 - 6*s,
    y=max(0, 2 - 4*s),
    x_scale_2={1,9},
    y_scale_2={2,20},
    x_2=3,
    y_2=8 - 10*s) "Values that fall to zero and below on logarithmic axes" annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
  V.IconColorMap color_down(
    showColors=true,
    val=250 + 200*s,
    val_min=400,
    val_max=300,
    n_colors=6,
    redeclare function colorMap = Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps.gray) "Scale upside down" annotation (Placement(transformation(extent={{0,40},{20,60}})));
  V.IconColorMap color_equal(
    val=2*s,
    val_min=1,
    val_max=1,
    n_colors=6,
    redeclare function colorMap = Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps.gray) "Scale with equal ends" annotation (Placement(transformation(extent={{40,40},{60,60}})));
  constant String names[4]=TRANSFORM.Utilities.Strings.fillNumString(4, "Pre Group", iStart=8) "Names with numbers";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={map.y_scaled,map.x_scaled,map.y_scaled_2,color_down.dynColor[1],color_equal.dynColor[2] + s,Modelica.Utilities.Strings.length(names[1]) + s,Modelica.Utilities.Strings.find(names[4], "PreGroup_11") + s})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PlotMap_2D_2points</code>, <code>IconColorMap</code> with <code>scalarToColor</code> and <code>Strings.fillNumString</code>.</p>
<p>x[1]: position on a logarithmic y-axis of a value that reaches 0 at half time and stays there. x[2]: position on a logarithmic x-axis from 0 of a value that falls below -1.
x[3]: as x[1], for the second dot. Far beyond the end of an axis the position stays at the value for the smallest number that is told from zero.</p>
<p>x[4]: a gray of six steps on a scale whose first value is the larger one. x[5]: a color whose scale has equal ends, 0, plus the time. x[6]: length of the name &quot;PreGroup_8&quot;, plus the time.
x[7]: place of &quot;PreGroup_11&quot; in the fourth name, plus the time.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Displays_Limits;
