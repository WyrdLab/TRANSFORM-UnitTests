within TRANSFORMTest.Media.Fluids;
model Water_Derivatives "Water from tables: time derivatives, integrated again"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  SI.AbsolutePressure p=150e5 + 100e5*time "Pressure of the state, 150 to 250 bar";
  SI.SpecificEnthalpy h=2700e3 + 500e3*time "Specific enthalpy of the state";
  Medium.ThermodynamicState state=Medium.setState_ph(p, h) "Steam, then above the critical pressure";
  Medium.ThermodynamicState mixture=Medium.setState_dT(100 + 100*time, 450 + 100*time) "Mixture of liquid and vapor";
  Medium.SaturationProperties sat=Medium.setSat_p(0.05e5 + 50e5*time) "Boiling line, 0.05 to 50 bar";
  Real y[8]={Medium.temperature(state),Medium.specificEntropy(state),1e-3*Medium.specificEnthalpy(Medium.setState_pT(150e5, 290 + 320*time)),
      Medium.pressure(mixture)/1e5,1e-3*Medium.specificEnthalpy(mixture),Medium.dewDensity(sat),1e6*Medium.dynamicViscosity(state),1e3*Medium.thermalConductivity(state)}
    "Properties";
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
<li>x[1], x[2]: temperature and entropy from pressure and enthalpy, from steam at 150 bar to 250 bar.</li>
<li>x[3]: enthalpy of liquid at 150 bar in kJ/kg from pressure and temperature, 290 to 610 K.</li>
<li>x[4], x[5]: pressure in bar and enthalpy in kJ/kg of a mixture from density and temperature.</li>
<li>x[6]: density of saturated steam, 0.05 to 50 bar.</li>
<li>x[7], x[8]: viscosity times 1e6 and thermal conductivity times 1e3 of the state of x[1].</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Wagner and Pru&szlig;).</p>
</html>"));
end Water_Derivatives;
