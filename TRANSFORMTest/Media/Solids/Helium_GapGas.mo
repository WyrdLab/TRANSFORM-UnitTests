within TRANSFORMTest.Media.Solids;
model Helium_GapGas "Density, conductivity and enthalpy of helium as a solid compared with a published table"
  extends TRANSFORM.Icons.Example;
  package He = TRANSFORM.Media.Solids.Helium;
  package He_600 = TRANSFORM.Media.Solids.Helium (use_constantDensity=true, T_density=600);
  SI.Temperature T=373.15 + 1000*time;
  SI.Temperature T_all=273.15 + 1500*time "Whole range of the package";
  Real x[5]={He.density(He.setState_T(T)),He.thermalConductivity(He.setState_T(T)),He_600.density(He_600.setState_T(T)),
      He.specificEnthalpy(He.setState_T(T)),He.thermalConductivity(He.setState_T(T_all))};
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x=x)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of helium as the material of a fuel gap, at 1 bar.</p>
<p>x[1], x[2]: density and conductivity from 100 to 1100 degC. x[3]: density with use_constantDensity = true and T_density = 600 K, which must not change with temperature.
x[4]: enthalpy above 25 degC. x[5]: conductivity over the whole range of the package, 0 to 1500 degC.</p>
<p>Status: validated (reference: IAEA-THPH, Table 3.2, for x[1], x[2] and x[4]; the ideal gas for x[3]; the equation of state in CoolProp for x[5]).</p>
</html>"));
end Helium_GapGas;
