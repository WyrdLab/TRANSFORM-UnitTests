within TRANSFORMTest.Media.Fluids;
model Cryogens_Derivatives "Fluids from tables: time derivatives of states from density and temperature, integrated again"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package CO2 = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph;
  package He = TRANSFORM.Media.Fluids.Helium.Helium_ph;
  package N2 = TRANSFORM.Media.Fluids.Nitrogen.Nitrogen_ph;
  package H2 = TRANSFORM.Media.Fluids.Hydrogen.Hydrogen_ph;
  CO2.ThermodynamicState gas=CO2.setState_dT(100 + 20*time, 320 + 50*time) "Carbon dioxide gas, 50 to 70 bar";
  He.ThermodynamicState warm=He.setState_dT(10 + 5*time, 300 + 100*time) "Helium, 64 to 129 bar";
  N2.ThermodynamicState mixture=N2.setState_dT(300 + 100*time, 80 + 30*time) "Mixture of liquid and vapor of nitrogen";
  H2.SaturationProperties sat=H2.setSat_p(2e5 + 6e5*time) "Boiling line of hydrogen, 2 to 8 bar";
  Real y[8]={CO2.pressure(gas)/1e5,CO2.specificEnthalpy(gas)/1e3,He.pressure(warm)/1e5,He.specificEnthalpy(warm)/1e3,N2.pressure(mixture)/1e5,N2.specificEnthalpy(mixture)/1e3,
      1e5*H2.dBubbleDensity_dPressure(sat),1e5*H2.dDewDensity_dPressure(sat)} "Properties";
  Real x[8](each fixed=false) "Integrals of their time derivatives";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x=x) "Properties after the integration"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  x = y;
equation
  der(x) = der(y);
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Each property is differentiated by time and the derivative is integrated again. A wrong or missing derivative of a function of the medium shows as a wrong end value.</p>
<ul>
<li>x[1], x[2]: pressure in bar and enthalpy in kJ/kg of carbon dioxide gas from density and temperature.</li>
<li>x[3], x[4]: the same of helium far above its critical pressure.</li>
<li>x[5], x[6]: the same of a mixture of liquid and vapor of nitrogen.</li>
<li>x[7], x[8]: derivative of the density of boiling liquid and of saturated vapor of hydrogen by pressure, in kg/(m3.bar).</li>
</ul>
<p>Status: validated (reference: CoolProp, equations of state of Span and Wagner, Ortiz-Vega and others, Span and others, Leachman and others).</p>
</html>"));
end Cryogens_Derivatives;
