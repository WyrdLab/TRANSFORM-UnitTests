within TRANSFORMTest.Media.Fluids;
model Water_HighPressure "Water from tables: density from pressure and temperature above 165 bar, next to saturation and across it"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  SI.AbsolutePressure p=165e5 + 40e5*time "Pressure, 165 to 205 bar";
  SI.Temperature T_sat=Medium.saturationTemperature(p) "Boiling temperature";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Medium.density_pT(p, T_sat + 0.01),Medium.density_pT(p, T_sat - 0.005),Medium.density_pT(p, T_sat + 1),
        Medium.density_pT(170e5 + 800e5*time, 623.15),Medium.density_pT(185e5, 625 + 20*time),Medium.density_pT(725e5, 625 + 240*time)}) "Densities"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>In this range <code>Modelica.Media.Water.StandardWater</code> looks for the density by iteration, which can fail and stop the run next to saturation, to 350 &deg;C and to the upper end of the range.</p>
<ul>
<li>x[1], x[2]: density of steam 10 mK above saturation and of liquid 5 mK below it, 165 to 205 bar.</li>
<li>x[3]: density of steam 1 K above saturation, 165 to 205 bar.</li>
<li>x[4]: density at 350 &deg;C, 170 to 970 bar.</li>
<li>x[5]: density at 185 bar from liquid at 625 K to steam at 645 K.</li>
<li>x[6]: density at 725 bar, 625 to 865 K.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Wagner and Pru&szlig;).</p>
</html>"));
end Water_HighPressure;
