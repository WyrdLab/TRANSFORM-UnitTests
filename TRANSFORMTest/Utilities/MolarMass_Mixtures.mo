within TRANSFORMTest.Utilities;
model MolarMass_Mixtures "Molar mass of mixtures whose mole fractions add up to one only within rounding"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  parameter String gases[7]={"H2","He","CO2","H2O","CH4","N2","O2"};
  parameter String salts[3]={"LiF","NaF","KF"};
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={TRANSFORM.PeriodicTable.CalculateMolarMass_MoleFractionBased(gases, {1/7 + (if i == 1 then 0.1*time/t_end elseif i == 3 then -0.1*time/t_end else 0) for i in 1:7}),
        TRANSFORM.PeriodicTable.CalculateMolarMass_MoleFractionBased(salts, {0.465,0.115 + 0.2*time/t_end,0.42 - 0.2*time/t_end})})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PeriodicTable.CalculateMolarMass_MoleFractionBased</code> and, with it, <code>CalculateMolarMass</code>. The run must not stop, although the
fractions, as rounded numbers, do not add up to exactly 1.</p>
<p>x[1]: seven gases in equal parts at the start, then more hydrogen and less carbon dioxide. x[2]: a salt of LiF, NaF and KF, with NaF taking the place of KF.</p>
<p>Status: validated (reference: standard atomic weights, by hand).</p>
</html>"));
end MolarMass_Mixtures;
