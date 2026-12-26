within TRANSFORMTest.Fluid.Volumes;
model BoilerDrum_FreeStart "Boiler drums with the default free start hold steam above the water"
  extends TRANSFORM.Icons.Example;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum saturated(
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=5, r_inner=1.1, th_wall=0.05),
    p_vapor_start=60e5,
    level_start=1.5,
    d_wall=8000,
    cp_wall=500,
    Twall_start=549,
    alpha_WL=0,
    alpha_WV=0) "Both regions at the boiling point" annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum apart(
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=4, r_inner=0.9, th_wall=0.05),
    p_vapor_start=80e5,
    T_liquid_start=540,
    T_vapor_start=620,
    level_start=2.5,
    d_wall=8000,
    cp_wall=500,
    Twall_start=560,
    alpha_WL=0,
    alpha_WV=0) "Water below and steam above the boiling point" annotation (Placement(transformation(extent={{20,-20},{60,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={saturated.m_vapor,saturated.m_liquid,saturated.medium_vapor.p/1e5,apart.m_vapor,apart.m_liquid,
        apart.medium_vapor.p/1e5}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default start (<code>DynamicFreeInitial</code>, from temperatures) of <code>TRANSFORM.Fluid.Volumes.BoilerDrum</code>, with closed
and insulated drums that stay at their start.</p>
<p>x[1] to x[3]: mass of the steam and of the water (kg) and pressure (bar) of a drum at 60 bar whose temperatures are not given: both regions are at the
boiling point. x[4] to x[6]: the same for a drum at 80 bar with water of 540 K and steam of 620 K.</p>
<p>Status: validated (reference: volumes of the two regions times the densities of steam and water, IAPWS-IF97, outside Modelica: 410.0 and 4322 kg,
128.6 and 4940 kg).</p>
</html>"));
end BoilerDrum_FreeStart;
