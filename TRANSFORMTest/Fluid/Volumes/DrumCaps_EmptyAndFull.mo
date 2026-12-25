within TRANSFORMTest.Fluid.Volumes;
model DrumCaps_EmptyAndFull "Level and areas of vessels with hemispherical caps, from empty to full"
  extends TRANSFORM.Icons.Example;
  package A = TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes;
  package B = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes;
  constant Real pi=Modelica.Constants.pi;
  final parameter SI.Volume V_T=2/3*pi*0.8^3 + pi*1.1^2*1.5 + 2/3*pi*0.9^3 "Volume of Traditional";
  final parameter SI.Volume V_I=pi*0.6^2*0.9 + pi*1.1^2*0.4 + 2/3*pi*1.3^3 "Volume of Integral";
  final parameter SI.Volume V_C=pi*0.05^2*0.1 + 2/3*pi*0.04^3 "Volume of Traditional_topcap";
  // Beyond empty and full by less than the vessels allow, as rounding can do
  Real s=(1 + 5e-7)*time "Filled fraction of the vessels with a flat bottom";
  Real s_T=-5e-7 + (1 + 1e-6)*time "Filled fraction of Traditional";
  A.Traditional traditional(r_1=0.8, r_2=1.1, h_2=1.5, r_3=0.9, V_liquid=s_T*V_T, V_vapor=(1 - s_T)*V_T, Vfrac_liquid=s_T);
  B.Traditional traditional_B(r_1=0.8, r_2=1.1, h_2=1.5, r_3=0.9, V_liquid=s_T*V_T, V_vapor=(1 - s_T)*V_T, Vfrac_liquid=s_T);
  A.Integral integral(r_1=0.6, h_1=0.9, r_2=1.1, h_2=0.4, r_3=1.3, V_liquid=s*V_I, V_vapor=(1 - s)*V_I, Vfrac_liquid=s);
  B.Integral integral_B(r_1=0.6, h_1=0.9, r_2=1.1, h_2=0.4, r_3=1.3, V_liquid=s*V_I, V_vapor=(1 - s)*V_I, Vfrac_liquid=s);
  A.Traditional_topcap topcap(r_1=0.05, h_1=0.1, r_2=0.04, V_liquid=s*V_C, V_vapor=(1 - s)*V_C, Vfrac_liquid=s);
  B.Traditional_topcap topcap_B(r_1=0.05, h_1=0.1, r_2=0.04, V_liquid=s*V_C, V_vapor=(1 - s)*V_C, Vfrac_liquid=s);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x={traditional.level,traditional_B.level,integral.level,integral_B.level,topcap.level,topcap_B.level,traditional.surfaceArea_VL + traditional_B.A_surfaceVL,integral.surfaceArea_VL + integral_B.A_surfaceVL,topcap.surfaceArea_VL + topcap_B.A_surfaceVL,traditional.surfaceArea_WL + traditional_B.A_surfaceWL,integral.surfaceArea_WL + integral_B.A_surfaceWL,topcap.surfaceArea_WL + topcap_B.A_surfaceWL})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Traditional</code>, <code>Integral</code> and <code>Traditional_topcap</code> of the two packages <code>DrumTypes</code>, filled
from empty to full in 1 s. The caps and the cylinders have different radii; the third vessel is
small, with a cap of 4 cm.</p>
<p>x[1] to x[6]: level of each shape in both packages. x[7] to x[9]: liquid surface of each shape, sum of both packages. x[10] to x[12]:
their wetted wall, sum of both packages.</p>
<p>Status: validated (reference: volume of a spherical cap, solved for the level by bisection).</p>
</html>"));
end DrumCaps_EmptyAndFull;
