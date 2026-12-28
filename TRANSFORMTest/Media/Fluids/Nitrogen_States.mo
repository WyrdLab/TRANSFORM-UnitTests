within TRANSFORMTest.Media.Fluids;
model Nitrogen_States "Nitrogen from tables: gas, liquid, mixture and above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Nitrogen.Nitrogen_ph;
  Medium.ThermodynamicState gas=Medium.setState_pT(1e5, 78 + 1000*time^3) "Gas at 1 bar, 78 to 1078 K";
  Medium.ThermodynamicState boiling=Medium.setState_ph(10e5, -100e3 + 250e3*time) "Liquid, mixture and vapor at 10 bar";
  Medium.ThermodynamicState critical=Medium.setState_pT(40e5, 120 + 20*time) "Above the critical pressure, 40 bar, 120 to 140 K";
  Medium.ThermodynamicState dense=Medium.setState_ph(100e5, -120e3 + 600e3*time) "At 100 bar, from cold to warm";
  SI.SpecificEnthalpy h_is=Medium.isentropicEnthalpy(1e5 + 9e5*time, Medium.setState_pT(1e5, 300)) "Outlet enthalpy of an ideal compressor";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={Medium.density(gas),Medium.density(boiling),Medium.density(critical),Medium.velocityOfSound(critical),1e6*Medium.dynamicViscosity(dense),1e3*Medium.thermalConductivity(dense),h_is})
    "Densities, velocity of sound, viscosity times 1e6, conductivity times 1e3, enthalpy"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Properties of the medium against another program with the same equations:</p>
<ul>
<li>x[1]: density of gas at 1 bar, 78 to 1078 K.</li>
<li>x[2]: density at 10 bar from liquid through the mixture to vapor.</li>
<li>x[3], x[4]: density and velocity of sound at 40 bar, 120 to 140 K, where they change fast with the temperature.</li>
<li>x[5], x[6]: viscosity times 1e6 and thermal conductivity times 1e3 at 100 bar.</li>
<li>x[7]: enthalpy behind an ideal compressor that takes in gas at 1 bar and 300 K.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Span and others).</p>
</html>"));
end Nitrogen_States;
