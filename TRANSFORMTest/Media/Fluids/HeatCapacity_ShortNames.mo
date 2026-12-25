within TRANSFORMTest.Media.Fluids;
model HeatCapacity_ShortNames "Heat capacities of linear liquids by the short names heatCapacity_cp and heatCapacity_cv"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  package Salt = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=30e5 "Pressure";
  SI.Temperature T_Na=500 + 500*time/t_unit "Temperature of sodium";
  SI.Temperature T_Salt=1100 - 300*time/t_unit "Temperature of FLiNaK";
  Na.ThermodynamicState state_Na=Na.setState_pT(p, T_Na);
  Salt.ThermodynamicState state_Salt=Salt.setState_pT(p, T_Salt);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Na.heatCapacity_cp(state_Na)*(T_Na - 300)/1e3,Na.heatCapacity_cv(state_Na),
        Salt.heatCapacity_cp(state_Salt)*(T_Salt - 700)/1e3,Salt.heatCapacity_cv(state_Salt)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>heatCapacity_cp</code> and <code>heatCapacity_cv</code> of <code>TRANSFORM.Media.Interfaces.Fluids.PartialMedium</code>, with two media based on
<code>PartialLinearFluid</code> at 30 bar: sodium from 500 to 1000 K and FLiNaK from 1100 down to 800 K.</p>
<p>x[1]: heat capacity of sodium at constant pressure times the distance of the temperature from 300 K, in kJ/kg. x[2]: its heat capacity at constant volume. x[3]: as x[1] for FLiNaK, from 700 K.
x[4]: as x[2] for FLiNaK.</p>
<p>Status: validated (reference: <code>cp</code> of the medium and <code>cv = cp - T*beta^2/(kappa*d)</code>, by hand; the coefficients of the media are not compared with a source here).</p>
</html>"));
end HeatCapacity_ShortNames;
