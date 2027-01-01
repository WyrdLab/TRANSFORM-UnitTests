within TRANSFORMTest.Fluid.Volumes;
model Geometry_HemisphericalHeads "Level, areas and volumes of an upright cylinder with two hemispheres, from almost empty to almost full"
  extends TRANSFORM.Icons.Example;
  parameter SI.Volume V_total=4/3*Modelica.Constants.pi*0.5^3 + Modelica.Constants.pi*0.5^2*1.2 "Volume of the vessel";
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder_hemisphericalHeads vessel(
    V_liquid=V_total*(0.01 + 0.98*time/100),
    length=1.2,
    r_inner=0.5,
    th_wall=0.05,
    level_meas_min=0.2,
    level_meas_max=1.8) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={vessel.level,vessel.surfaceArea_VL,vessel.surfaceArea_WL,vessel.V,vessel.surfaceArea,vessel.V_wall,vessel.surfaceArea_outer,vessel.level_meas_percentage/100})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Validation test for <code>Volume_withLevel.Cylinder_hemisphericalHeads</code>: a vessel of 1 x 2.2 m with a wall of 5 cm is filled from 1 to 99 %.</p>
<p>x[1]: level. x[2], x[3]: surface of the liquid and wetted wall. x[4], x[5]: volume and inner surface. x[6], x[7]: volume of the wall and outer surface. x[8]: measured level between 0.2 and 1.8 m, as a share.</p>
<p>Status: validated (reference: numerical integrals over the height of the vessel, outside Modelica).</p>
</html>"));
end Geometry_HemisphericalHeads;
