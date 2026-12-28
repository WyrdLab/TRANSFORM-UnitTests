within TRANSFORMTest.Media.Fluids;
model CarbonDioxide_States "Carbon dioxide from tables: gas, liquid, mixture and above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph;
  Medium.ThermodynamicState gas=Medium.setState_pT(1e5, 196 + 900*time^3) "Gas at 1 bar, 196 to 1096 K";
  Medium.ThermodynamicState boiling=Medium.setState_ph(40e5, 150e3 + 350e3*time) "Liquid, mixture and vapor at 40 bar";
  Medium.ThermodynamicState critical=Medium.setState_pT(80e5, 295 + 30*time) "Just above the critical pressure, 295 to 325 K";
  Medium.ThermodynamicState dense=Medium.setState_ph(250e5, 150e3 + 900e3*time) "At 250 bar, from cold to hot";
  SI.SpecificEnthalpy h_is=Medium.isentropicEnthalpy(80e5 + 170e5*time, Medium.setState_pT(80e5, 306)) "Outlet enthalpy of an ideal compressor";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Medium.density(gas),Medium.density(boiling),Medium.density(critical),Medium.velocityOfSound(critical),1e6*Medium.dynamicViscosity(dense),h_is})
    "Three densities, velocity of sound, viscosity times 1e6, enthalpy"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Properties of the medium against another program with the same equations:</p>
<ul>
<li>x[1]: density of gas at 1 bar, from just above the temperature at which solid forms.</li>
<li>x[2]: density at 40 bar from liquid through the mixture to vapor.</li>
<li>x[3], x[4]: density and velocity of sound at 80 bar, where they change fast with the temperature.</li>
<li>x[5]: viscosity at 250 bar, times 1e6.</li>
<li>x[6]: enthalpy behind an ideal compressor that takes in the fluid at 80 bar and 306 K.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Span and Wagner).</p>
</html>"));
end CarbonDioxide_States;
