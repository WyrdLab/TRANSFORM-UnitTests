within TRANSFORMTest.Media.Fluids;
model Water_SaturationAndLimits "Water from tables: surface tension, boiling pressure and the ends of the range"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  SI.Temperature T=280 + 360*time "Boiling temperature, 280 to 640 K";
  Medium.SaturationProperties sat=Medium.setSat_T(T) "Saturation";
  SI.AbsolutePressure p=1e3*1e5^time "Pressure, 0.01 to 1000 bar";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={1e3*Medium.surfaceTension(sat),Medium.saturationPressure(T)/1e5,Medium.bubbleDensity(sat),1e-3*Medium.item_ph(p, 1e5, Medium.props_ph(p, 1e5), 13),Medium.temperature_ph(p, Medium.h_max)})
    "Surface tension in mN/m, boiling pressure in bar, density of boiling liquid, lowest specific enthalpy in kJ/kg, highest temperature"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<ul>
<li>x[1], x[2], x[3]: surface tension in mN/m, boiling pressure in bar and density of boiling liquid from 280 to 640 K.</li>
<li>x[4]: lowest specific enthalpy in kJ/kg from 0.01 to 1000 bar, where the run stops with a message. The liquid has -1 &deg;C there.</li>
<li>x[5]: temperature at the highest specific enthalpy.</li>
</ul>
<p>Status: validated (reference: CoolProp; the ends of the range themselves are a choice of the tables).</p>
</html>"));
end Water_SaturationAndLimits;
