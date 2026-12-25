within TRANSFORMTest.Fluid.Volumes;
model Geometry_Cylinders "Levels and wetted areas of upright drums and of a horizontal vessel with tubes"
  extends TRANSFORM.Icons.Example;
  SI.Volume V=1 + 2*time "Liquid in each vessel";
  TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes.SimpleCylinder drum(
    r_1=0.7,
    h_1=2.5,
    V_liquid=V,
    V_vapor=drum.V_total - V,
    Vfrac_liquid=V/drum.V_total) annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.SimpleCylinder drum_B(
    r_1=0.6,
    h_1=3.5,
    V_liquid=V,
    V_vapor=drum_B.V_total - V,
    Vfrac_liquid=V/drum_B.V_total) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe vessel(
    orientation="Horizontal",
    length=2,
    r_inner=0.8,
    V_liquid=V,
    level_start=0.5,
    nTubes=50,
    length_tube=2.5,
    r_tube_inner=0.01,
    th_tube=0.002) annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={drum.surfaceArea_WL,drum.level_vapor,drum_B.level,drum_B.A_surfaceWV,vessel.level,vessel.surfaceArea_WL,
        vessel.surfaceArea_VL,V*vessel.V_vapor_start,V*vessel.surfaceAreaInt_WExt})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SimpleCylinder</code> of the two packages <code>DrumTypes</code> and for <code>Cylinder_wInternalPipe</code>, a horizontal
vessel with 50 tubes. The liquid in each vessel grows from 1 to 3 m3.</p>
<p>x[1], x[2]: wetted wall and height of the vapor in a drum of 0.7 x 2.5 m (radius x height). x[3], x[4]: level and dry wall of a drum of 0.6 x 3.5 m.
x[5] to x[7]: level, wetted wall and liquid surface of the horizontal vessel. x[8]: volume of its vapor at the start level, without the tubes. x[9]: outer
area of the tubes. x[8] and x[9] are constants, times the volume of the liquid.</p>
<p>Status: validated (reference: segments of a circle, solved for the level by bisection).</p>
</html>"));
end Geometry_Cylinders;
