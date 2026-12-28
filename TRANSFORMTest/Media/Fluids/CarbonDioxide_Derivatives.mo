within TRANSFORMTest.Media.Fluids;
model CarbonDioxide_Derivatives "Carbon dioxide from tables: time derivatives, integrated again"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph;
  SI.AbsolutePressure p=60e5 + 40e5*time "Pressure of the state, 60 to 100 bar";
  SI.SpecificEnthalpy h=500e3 + 100e3*time "Specific enthalpy of the state";
  Medium.ThermodynamicState state=Medium.setState_ph(p, h) "Vapor, then above the critical pressure";
  Medium.SaturationProperties sat=Medium.setSat_p(10e5 + 50e5*time) "Boiling line, 10 to 60 bar";
  Real y[8]={Medium.temperature(state),Medium.specificEntropy(state),Medium.specificEnthalpy(Medium.setState_pT(2e5 + 2e5*time, 215 + 100*time)),
      Medium.bubbleEnthalpy(sat),Medium.dewDensity(sat),1e6*Medium.dynamicViscosity(state),1e3*Medium.thermalConductivity(state),Medium.velocityOfSound(state)}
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
<li>x[1], x[2]: temperature and entropy from pressure and enthalpy, from vapor at 60 bar to 100 bar.</li>
<li>x[3]: enthalpy of gas from pressure and temperature, 2 bar and 215 K to 4 bar and 315 K.</li>
<li>x[4], x[5]: enthalpy of boiling liquid and density of saturated vapor, 10 to 60 bar.</li>
<li>x[6], x[7], x[8]: viscosity times 1e6, thermal conductivity times 1e3 and velocity of sound of the state of x[1].</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Span and Wagner).</p>
</html>"));
end CarbonDioxide_Derivatives;
