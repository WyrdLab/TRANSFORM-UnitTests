within TRANSFORMTest.Media.Fluids;
model LinearFluid_TemperatureFunctions "Temperature of linear liquids from enthalpy and from entropy"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  package Salt = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=50e5 "Pressure";
  SI.SpecificEnthalpy h_Na=600e3 + 400e3*time/t_unit "Specific enthalpy of sodium";
  SI.SpecificEntropy s_Na=-300 + 600*time/t_unit "Specific entropy of sodium";
  SI.SpecificEnthalpy h_Salt=900e3 + 500e3*time/t_unit "Specific enthalpy of FLiNaK";
  SI.SpecificEntropy s_Salt=-200 + 500*time/t_unit "Specific entropy of FLiNaK";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Na.T_ph(h_Na, p),Na.T_ps(p, s_Na),Salt.T_ph(h_Salt, p),Salt.T_ps(p, s_Salt)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>T_ph</code> and <code>T_ps</code> of <code>TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid</code> at 50 bar, with sodium and FLiNaK, on both sides
of the reference temperature.</p>
<p>x[1], x[2]: temperature of sodium from enthalpy and from entropy. x[3], x[4]: the same of FLiNaK.</p>
<p>Status: validated (reference: enthalpy and entropy of a liquid with constant heat capacity and expansion coefficient, solved for the temperature by hand).</p>
</html>"));
end LinearFluid_TemperatureFunctions;
