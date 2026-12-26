within TRANSFORMTest.Fluid.FittingsAndResistances;
model PipeSections_Factors
  "Annulus with a thin inner tube, triangle, circle sector, trapezoid without given angles, and nominal pipe sizes"
  extends TRANSFORM.Icons.Example;
  import P = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
  import N = TRANSFORM.Fluid.ClosureRelations.Geometry.NPS;
  P.Annulus annulus(d1=0.05, d0=0.05*10^(-3 + 2.9*time)) "Diameter ratio from 0.001 to 0.79";
  P.Triangle triangle(h=0.01, beta=Modelica.Units.Conversions.from_deg(60 + 30*time)) "Half-angle from 60 to 90 deg";
  P.CircleSector sector(r0=0.03, theta=2*Modelica.Units.Conversions.from_deg(60 + 30*time)) "The same";
  P.Trapezoid symmetric(a1=0.03, a2=0.012 + 0.03*time, h=0.02) "The longer side changes places";
  P.Trapezoid oneAngle(a1=0.01, a2=0.05, h=0.02, theta1=Modelica.Units.Conversions.from_deg(90 - 30*time)) "One side turns from 90 to 60 deg";
  N.NPS_200 nps8(schedule=4) "NPS 8, schedule 30";
  N.NPS_300 nps12(schedule=6) "NPS 12, schedule 40";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={annulus.ks[1],triangle.ks[2],sector.ks[2],symmetric.perimeter,oneAngle.dimension,nps8.dimension + nps12.dimension*time})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of cross sections of pipes.</p>
<p>x[1]: laminar friction factor of an annulus over that of a round pipe, for a diameter ratio from 0.001 to 0.79. x[2], x[3]: turbulent factor of a triangle and of a circle sector with a half-angle from 60 to 90 deg.
x[4]: perimeter of a trapezoid with two equal slopes, 30 mm and 12 to 42 mm wide, 20 mm high. x[5]: hydraulic diameter of a trapezoid of 10 and 50 mm width and 20 mm height with one side at 90 to 60 deg.
x[6]: inside diameter of NPS 8, schedule 30, plus time times that of NPS 12, schedule 40.</p>
<p>Status: x[1], x[4], x[5] validated (reference: exact solution of the laminar flow between tubes, Shah and London, and the sides of the section, by hand); x[6] validated (reference: ASME B36.10M, 0.277 and 0.406 in); x[2], x[3] validated (reference: rising curve of Idelchik, diagram 2-8, read at 80 deg).</p>
</html>"));
end PipeSections_Factors;
