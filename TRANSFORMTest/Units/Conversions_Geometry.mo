within TRANSFORMTest.Units;
model Conversions_Geometry "Lengths, areas, volumes and angles in all units, both directions"
  extends TRANSFORM.Icons.Example;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_ref=1 "Unit of time";
  Real u=2.5 + time/t_ref "Value to convert, from 2.5 to 3.5";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=30, x={
        C.Distance_m.to_m(u),C.Distance_m.from_m(u),C.Distance_m.to_cm(u),C.Distance_m.from_cm(u),
        C.Distance_m.to_mm(u),C.Distance_m.from_mm(u),C.Distance_m.to_micron(u),C.Distance_m.from_micron(u),
        C.Distance_m.to_ft(u),C.Distance_m.from_ft(u),C.Distance_m.to_in(u),C.Distance_m.from_in(u),
        C.Area_m2.to_m2(u),C.Area_m2.from_m2(u),C.Area_m2.to_barn(u),C.Area_m2.from_barn(u),
        C.Area_m2.to_ft2(u),C.Area_m2.from_ft2(u),C.Area_m2.to_in2(u),C.Area_m2.from_in2(u),
        C.Volume_m3.to_m3(u),C.Volume_m3.from_m3(u),C.Volume_m3.to_ft3(u),C.Volume_m3.from_ft3(u),
        C.Volume_m3.to_galUS(u),C.Volume_m3.from_galUS(u),
        C.Angle_rad.to_rad(u),C.Angle_rad.from_rad(u),C.Angle_rad.to_deg(u),C.Angle_rad.from_deg(u)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions of <code>TRANSFORM.Units.Conversions.Functions</code> for these quantities. Each converts the same number, so every unit gives its own line in time.</p>
<p>x[1] to x[12]: <code>Distance_m</code>. x[13] to x[20]: <code>Area_m2</code>. x[21] to x[26]: <code>Volume_m3</code>. x[27] to x[30]: <code>Angle_rad</code>. In each group the functions stand in the order of the code.</p>
<p>Status: validated (reference: calculated outside Modelica from the definitions of the units: inch 0.0254 m, foot 12 inches, US gallon 231 cubic inches, barn 1e-28 m2, half a turn 180 degrees). Limit: relative 1e-6.</p>
</html>"));
end Conversions_Geometry;
