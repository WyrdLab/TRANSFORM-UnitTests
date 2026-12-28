within TRANSFORMTest.Media.Fluids;
model R134a_EntropyAndCriticalPoint
  "States of R134a from pressure and entropy, and the derivatives of density just below the critical pressure"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.R134a.R134a_ph;
  SI.SpecificEntropy s=700 + 400*time "Entropy of cold liquid";
  SI.Temperature T_ps=Medium.temperature(Medium.setState_ps(35e5, s)) "Temperature of the liquid at 35 bar";
  SI.AbsolutePressure p_out=4e5 + 8e5*time "Outlet pressure of an ideal compressor";
  SI.SpecificEnthalpy h_is=Medium.isentropicEnthalpy(p_out, Medium.setState_pT(2e5, 268)) "Outlet enthalpy of the compressor";
  Medium.ThermodynamicState state_heated=Medium.setState_ph(2e5, 400e3 + 20e3*time) "Vapor heated at constant pressure";
  SI.SpecificEntropy s_heated=Medium.specificEntropy(state_heated) "Its entropy";
  Medium.ThermodynamicState state=Medium.setState_ph(40.57e5, 387e3 + 6e3*time) "Mixture just below the critical pressure";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={T_ps,h_is,1e3*Medium.density_derh_p(state),1e3*Medium.density_derp_h(state),der(h_is),der(s_heated)})
    "Temperature, enthalpy, derivatives of density by enthalpy and by pressure (both times 1000), time derivatives of h_is and s_heated"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Four checks of the medium against another program with the same equation of state:</p>
<ul>
<li>x[1]: the temperature of cold liquid at 35 bar from its entropy.</li>
<li>x[2]: the enthalpy behind an ideal compressor that takes in vapor of 2 bar and 268 K.</li>
<li>x[3], x[4]: the derivatives of the density of a mixture at 40.57 bar, 0.02 bar below the critical pressure.</li>
<li>x[5], x[6]: the time derivatives of the enthalpy x[2] while the outlet pressure rises, and of the entropy of heated vapor.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Tillner-Roth and Baehr).</p>
</html>"));
end R134a_EntropyAndCriticalPoint;
