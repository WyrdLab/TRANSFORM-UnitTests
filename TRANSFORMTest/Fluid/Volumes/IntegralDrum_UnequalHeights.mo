within TRANSFORMTest.Fluid.Volumes;
model IntegralDrum_UnequalHeights
  "Integral drum whose bottom cylinder is not as high as it is wide: interface and wetted-wall area in the spherical cap"
  extends TRANSFORM.Icons.Example;
  // The IRIS pressurizer's drum (r_1 = 1.596 m, h_1 = 1.109 m), filled from 5 % to 95 % in 1 s, in both
  // copies of the class. Above the two cylinders the liquid surface is z = level - h_1 - h_2 into a half
  // sphere of radius r_3: its area is pi*(r_3^2 - z^2), the wetted cap wall 2*pi*r_3*z and the filled cap
  // volume pi*(r_3^2*z - z^3/3), which checks the level itself. A slip that
  // used r_1 where h_1 is meant moved the areas by up to 6.8 and 9.5 m2 here, and the example with
  // r_1 = h_1 could not see it (I096).
  parameter SI.Length r_1 = 1.596;
  parameter SI.Length r_2 = 3.105;
  parameter SI.Length r_3 = 3.105;
  parameter SI.Height h_1 = 1.109;
  parameter SI.Height h_2 = 0.19;
  constant Real pi = Modelica.Constants.pi;
  final parameter SI.Volume V = pi*r_1^2*h_1 + pi*r_2^2*h_2 + 2/3*pi*r_3^3;
  final parameter SI.Area A_2w = 2*pi*r_2*h_2;
  final parameter SI.Volume V_1 = pi*r_1^2*h_1;
  final parameter SI.Volume V_2 = pi*r_2^2*h_2;
  Real f = 0.05 + 0.9*time "Filled fraction";

  TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.Integral drumB(
    Vfrac_liquid=f, V_liquid=V*f, V_vapor=V*(1 - f),
    r_1=r_1, h_1=h_1, r_2=r_2, h_2=h_2, r_3=r_3);
  TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes.Integral drumC(
    Vfrac_liquid=f, V_liquid=V*f, V_vapor=V*(1 - f),
    r_1=r_1, h_1=h_1, r_2=r_2, h_2=h_2, r_3=r_3);

  Real zB = max(drumB.level - h_1 - h_2, 0) "Liquid height in the cap, 0 below it";
  Real zC = max(drumC.level - h_1 - h_2, 0);
  Boolean inCapB = drumB.level > h_1 + h_2 + 1e-9;
  Boolean inCapC = drumC.level > h_1 + h_2 + 1e-9;
  Real gapVL_B = if inCapB then drumB.A_surfaceVL - pi*(r_3^2 - zB^2) else 0 "Interface area minus sphere geometry";
  Real gapWL_B = if inCapB then drumB.A_surfaceWL - (A_2w + 2*pi*r_3*zB) else 0 "Wetted wall minus sphere geometry";
  Real gapVL_C = if inCapC then drumC.surfaceArea_VL - pi*(r_3^2 - zC^2) else 0;
  Real gapWL_C = if inCapC then drumC.surfaceArea_WL - (A_2w + 2*pi*r_3*zC) else 0;
  Real gapV_B = if inCapB then pi*(r_3^2*zB - zB^3/3) - (V*f - V_1 - V_2) else 0
    "Cap volume at this level minus the volume filled above the cylinders: checks the level";
  Real gapV_C = if inCapC then pi*(r_3^2*zC - zC^3/3) - (V*f - V_1 - V_2) else 0;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={drumB.A_surfaceVL,
    drumB.A_surfaceWL, drumC.surfaceArea_VL, drumC.surfaceArea_WL, gapVL_B, gapWL_B, gapVL_C,
    gapWL_C, gapV_B, gapV_C})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, __Dymola_NumberOfIntervals=200, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for the <code>Integral</code> drum geometries with an unequal bottom radius and height.</p>
</html>"));
end IntegralDrum_UnequalHeights;
