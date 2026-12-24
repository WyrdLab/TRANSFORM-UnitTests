within TRANSFORMTest.Utilities.Visualizers;
model PlotMap_ExampleMaps "Dots of the two example maps"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.Utilities.Visualizers;
  parameter SI.Time t_unit=1 "Unit of time";
  Visualizers.PlotMap.PlotMap_2D_Example map(x=1050*(time/t_unit)^2 - 30, y=4500 - 3000*time/t_unit) "One dot" annotation (Placement(transformation(extent={{0,20},{40,60}})));
  Visualizers.PlotMap.PlotMap_2D_2points_Example map_2(
    x=300,
    y=5400*time/t_unit,
    x_2=1200 - 900*time/t_unit,
    y_2=1050*(time/t_unit)^2 - 30) "Two dots" annotation (Placement(transformation(extent={{0,-60},{40,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={map.x_pixel,map.y_pixel,map_2.y_pixel,map_2.x_pixel_2,map_2.y_pixel_2})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>PlotMap_2D_Example</code> and <code>PlotMap_2D_2points_Example</code> of <code>TRANSFORM.Utilities.Visualizers.PlotMap</code>.</p>
<p>x[1], x[2]: position of the dot in the first map, on a scale from 0 to 100 over the image. x[3]: vertical position of the first dot in the second map. x[4], x[5]: position of its second dot.
The axes go from 0 to 1500 and from 0 to 6000 and lie between 10 and 80 in the image, in both directions.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end PlotMap_ExampleMaps;
