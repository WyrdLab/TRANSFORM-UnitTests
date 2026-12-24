within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_Serghides
  "Turbulent friction factor of Serghides against Colebrook"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_Turbulent_Local_Developed_Serghides;
  SI.ReynoldsNumber Re=10^(4 + 3*time) "Reynolds number from 1e4 to 1e7";
  Real f[3]={fRe2_Turbulent_Local_Developed_Serghides(Re, 0.05, roughness)/Re^2 for roughness in {0,5e-6,5e-4}}
    "Friction factor of a pipe of 50 mm with a roughness of 0, 5 and 500 micrometers";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x=f)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>fRe2_Turbulent_Local_Developed_Serghides</code>: friction factor of a pipe of 50 mm while the Reynolds number
rises from 1e4 to 1e7. x[1]: smooth pipe. x[2], x[3]: roughness of 5 and 500 micrometers.</p>
<p>Status: validated (reference: the equation of Colebrook, solved outside Modelica).</p>
</html>"));
end Friction_Serghides;
