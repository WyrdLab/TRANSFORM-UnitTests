within TRANSFORMTest.PeriodicTable;
model Elements_AtomicWeights "Molar mass, atomic number and number of natural isotopes of elements"
  extends TRANSFORM.Icons.Example;
  package E = TRANSFORM.PeriodicTable.Elements;
  SI.MolarMass MMs[20]={E.H.MM,E.Li.MM,E.B.MM,E.C.MM,E.O.MM,E.F.MM,E.Na.MM,E.Mg.MM,E.Cl.MM,E.K.MM,E.Cr.MM,E.Fe.MM,E.Ni.MM,E.Zr.MM,E.Mo.MM,E.Xe.MM,
      E.Pb.MM,E.Th.MM,E.U.MM,E.W.MM};
  Real numbers[4]={E.Zr.Z,E.U.Z,E.Sn.isotopesNatural,E.Xe.isotopesNatural} "Atomic numbers and numbers of natural isotopes";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=24, x=cat(1, MMs, numbers))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the records of elements.</p>
<p>x[1] to x[20]: molar mass of H, Li, B, C, O, F, Na, Mg, Cl, K, Cr, Fe, Ni, Zr, Mo, Xe, Pb, Th, U and W in kg/mol. x[21], x[22]: atomic number of Zr and U.
x[23], x[24]: number of natural isotopes of Sn and Xe.</p>
<p>Status: validated (reference: NIST, Atomic Weights and Isotopic Compositions; for elements with several isotopes the mean of the isotope masses, for Th and U
the standard atomic weight).</p>
</html>"));
end Elements_AtomicWeights;
