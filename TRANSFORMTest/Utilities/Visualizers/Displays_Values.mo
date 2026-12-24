within TRANSFORMTest.Utilities.Visualizers;
model Displays_Values "Values that the bars, curves, numbers, colors and plot maps show"
  extends TRANSFORM.Icons.Example;
  package V = TRANSFORM.Utilities.Visualizers;
  parameter SI.Time t_ref=1 "Unit of time";
  Modelica.Blocks.Sources.RealExpression s(y=time/t_ref) "Input, from 0 to 1" annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  V.Outputs.Bar bar(min=-5, max=15) "Value from the connector" annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  V.Outputs.Bar bar_input(min=5, max=1, hideConnector=true, input_Value=2 + s.y) "Value from the input, upside down" annotation (Placement(transformation(extent={{-20,60},{0,80}})));
  V.displayReal display(use_port=true, precision=2) "Number from the connector" annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  V.displayReal display_val(val=3*s.y - 1, unitLabel="kg") "Number from the input" annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  V.Outputs.SpatialPlot curve(x={0,2,3}, y={1,4*s.y,2}, minX=-1, maxX=4, minY=-2, maxY=6) "One curve" annotation (Placement(transformation(extent={{-60,-40},{-20,0}})));
  V.Outputs.SpatialPlot2 curves(x1={0,1}, y1={0,s.y}, x2={0,20,50}, y2={300,350 + 20*s.y,400}, maxX2=50, minY2=300, maxY2=400) "Two curves with their own axes"
    annotation (Placement(transformation(extent={{0,-40},{40,0}})));
  V.IconColorMap_1D colors(
    n=2,
    showColors=true,
    val={97*s.y + 1.5,600},
    val_min=0,
    val_max=100,
    n_colors=6,
    redeclare function colorMap = Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps.gray) "Shades of gray" annotation (Placement(transformation(extent={{60,20},{80,40}})));
  V.PlotMap.PlotMap_2D_2points map(
    x_scale={0,1500},
    y_scale={0,6000},
    lowerLeft={10,15},
    upperRight={80,95},
    x=1500*s.y,
    y=3000,
    x_scale_2={100,300},
    y_scale_2={-1,1},
    x_2=250,
    y_2=s.y - 0.5) "Two dots with their own axes" annotation (Placement(transformation(extent={{-60,-100},{-20,-60}})));
  V.Outputs.Bar bar_outside(hideConnector=true, input_Value=4*s.y - 1.5) "Value below and above the scale" annotation (Placement(transformation(extent={{20,60},{40,80}})));
  V.Outputs.Bar bar_equal(min=2, max=2, hideConnector=true, input_Value=s.y) "Scale with equal ends" annotation (Placement(transformation(extent={{50,60},{70,80}})));
  V.Outputs.SpatialPlot curve_equal(x={1,2}, y={s.y,3}, minX=2, maxX=2, minY=3, maxY=1) "Horizontal axis with equal ends, vertical axis upside down"
    annotation (Placement(transformation(extent={{0,-100},{40,-60}})));
  V.Outputs.SpatialPlot curve_onePoint(x={3}, y={8*s.y}, minX=1, maxX=5, minY=10, maxY=0) "One point, vertical axis upside down"
    annotation (Placement(transformation(extent={{60,-100},{100,-60}})));
  V.Outputs.SpatialPlot2 curves_sameAxes(x1={0,4,8}, y1={10,20,30}, x2={8,2}, y2={15 + 10*s.y,20}, maxX1=8, minY1=10, maxY1=30) "Second curve on the axes of the first"
    annotation (Placement(transformation(extent={{60,-40},{100,0}})));
  V.Inputs.NumericInputIO field(max=5, Value=2.5) "Number that is not changed during the run" annotation (Placement(transformation(extent={{20,20},{40,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=17, x={bar.unScaled,bar_input.unScaled,display.y,display_val.y,curve.PolyLine1.points[2, 2],curves.PolyLine2.points[2, 1] + curves.PolyLine2.points[2, 2],colors.dynColor[1, 2] + colors.dynColor[2, 1],map.x_pixel,map.x_pixel_2 + map.y_pixel_2,bar_outside.unScaled,
      bar_equal.unScaled + curve_equal.PolyLine1.points[1, 1] + curve_equal.PolyLine1.points[1, 2],curve_onePoint.PolyLine1.points[1, 1] + curve_onePoint.PolyLine1.points[1, 2],
      curves_sameAxes.PolyLine2.points[1, 2] + curves_sameAxes.PolyLine2.points[2, 1],field.Value*s.y,
      curve.curve[2, 1] + curve.curve[2, 2],curves.curve2[2, 1] + curves.curve2[2, 2],bar.unScaled + bar.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(s.y, bar.Value) annotation (Line(points={{-79,0},{-70,0},{-70,70},{-61,70}}, color={0,0,127}));
  connect(s.y, display.u) annotation (Line(points={{-79,0},{-70,0},{-70,30},{-61.5,30}}, color={0,0,127}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the values that classes of <code>Utilities.Visualizers</code> calculate for the diagram: <code>Outputs.Bar</code>,
<code>displayReal</code>, <code>Outputs.SpatialPlot</code> and <code>SpatialPlot2</code> with <code>PolyLine</code>, <code>IconColorMap_1D</code>,
<code>PlotMap.PlotMap_2D_2points</code> and <code>Inputs.NumericInputIO</code>. How they look on the screen is not tested.</p>
<p>x[1]: filled part of a bar with a connector. x[2]: of a bar with an input, whose upper end is the smaller value. x[3], x[4]: the numbers of two displays.
x[5]: height of the middle point of a curve. x[6]: sum of both positions of the middle point of a second curve with its own axes. x[7]: sum of a gray that
follows the input in six steps and one above the range. x[8]: horizontal position of the first dot. x[9]: sum of both positions of the second dot.</p>
<p>x[10]: a bar whose value begins below its scale and ends above it. x[11]: a bar and the horizontal position of a point whose scales have equal ends, which count as 0, plus the
height of that point on an axis that is upside down and is left at its high end. x[12]: sum of both positions of a single point, also upside down. x[13]: height of one point and
horizontal position of the other of a second curve that takes the axes of the first. x[14]: the number of a field times the input.</p>
<p>x[15], x[16]: sums of both positions of the points of x[5] and x[6] in the coordinates of the icon, from which the curves are drawn. x[17]: filled part of the bar of x[1] plus
the number it shows.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Displays_Values;
