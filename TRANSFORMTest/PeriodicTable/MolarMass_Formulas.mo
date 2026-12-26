within TRANSFORMTest.PeriodicTable;
model MolarMass_Formulas "Mass of substances from their formulas"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.PeriodicTable.CalculateMolarMass;
  Real n(unit="mol")=1 + 2*time/t_ref "Amount of each substance";
  parameter SI.Time t_ref=1 "Unit of time";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={n*CalculateMolarMass("O3Eu2"),n*CalculateMolarMass("Ba2ErCl7"),n*CalculateMolarMass("Li2B10O16"),n*TRANSFORM.PeriodicTable.Elements.Zn.MM,n*TRANSFORM.PeriodicTable.Elements.Pb.MM,n*CalculateMolarMass("Li2 BeF4 ")})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PeriodicTable.CalculateMolarMass</code> and the molar masses of the elements. All results are the mass of an amount that grows from 1 to 3 mol.</p>
<p>x[1], x[2]: formulas in which a number stands before an element that begins with E. x[3]: a borate with numbers of two digits; lithium and boron have the largest uncertainty of
the light elements. x[4], x[5]: zinc and lead. x[6]: a salt with spaces after its two parts.</p>
<p>Status: validated (reference: standard atomic weights of 2005, Pure and Applied Chemistry 78:2051-2066, for zinc of 2021, summed by hand).</p>
</html>"));
end MolarMass_Formulas;
