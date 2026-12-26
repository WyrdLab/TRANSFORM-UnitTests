within TRANSFORMTest.Fluid.Volumes;
model Geometry_Nodes "Areas, volumes and heights of flow paths divided into nodes"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Flow;
  import V = TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models.Volume;
  Real s=1 + 0.5*time "Factor on one size of the shapes in Flow, 1 to 1.5";
  F.Generic flow_nodes(
    nNodes=2,
    lengths={1,3},
    use_Dimensions=false,
    crossAreas={1e-3,2e-3,4e-3},
    perimeters={0.1,0.2,0.5*s},
    dheights={0.5,-2*s},
    height_a=3) annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  F.StraightPipe flow_pipe(
    nNodes=4,
    length=5,
    dimension=0.03*s,
    dheight=2*s,
    height_a=1) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  V.Generic volume_nodes(
    nParallel=3,
    nNodes=2,
    lengths={1,3},
    dimensions={0.02,0.05},
    dheights={-0.4,1.4},
    height_a=2) annotation (Placement(transformation(extent={{0,20},{20,40}})));
  V.StraightPipe volume_pipe(
    nParallel=7,
    nNodes=4,
    length=5,
    use_Dimension=false,
    crossArea=2e-3,
    perimeter=0.4,
    dheight=-3,
    height_a=2) annotation (Placement(transformation(extent={{40,20},{60,40}})));
  V.PlateHX plates(
    nParallel=6,
    nNodes=5,
    H=0.004,
    W=0.3,
    L=0.8,
    nAreas_NoHT=2) annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  V.ShellSide_STHX shell(
    nNodes=2,
    length_shell=2,
    isAnnulus=true,
    crossAreaEmpty_shell=0.1*Modelica.Constants.pi,
    perimeterEmpty_shell=Modelica.Constants.pi,
    nTubes=30,
    length_tube=3,
    D_o_tube=0.025) annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={flow_nodes.dimensions[3],flow_nodes.height_b,flow_pipe.crossAreas[2],flow_pipe.height_b,
        s*volume_nodes.Volume_total,s*volume_nodes.surfaceArea_total,s*volume_pipe.dimensions[3],s*plates.dimensions[4],s*plates.surfaceArea_total,
        s*shell.D_o_shell,s*shell.dimension})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the shapes in <code>TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.Models</code>: <code>Flow.Generic</code>,
<code>Flow.StraightPipe</code>, <code>Volume.Generic</code>, <code>Volume.StraightPipe</code>, <code>Volume.PlateHX</code> and
<code>Volume.ShellSide_STHX</code>.</p>
<p>x[1], x[2]: hydraulic diameter at the end of a path of two nodes and height of its outlet; one perimeter and one height grow by half. x[3], x[4]: flow
area and height of the outlet of a pipe whose diameter and rise grow by half. x[5], x[6]: volume and wall area of three parallel paths of two unequal
nodes. x[7]: hydraulic diameter of a pipe given by its area and perimeter. x[8], x[9]: hydraulic diameter and heated area of six gaps between plates of
0.3 x 0.8 m, 4 mm apart, with the two outer faces not heated. x[10]: outer diameter of a ring-shaped shell of 0.7 and 0.3 m, given by
area and perimeter. x[11]: its hydraulic diameter with 30 tubes of 25 mm, 3 m long in a shell of 2 m. x[5] to x[11] are constants, times a factor that grows by half.</p>
<p>Status: validated (reference: areas and perimeters of circles and rectangles, by hand).</p>
</html>"));
end Geometry_Nodes;
