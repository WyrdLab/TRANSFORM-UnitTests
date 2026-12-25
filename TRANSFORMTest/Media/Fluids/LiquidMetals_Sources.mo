within TRANSFORMTest.Media.Fluids;
model LiquidMetals_Sources "Properties of liquid lithium and the constants of sodium against their sources"
  extends TRANSFORM.Icons.Example;
  import Li = TRANSFORM.Media.Fluids.Lithium;
  import Na = TRANSFORM.Media.Fluids.Sodium;
  package Medium = Li.ConstantPropertyLiquidLithium;
  SI.Temperature T=523 + 200*time "Temperature of lithium";
  Medium.ThermodynamicState state=Medium.setState_pT(1e5, T);
  Real Z_Li=Li.lithiumConstants[1].criticalPressure*Li.lithiumConstants[1].criticalMolarVolume/(Modelica.Constants.R*Li.lithiumConstants[1].criticalTemperature) "Critical compressibility factor";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=14, x={Li.Utilities.d_T(T),Li.Utilities.cp_T(T),Li.Utilities.eta_T(T),Li.Utilities.lambda_T(T),Medium.velocityOfSound(state),Medium.molarMass(state),
      Z_Li,Na.sodiumConstants[1].triplePointPressure,Na.sodiumConstants[1].molarMass/Na.sodiumConstants[1].criticalMolarVolume,
      Li.lithiumConstants[1].molarMass,Li.lithiumConstants[1].triplePointPressure,Na.sodiumConstants[1].triplePointTemperature,Na.sodiumConstants[1].criticalTemperature,
      Na.sodiumConstants[1].criticalPressure})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the data of lithium and for the constants of sodium.</p>
<p>x[1] to x[4]: density, heat capacity, viscosity and conductivity from <code>Lithium.Utilities</code>, from 523 to 723 K. x[5], x[6]: velocity of sound and
molar mass of <code>ConstantPropertyLiquidLithium</code>. x[7]: critical compressibility factor from <code>lithiumConstants</code>. x[8], x[9]: triple point
pressure and critical density from <code>sodiumConstants</code>. x[10], x[11]: molar mass and triple point pressure from <code>lithiumConstants</code>.
x[12] to x[14]: triple point temperature, critical temperature and critical pressure from <code>sodiumConstants</code>.</p>
<p>Status: validated (reference: IAEA-THPH, Tables 3.10 and 3.13, for lithium, arXiv:1801.04879 for its velocity of sound, Fink and Leibowitz, ANL/RE-95/2,
for sodium).</p>
</html>"));
end LiquidMetals_Sources;
