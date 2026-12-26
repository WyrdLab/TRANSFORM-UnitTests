within TRANSFORMTest.Fluid.Volumes;
model Vessels_AreasAndLevels "Average cross sections of vessels with caps, and measured levels with a zero off the middle"
  extends TRANSFORM.Icons.Example;
  package Drums = TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes;
  constant Real pi=Modelica.Constants.pi;
  Real s=0.05 + 0.9*time "Filled fraction";
  final parameter SI.Volume V_T=2/3*pi*0.8^3 + pi*1.1^2*1.5 + 2/3*pi*0.9^3 "Volume of Traditional";
  final parameter SI.Volume V_I=pi*0.6^2*0.9 + pi*1.1^2*0.4 + 2/3*pi*1.3^3 "Volume of Integral";
  final parameter SI.Volume V_C=pi*0.5^2*1 + 2/3*pi*0.4^3 "Volume of Traditional_topcap";
  Drums.Traditional traditional(r_1=0.8, r_2=1.1, h_2=1.5, r_3=0.9, V_liquid=s*V_T, V_vapor=(1 - s)*V_T, Vfrac_liquid=s);
  Drums.Integral integral(r_1=0.6, h_1=0.9, r_2=1.1, h_2=0.4, r_3=1.3, V_liquid=s*V_I, V_vapor=(1 - s)*V_I, Vfrac_liquid=s);
  Drums.Traditional_topcap topcap(r_1=0.5, h_1=1, r_2=0.4, V_liquid=s*V_C, V_vapor=(1 - s)*V_C, Vfrac_liquid=s);
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder standing(
    length=4,
    r_inner=0.7,
    level_0=1,
    V_liquid=s*pi*0.7^2*4) "Zero at a quarter of the height";
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder lying(
    orientation="Horizontal",
    length=3,
    r_inner=1.2,
    level_0=0.5,
    level_meas_min=-0.2,
    V_liquid=s*pi*1.2^2*3) "Display from 0.3 m to the top";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={traditional.crossArea_liquid,traditional.crossArea_vapor,integral.crossArea_liquid,
        topcap.crossArea_vapor,standing.level_meas_percentage,lying.level_meas_percentage})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for vessels that fill from 5 to 95 %.</p>
<p>x[1] to x[4]: average cross section of the liquid and of the vapor in <code>Traditional</code>, of the liquid in <code>Integral</code> and of the vapor
in <code>Traditional_topcap</code>. x[5]: <code>level_meas_percentage</code> of a standing cylinder whose zero is at a quarter of its height: the filled
fraction. x[6]: that of a lying cylinder whose lower limit is above the bottom: negative below it, 100 in a full vessel.</p>
<p>Status: validated (reference: volume over height with the cap solved by bisection, and the segment of a circle, outside Modelica).</p>
</html>"));
end Vessels_AreasAndLevels;
