within TRANSFORMTest.Media.Fluids;
model LinearFluid_EntropyAndCv "Temperature from entropy and heat capacity at constant volume of PartialLinearFluid"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  package Salt = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Pressure p=50e5 "Pressure";
  SI.Temperature T=600 + 400*time "Temperature";
  SI.SpecificEntropy s_Na=Na.specificEntropy(Na.setState_pT(p, T));
  SI.SpecificEntropy s_Salt=Salt.specificEntropy(Salt.setState_pT(p, T));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={Na.T_ps(p, s_Na),s_Na,Na.specificHeatCapacityCv(Na.setState_pT(p, T)),Salt.T_ps(p, s_Salt),
      Salt.specificHeatCapacityCv(Salt.setState_pT(p, T))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>T_ps</code> and <code>specificHeatCapacityCv</code> of <code>TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid</code>, with sodium and FLiNaK
from 600 to 1000 K, on both sides of the reference temperature of 800 K, at 50 bar.</p>
<p>x[1]: temperature of sodium from the pressure and the entropy x[2]. x[3]: heat capacity at constant volume of sodium. x[4], x[5]: temperature from entropy
and heat capacity at constant volume of FLiNaK.</p>
<p>Status: validated (reference: round trip, and cv = cp - T*beta^2/(kappa*d) with the slopes of the density, by hand).</p>
</html>"));
end LinearFluid_EntropyAndCv;
