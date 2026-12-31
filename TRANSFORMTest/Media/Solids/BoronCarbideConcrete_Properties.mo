within TRANSFORMTest.Media.Solids;
model BoronCarbideConcrete_Properties "Boron carbide against tables of NIST-JANAF, concrete against the equations of its source"
  extends TRANSFORM.Icons.Example;
  package B4C = TRANSFORM.Media.Solids.B4C;
  package Concrete = TRANSFORM.Media.Solids.Concrete;
  package Concrete_300 = TRANSFORM.Media.Solids.Concrete(T_reference=573.15) "Enthalpy zero at 300 degC";
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature of boron carbide, 300 to 2600 K";
  SI.Temperature T_c=293.15 + 40*time/t_unit "Temperature of concrete, 20 to 940 degC";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={B4C.density(B4C.setState_T(T)),B4C.specificHeatCapacityCp(B4C.setState_T(T))*B4C.MM_const,
        B4C.specificEnthalpy(B4C.setState_T(T))*B4C.MM_const/1e3,B4C.thermalConductivity(B4C.setState_T(T)),Concrete.density(Concrete.setState_T(T_c)),
        Concrete.specificHeatCapacityCp(Concrete.setState_T(T_c)),Concrete.specificEnthalpy(Concrete.setState_T(T_c))/1e3,
        Concrete.thermalConductivity(Concrete.setState_T(T_c)),Concrete_300.specificEnthalpy(Concrete_300.setState_T(T_c))/1e3}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=23, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>B4C</code> from 300 to 2600 K and <code>Concrete</code> from 20 to 940 &deg;C.</p>
<p>x[1] to x[4]: density [kg/m3], molar heat capacity [J/(mol.K)], molar enthalpy above 298.15 K [kJ/mol] and conductivity [W/(m.K)] of boron carbide.
x[5] to x[8]: density [kg/m3], heat capacity [J/(kg.K)], enthalpy above 25 &deg;C [kJ/kg] and conductivity [W/(m.K)] of concrete. x[9]: enthalpy above 300 &deg;C [kJ/kg] of concrete with this reference temperature.</p>
<p>Status: validated (reference: NIST-JANAF table C-008 for x[2] and x[3]; NUREG/CR-6150, Volume 4, Eqs. 8-8 and 8-9, for x[4]; NUREG/CR-7031, Eqs. 2.87 and 2.118 to 2.121,
and the integral of the heat capacity by hand for x[6] to x[9]; PNNL-15870 for the densities).</p>
</html>"));
end BoronCarbideConcrete_Properties;
