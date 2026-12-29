within TRANSFORMTest.Media.Fluids;
model Water_States "Water from tables: liquid, mixture, steam and above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  Medium.ThermodynamicState steam=Medium.setState_pT(1e5, 374 + 1876*time^3) "Steam at 1 bar, 374 to 2250 K";
  Medium.ThermodynamicState boiling=Medium.setState_ph(10e5, 500e3 + 2500e3*time) "Liquid, mixture and steam at 10 bar";
  Medium.ThermodynamicState critical=Medium.setState_pT(250e5, 620 + 80*time) "Above the critical pressure, 250 bar, 620 to 700 K";
  Medium.ThermodynamicState dense=Medium.setState_ph(500e5, 50e3 + 7300e3*time) "At 500 bar, from cold to hot";
  Medium.ThermodynamicState cold=Medium.setState_pT(1.01325e5, 273.15 + 20*time) "Liquid at 1 atm, 0 to 20 degC";
  SI.SpecificEnthalpy h_is=Medium.isentropicEnthalpy(100e5*0.0005^time, Medium.setState_pT(100e5, 773.15)) "Outlet enthalpy of an ideal turbine";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={Medium.density(steam),Medium.density(boiling),Medium.density(critical),Medium.velocityOfSound(critical),1e6*Medium.dynamicViscosity(dense),1e3*Medium.thermalConductivity(dense),h_is,Medium.density(cold)})
    "Densities, velocity of sound, viscosity times 1e6, conductivity times 1e3, enthalpy"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Properties of the medium against another program with the same equations:</p>
<ul>
<li>x[1]: density of steam at 1 bar, 374 to 2250 K.</li>
<li>x[2]: density at 10 bar from liquid through the mixture to steam.</li>
<li>x[3], x[4]: density and velocity of sound at 250 bar, 620 to 700 K, where they change fast with the temperature.</li>
<li>x[5], x[6]: viscosity times 1e6 and thermal conductivity times 1e3 at 500 bar.</li>
<li>x[7]: enthalpy behind an ideal turbine that takes in steam at 100 bar and 500 &deg;C and ends in the mixture at 0.05 bar.</li>
<li>x[8]: density of liquid at 1 atm from 0 to 20 &deg;C, with its maximum at 4 &deg;C.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Wagner and Pru&szlig;).</p>
</html>"));
end Water_States;
