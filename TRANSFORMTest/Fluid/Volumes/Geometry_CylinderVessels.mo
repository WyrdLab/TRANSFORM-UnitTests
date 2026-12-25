within TRANSFORMTest.Fluid.Volumes;
model Geometry_CylinderVessels "Level and areas of closed cylinders with thick walls, upright and lying"
  extends TRANSFORM.Icons.Example;
  package Models = TRANSFORM.Fluid.ClosureRelations.Geometry.Models;
  SI.Volume V=0.5 + 2*time "Liquid in each vessel";
  Models.Volume_withLevel.Cylinder upright(
    length=3,
    r_inner=0.6,
    V_liquid=V) annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  Models.Volume_withLevel.Cylinder lying(
    orientation="Horizontal",
    length=2,
    r_inner=0.7,
    th_wall=0.05,
    V_liquid=V) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe tubes(
    length=1.5,
    r_inner=0.9,
    th_wall=0.12,
    V_liquid=V,
    level_start=0.4,
    nTubes=30,
    length_tube=2.2,
    r_tube_inner=0.015,
    th_tube=0.003) "Extends TwoVolume_withLevel.Cylinder" annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={upright.level,upright.surfaceArea_WL,lying.level,lying.surfaceArea_WL,lying.surfaceArea_VL,
        V*lying.surfaceArea_outer,V*lying.V_wall,V*tubes.surfaceArea_outer,V*tubes.surfaceAreaInt_WInt})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Cylinder</code> of <code>Volume_withLevel</code> and <code>TwoVolume_withLevel</code>, the second one through
<code>Cylinder_wInternalPipe</code>, which extends it. The liquid in each vessel grows from 0.5 to 2.5 m3.</p>
<p>x[1], x[2]: level and wetted wall of an upright vessel of 0.6 x 3 m (radius x length). x[3] to x[5]: level, wetted wall and liquid surface of a lying
one of 0.7 x 2 m. x[6], x[7]: outer surface and volume of its wall, 50 mm thick. x[8]: outer surface of an upright vessel of 0.9 x 1.5 m with a wall of
120 mm. x[9]: inner area of its 30 tubes. x[6] to x[9] are constants, times the volume of the liquid.</p>
<p>Status: validated (reference: circles and segments of a circle, solved for the level by bisection; the wall is an outer cylinder less an inner one).</p>
</html>"));
end Geometry_CylinderVessels;
