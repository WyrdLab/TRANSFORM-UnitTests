within TRANSFORMTest.Fluid.FittingsAndResistances;
model Tees_Coefficients
  "Loss coefficients of tees and wyes over the share of the flow in the branch"
  extends TRANSFORM.Icons.Example;
  import T = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Tees;
  parameter SI.VolumeFlowRate V=0.02 "Combined flow";
  SI.VolumeFlowRate V_branch=V*(0.1 + 0.8*time) "Flow in the branch";
  SI.VolumeFlowRate V_run=V - V_branch "Flow in the straight leg";
  parameter SI.Angle wye=Modelica.Units.Conversions.from_deg(40) "Angle of the wyes";
  parameter SI.Angle tee=Modelica.Units.Conversions.from_deg(90) "Angle of the tees";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={
        T.K_branchDiverging_Crane(0.1, 0.1, V_run, V_branch, tee),
        T.K_branchDiverging_Crane(0.1, 0.07, V_run, V_branch, wye),
        T.K_branchDiverging_Crane(0.1, 0.05, V_run, V_branch, wye),
        T.K_branchConverging_Crane(0.1, 0.09, V_run, V_branch, wye),
        T.K_branchConverging_Crane(0.1, 0.05, V_run, V_branch, tee),
        T.K_runDiverging_Crane(0.1, 0.09, V_run, V_branch, tee),
        T.K_runDiverging_Crane(0.1, 0.05, V_run, V_branch, wye),
        T.K_runConverging_Crane(0.1, 0.09, V_run, V_branch, wye),
        T.K_runConverging_Crane(0.1, 0.05, V_run, V_branch, tee)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions in <code>ClosureRelations.PressureLoss.Functions.Tees</code>: a straight pipe of 100 mm with a branch of 100, 90, 70 or
50 mm at 90 deg (tee) or 40 deg (wye). The branch takes 10 to 90 % of the combined flow.</p>
<p>x[1] to x[3]: branch, dividing flow: tee of 100 mm, wyes of 70 and 50 mm. x[4], x[5]: branch, combining flow: wye of 90 mm, tee of 50 mm. x[6], x[7]: straight
leg, dividing flow: 90 and 50 mm. x[8], x[9]: straight leg, combining flow: wye of 90 mm, tee of 50 mm.</p>
<p>For the branch of a tee in dividing flow the source gives the factors H = 0.3 and J = 0 for equal diameters only, so x[1] has equal diameters; the function
also uses them for a branch of more than two thirds of the diameter, which this test does not cover.</p>
<p>Status: validated (reference: equations and tables of Crane, Technical Paper No. 410, calculated outside Modelica).</p>
</html>"));
end Tees_Coefficients;
