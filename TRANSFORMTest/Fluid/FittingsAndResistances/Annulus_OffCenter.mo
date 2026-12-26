within TRANSFORMTest.Fluid.FittingsAndResistances;
model Annulus_OffCenter "Friction factors of an annulus with the inner tube off center to either side"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Annulus annulus(d0=0.012, d1=0.03, e_abs=0.007*(2*time - 1))
    "Inner tube from 7 mm on one side to 7 mm on the other" annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={annulus.ks[1],annulus.ks[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of an annulus whose inner tube lies off center: the factors depend on the distance, not on its sign. The tubes of 12 and 30 mm are apart by -7 to 7 mm.</p>
<p>x[1], x[2]: laminar and turbulent factor.</p>
<p>Status: validated (reference: Idelchik, diagram 2-7, factors 1/(1 + B*e^2) and 1 - 0.9*(1 - 2/3*e)*e^2 for the off-center tube, by hand).</p>
</html>"));
end Annulus_OffCenter;
