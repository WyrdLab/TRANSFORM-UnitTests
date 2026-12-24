within TRANSFORMTest.Fluid.Volumes;
model DrumCaps_EmptyAndFull "Level and areas of vessels with hemispherical caps, from empty to full"
  extends TRANSFORM.Icons.Example;
  package A = TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes;
  package B = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes;
  constant Real pi=Modelica.Constants.pi;
  final parameter SI.Volume V_T=2/3*pi*0.8^3 + pi*1.1^2*1.5 + 2/3*pi*1.1^3 "Volume of Traditional";
  final parameter SI.Volume V_I=pi*0.6^2*0.9 + pi*1.1^2*0.4 + 2/3*pi*1.1^3 "Volume of Integral";
  final parameter SI.Volume V_C=pi*0.04^2*0.1 + 2/3*pi*0.04^3 "Volume of Traditional_topcap";
  Real s=time "Filled fraction";
  A.Traditional traditional(r_1=0.8, r_2=1.1, h_2=1.5, r_3=1.1, V_liquid=s*V_T, V_vapor=(1 - s)*V_T, Vfrac_liquid=s);
  B.Traditional traditional_B(r_1=0.8, r_2=1.1, h_2=1.5, r_3=1.1, V_liquid=s*V_T, V_vapor=(1 - s)*V_T, Vfrac_liquid=s);
  A.Integral integral(r_1=0.6, h_1=0.9, r_2=1.1, h_2=0.4, r_3=1.1, V_liquid=s*V_I, V_vapor=(1 - s)*V_I, Vfrac_liquid=s);
  B.Integral integral_B(r_1=0.6, h_1=0.9, r_2=1.1, h_2=0.4, r_3=1.1, V_liquid=s*V_I, V_vapor=(1 - s)*V_I, Vfrac_liquid=s);
  A.Traditional_topcap topcap(r_1=0.04, h_1=0.1, r_2=0.04, V_liquid=s*V_C, V_vapor=(1 - s)*V_C, Vfrac_liquid=s);
  B.Traditional_topcap topcap_B(r_1=0.04, h_1=0.1, r_2=0.04, V_liquid=s*V_C, V_vapor=(1 - s)*V_C, Vfrac_liquid=s);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={traditional.level,traditional_B.level,integral.level,integral_B.level,topcap.level,topcap_B.level,traditional.surfaceArea_VL,traditional_B.A_surfaceWL})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Traditional</code>, <code>Integral</code> and <code>Traditional_topcap</code> of the two packages <code>DrumTypes</code>, filled
from empty to full in 1 s. The third vessel is small, with a radius of 4 cm.</p>
<p>x[1] to x[6]: level of each shape in both packages. x[7]: liquid surface of <code>Traditional</code>. x[8]: its wetted wall.</p>
<p>Status: validated (reference: volume of a spherical cap, solved for the level by bisection).</p>
</html>"));
end DrumCaps_EmptyAndFull;
