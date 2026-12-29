within TRANSFORMTest.Media.Fluids;
model ParaHydrogen_States "Parahydrogen from tables: gas, liquid, mixture and above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.ParaHydrogen.ParaHydrogen_ph;
  Medium.ThermodynamicState gas=Medium.setState_pT(1e5, 21 + 1000*time^3) "Gas at 1 bar, 21 to 1021 K";
  Medium.ThermodynamicState boiling=Medium.setState_ph(5e5, 0 + 700e3*time) "Liquid, mixture and vapor at 5 bar";
  Medium.ThermodynamicState critical=Medium.setState_pT(15e5, 30 + 10*time) "Above the critical pressure, 15 bar, 30 to 40 K";
  Medium.ThermodynamicState dense=Medium.setState_ph(100e5, 200e3 + 4e6*time) "At 100 bar, from cold to warm";
  SI.SpecificEnthalpy h_is=Medium.isentropicEnthalpy(1.2e5 + 98.8e5*time, Medium.setState_ph(1.2e5, Medium.bubbleEnthalpy(Medium.setSat_p(1.2e5)) - 5e3)) "Outlet enthalpy of an ideal pump";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={Medium.density(gas),Medium.density(boiling),Medium.density(critical),Medium.velocityOfSound(critical),1e6*Medium.dynamicViscosity(dense),1e3*Medium.thermalConductivity(dense),h_is})
    "Densities, velocity of sound, viscosity times 1e6, conductivity times 1e3, enthalpy"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Properties of the medium against another program with the same equations:</p>
<ul>
<li>x[1]: density of gas at 1 bar, 21 to 1021 K.</li>
<li>x[2]: density at 5 bar from liquid through the mixture to vapor.</li>
<li>x[3], x[4]: density and velocity of sound at 15 bar, 30 to 40 K, where they change fast with the temperature.</li>
<li>x[5], x[6]: viscosity times 1e6 and thermal conductivity times 1e3 at 100 bar.</li>
<li>x[7]: enthalpy behind an ideal pump that takes in liquid at 1.2 bar, 5 kJ/kg below boiling.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Leachman and others).</p>
</html>"));
end ParaHydrogen_States;
