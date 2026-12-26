within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Nusselt_PipesAndDuctsLimits "Nusselt numbers of flow against the design direction, of ducts given by the longer side and of very rough pipes"
  extends TRANSFORM.Icons.Example;
  package F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
  SI.ReynoldsNumber Re_laminar=-(200 + 1800*time) "Backward";
  SI.ReynoldsNumber Re=-(2000 + 18000*time) "Backward, laminar to turbulent";
  Real AR=1.25 + 6.75*time "Longer over shorter side";
  SI.PrandtlNumber Pr=0.1 + 0.9*time "Gas mixtures to steam";
  SI.NusseltNumber Nu_T=F.Nu_Laminar_Local_Developed_Circular(Re_laminar, 5, 0.6, 0.02);
  SI.NusseltNumber Nu_H=F.Nu_Laminar_Local_Developed_Circular(Re_laminar, 7, 0.9, 0.02, constantTwall=false);
  SI.NusseltNumber Nu_overall=F.Nu_Overall_Local_Developed_Circular(Re, 5, 0.6, 0.02);
  SI.NusseltNumber Nu_duct_T=F.Nu_Laminar_Local_Developed_Rectangular(AR);
  SI.NusseltNumber Nu_duct_H=F.Nu_Laminar_Local_Developed_Rectangular(AR, constantTwall=false);
  SI.NusseltNumber Nu_rough=F.Nu_Turbulent_Local_Developed(4000, Pr, 0.2, 0.02, 0.0012);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Nu_T,Nu_H,Nu_overall,Nu_duct_T,Nu_duct_H,Nu_rough})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for Nusselt numbers at the limits of their inputs.</p>
<p>x[1], x[2]: laminar flow in a pipe with a negative Reynolds number, at constant wall temperature and constant heat flux. x[3]: the same through the transition.
x[4], x[5]: rectangular duct with the ratio of the longer to the shorter side. x[6]: very rough pipe for a Prandtl number that rises from 0.1, below the range of the
equation, to 1.</p>
<p>Status: validated (reference: the published equations, calculated outside Modelica with the size of the Reynolds number, and for the duct the printed table for sides
of 2, 3, 4 and 8 to 1, 5.60 and 6.49 at 8 to 1; the transition of x[3] and x[6] below a Prandtl number of 0.5 are regression-locked only).</p>
</html>"));
end Nusselt_PipesAndDuctsLimits;
