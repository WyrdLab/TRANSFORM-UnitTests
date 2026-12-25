within TRANSFORMTest.Fluid.ClosureRelations;
model Geometry_PipesAndRings "Areas and volumes of standard pipes, their wall, an annulus and a tube inside another"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  Real s=1 + 0.5*time "Factor on one size of each shape, 1 to 1.5";
  G.StandardPipe pipe(
    redeclare model NPS = TRANSFORM.Fluid.ClosureRelations.Geometry.NPS.NPS_100 (schedule=4),
    nV=3,
    nSurfaces=2,
    length=6*s,
    angle=Modelica.Units.Conversions.from_deg(20),
    height_a=1) annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  G.Pipe_Wall.StandardPipe pipe_wall(
    redeclare model NPS = TRANSFORM.Fluid.ClosureRelations.Geometry.NPS.NPS_50 (schedule=5),
    nV=2,
    nR=3,
    length=4*s) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  G.StraightAnnulus annulus(
    nV=4,
    r_inner=0.02*s,
    r_outer=0.05,
    length=2) annotation (Placement(transformation(extent={{0,20},{20,40}})));
  G.HeatExchanger.ConcentricTubeHX tubes(
    nV=5,
    nR=2,
    D_o_shell=0.06,
    dimension_tube=0.02*s,
    th_wall=0.003,
    length_tube=7) annotation (Placement(transformation(extent={{40,20},{60,40}})));
  SI.Volume V_wall=sum(Modelica.Constants.pi*((pipe_wall.r_inner + sum(pipe_wall.drs[1:i, j]))^2 - (pipe_wall.r_inner + sum(pipe_wall.drs[1:i - 1, j]))^2)*pipe_wall.dzs[i, j]
        for i in 1:3, j in 1:2) "Volume of the six rings of the wall";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={pipe.V_total,pipe.surfaceAreas[2, 1],pipe.height_b,V_wall,annulus.dimensions[3],annulus.surfaceAreas[2, 1],
        tubes.dimensions_shell[2],tubes.crossAreas_shell[4],tubes.surfaceAreas_shell[3, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>StandardPipe</code>, <code>Pipe_Wall.StandardPipe</code>, <code>StraightAnnulus</code> and
<code>HeatExchanger.ConcentricTubeHX</code> of <code>TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D</code>. One size of each
shape grows by half during the run.</p>
<p>x[1] to x[3]: volume, wall area of one of three volumes and height of the outlet of a pipe of 4 in, schedule 40, that rises at 20 deg. x[4]: volume of the wall
of a pipe of 2 in, schedule 80, in three rings and two lengths. x[5], x[6]: hydraulic diameter and wall area of one of four volumes of an annulus.
x[7] to x[9]: hydraulic diameter, flow area and tube area of one of five volumes of the ring between two tubes.</p>
<p>Status: validated (reference: pipe sizes of ASME B36.10M, areas and perimeters of circles, by hand).</p>
</html>"));
end Geometry_PipesAndRings;
