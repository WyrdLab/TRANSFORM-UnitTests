within TRANSFORMTest.Media.Fluids;
model Helium_States "Helium from tables: gas, liquid, mixture and above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Helium.Helium_ph;
  Medium.ThermodynamicState gas=Medium.setState_pT(1e5, 4.3 + 1000*time^3) "Gas at 1 bar, 4.3 to 1004 K";
  Medium.ThermodynamicState boiling=Medium.setState_ph(1.5e5, -3e3 + 30e3*time) "Liquid, mixture and vapor at 1.5 bar";
  Medium.ThermodynamicState critical=Medium.setState_pT(3e5, 4.5 + 3*time) "Above the critical pressure, 3 bar, 4.5 to 7.5 K";
  Medium.ThermodynamicState dense=Medium.setState_ph(100e5, 50e3 + 500e3*time) "At 100 bar, from cold to warm";
  Medium.ThermodynamicState transition=Medium.setState_pT(1e5, 95 + 20*time) "Gas at 1 bar, 95 to 115 K";
  Medium.ThermodynamicState near=Medium.setState_pT(2e5 + 2e5*time, 5.4) "At 5.4 K through the critical pressure";
  SI.SpecificEnthalpy h_is=Medium.isentropicEnthalpy(1.2e5 + 4.8e5*time, Medium.setState_pT(1.2e5, 5)) "Outlet enthalpy of an ideal compressor";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={Medium.density(gas),Medium.density(boiling),Medium.density(critical),Medium.velocityOfSound(critical),1e6*Medium.dynamicViscosity(dense),1e3*Medium.thermalConductivity(dense),h_is,1e6*Medium.dynamicViscosity(transition),1e3*Medium.thermalConductivity(near)})
    "Densities, velocity of sound, viscosity times 1e6, conductivity times 1e3, enthalpy"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Properties of the medium against another program with the same equations:</p>
<ul>
<li>x[1]: density of gas at 1 bar, 4.3 to 1004 K.</li>
<li>x[2]: density at 1.5 bar from liquid through the mixture to vapor.</li>
<li>x[3], x[4]: density and velocity of sound at 3 bar, 4.5 to 7.5 K, where they change fast with the temperature.</li>
<li>x[5], x[6]: viscosity times 1e6 and thermal conductivity times 1e3 at 100 bar.</li>
<li>x[7]: enthalpy behind an ideal compressor that takes in gas at 1.2 bar and 5 K.</li>
<li>x[8]: viscosity times 1e6 at 1 bar from 95 to 115 K, where the correlation goes over from one formula to another.</li>
<li>x[9]: thermal conductivity times 1e3 at 5.4 K from 2 to 4 bar, next to the critical point.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Ortiz-Vega and others; x[8] and x[9]: NIST Chemistry WebBook).</p>
</html>"));
end Helium_States;
