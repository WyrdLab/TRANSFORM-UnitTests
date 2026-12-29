within TRANSFORMTest.Media.Fluids;
model Water_Edges "Water from tables: at the boiling line, the critical pressure, the density maximum and the cold end"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  parameter SI.AbsolutePressure p_line=40e5 "Pressure at which the start of boiling is passed";
  parameter SI.SpecificEnthalpy h_line=Medium.bubbleEnthalpy(Medium.setSat_p(p_line)) "Specific enthalpy of boiling liquid";
  SI.Density d_line=Medium.density_ph(p_line, h_line + 40*time - 20) "Density from 20 J/kg below to 20 J/kg above the start of boiling";
  SI.Density d_critical=Medium.density_ph(220.4e5 + 0.5e5*time, 2110e3) "Density while the pressure passes the critical one";
  Medium.ThermodynamicState cold=Medium.setState_dT(1005, 272.5 + 10*time) "Liquid that passes its highest density";
  Real y[3]={d_critical,cold.p/1e5,cold.h/1e3} "Properties whose time derivatives are integrated";
  Real x[3](each fixed=false) "Integrals of their time derivatives";
  Medium.ThermodynamicState steam=Medium.setState_pT(1e5, 380 + 800*time) "Steam at 1 bar";
  Medium.ThermodynamicState mixture=Medium.setState_ph(10e5, 800e3 + 1900e3*time) "Mixture at 10 bar";
  Medium.ThermodynamicState bubble=Medium.setBubbleState(Medium.setSat_p(1e5 + 100e5*time)) "Boiling liquid, 1 to 101 bar";
  SI.AbsolutePressure p_low=1000 + 9000*time "Pressure of boiling liquid in a vacuum";
  Medium.ThermodynamicState boiling=Medium.setState_pT(p_low, Medium.saturationTemperature(p_low)) "Liquid at its boiling temperature";
  Medium.ThermodynamicState near=Medium.setState_ph(p_low, Medium.bubbleEnthalpy(Medium.setSat_p(p_low)) - 0.05) "Liquid just before it boils";
  Medium.BaseProperties vessel(p(start=1500, fixed=true), T(start=280, fixed=true), preferredMediumStates=true) "Closed vessel with cold liquid that is heated";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=13, x={1e3/40*der(d_line),x[1],x[2],x[3],Medium.pressure(Medium.setState_dT(999.79, 272.3 + 0.8*time))/1e3,Medium.isentropicExponent(steam),
        Medium.isentropicExponent(mixture),Medium.specificHeatCapacityCp(mixture),1e6*Medium.density_derh_p(bubble),vessel.p/1e3,boiling.d,
        Medium.density(Medium.setState_dT(near.d, near.T)),Medium.pressure(Medium.setState_dT(314.48 - 1.78*time, 754.8 + 0.1*time))/1e5})
    "See the documentation"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  x = y;
equation
  der(x) = der(y);
  der(vessel.d) = 0;
  der(vessel.d*vessel.u) = 1000*4200*0.2;
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<ul>
<li>x[1]: derivative of the density by the enthalpy at 40 bar in kg/m3 per kJ/kg, from 20 J/kg below to 20 J/kg above the start of boiling. It changes in a straight line within 9 J/kg of it.</li>
<li>x[2]: density at 2110 kJ/kg from its integrated time derivative while the pressure passes the critical pressure. Mass would be lost or gained if the derivative did not fit.</li>
<li>x[3], x[4]: pressure in bar and enthalpy in kJ/kg of liquid with 1005 kg/m3 from 272.5 to 282.5 K, from their integrated time derivatives. The liquid passes its highest density at that pressure.</li>
<li>x[5]: pressure in kPa of liquid with 999.79 kg/m3 from 272.3 to 273.1 K, colder than boiling water at the lowest pressure of the tables.</li>
<li>x[6], x[7]: isentropic exponent of steam at 1 bar, 380 to 1180 K, and of a mixture at 10 bar.</li>
<li>x[8]: heat capacity of that mixture, the mean of liquid and vapor weighted by mass.</li>
<li>x[9]: derivative of the density of boiling liquid by the enthalpy, on the side of the liquid, times 1e6.</li>
<li>x[10]: pressure in kPa of cold liquid in a closed vessel that starts at 1.5 kPa and 280 K and is heated by 0.2 K.</li>
<li>x[11]: density of liquid at its boiling temperature, 1 to 10 kPa.</li>
<li>x[12]: density of liquid 0.05 J/kg before it boils at these pressures, back from its density and temperature.</li>
<li>x[13]: pressure in bar above the critical point from density and temperature, 314.48 to 312.7 kg/m3 at 754.8 to 754.9 K.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Wagner and Pru&szlig;; x[1] the straight line between its two slopes, x[8] the mean of its two values).</p>
</html>"));
end Water_Edges;
