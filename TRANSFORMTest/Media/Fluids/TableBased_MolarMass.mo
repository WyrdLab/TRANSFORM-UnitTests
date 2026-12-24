within TRANSFORMTest.Media.Fluids;
model TableBased_MolarMass "Molar mass and mass fractions of liquids defined by tables"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.Sodium_Incompressible;
  package Li = TRANSFORM.Media.Fluids.Lithium.Lithium_Incompressible;
  package Therminol = TRANSFORM.Media.Fluids.Therminol_66.TableBasedTherminol66;
  package Oil = TRANSFORM.Media.Fluids.Incompressible.EngineOilUnused;
  SI.Temperature T=500 + 100*time "Temperature of the melts and of Therminol 66";
  Na.BaseProperties na;
  Li.BaseProperties li;
  Oil.ThermodynamicState oil=Oil.setState_pT(1.5e5, 300 + 50*time);
  Real amount=2 + 3*time "Moles";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={amount*Na.molarMass(na.state),amount*Li.molarMass(li.state),
      amount*Therminol.molarMass(Therminol.setState_pT(1.5e5, T)),amount*na.MM,amount*li.R_s,
      amount*(1 + sum(Na.massFraction(na.state)) + sum(Li.massFraction(li.state)) + sum(Oil.massFraction(oil)))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  na.p = 1.5e5;
  na.T = T;
  li.p = 1.5e5;
  li.T = T;
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>molarMass</code> and <code>massFraction</code> of the liquids defined by tables, for 2 to 5 mol.</p>
<p>x[1] to x[3]: mass of sodium, lithium and Therminol 66 from <code>molarMass</code>. x[4], x[5]: mass of sodium and the molar gas constant times
moles over the molar mass of lithium, from <code>BaseProperties</code>. x[6]: moles times one plus the sum of the independent mass fractions of sodium,
lithium and engine oil, of which a single substance has none.</p>
<p>Status: validated (reference: standard atomic masses, supplier's data of Therminol 66).</p>
</html>"));
end TableBased_MolarMass;
