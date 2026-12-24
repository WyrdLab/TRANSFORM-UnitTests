within TRANSFORMTest.Utilities.Visualizers;
model Traces_Points "Points of the curves that follow a variable in the diagram"
  extends TRANSFORM.Icons.Example;
  package V = TRANSFORM.Utilities.Visualizers;
  parameter SI.Time t_ref=1 "Unit of time";
  model Graph "Graph with its points as a result"
    extends V.DynamicGraph;
    Integer n=nPoints "Number of points";
    Real points[nPoints]=y "Heights of the points";
  end Graph;
  function moment "Sum of the values times their place in the row"
    extends Modelica.Icons.Function;
    input Real u[:] "Values";
    output Real y "Sum";
  algorithm
    y := sum(i*u[i] for i in 1:size(u, 1));
  end moment;
  Graph graph(y_var=2*time/t_ref - 1, y_max=2, tau=0, dt=0.1) "Eleven points in 1 s, the first five below the scale"
    annotation (Placement(transformation(extent={{-60,40},{-32,66}})));
  Graph graph_late(y_var=time/t_ref, y_max=2, tau=0, t_start=0.3, t_end=1, dt=0.1) "Eight points from 0.3 s to 1 s"
    annotation (Placement(transformation(extent={{0,40},{28,66}})));
  V.PlotMap.PlotMap_2D_withTrace map(x=time/t_ref, y=1 - time/t_ref, x_scale={0,2}, y_scale={-1,1}, f=10) "Eleven points in 1 s"
    annotation (Placement(transformation(extent={{-80,-40},{-40,0}})));
  V.PlotMap.PlotMap_2D_2points_withTrace maps(x=time/t_ref, y=(time/t_ref)^2, x_2=1 + time/t_ref, y_2=2 - time/t_ref, x_scale={0,2}, y_scale={0,2}, plotControl="Time interval", t_start=0.3, t_end=1, dt=0.1) "Eight points from 0.3 s to 1 s"
    annotation (Placement(transformation(extent={{0,-40},{40,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={moment(graph.points),graph_late.n,moment(graph_late.points),moment(map.x_trace),moment(map.y_trace),moment(maps.x_trace),moment(maps.y_trace) + moment(maps.x_trace_2),moment(maps.y_trace_2)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1.5, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Utilities.Visualizers.DynamicGraph</code>, <code>PlotMap.PlotMap_2D_withTrace</code> and
<code>PlotMap.PlotMap_2D_2points_withTrace</code>: every point of a curve must hold the value of its own time, and the points to come the value at
the last one. Each result is the sum of the points of a curve, each times its place in the row, so a missing or a shifted point changes it.</p>
<p>x[1]: heights of a graph that begins below its scale. x[2], x[3]: number of points and heights of a graph that begins at 0.3 s. x[4], x[5]: horizontal
and vertical positions of a trace. x[6]: horizontal positions of a trace that begins at 0.3 s. x[7]: sum of its vertical and of the horizontal
positions of the second trace. x[8]: vertical positions of the second trace.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Traces_Points;
