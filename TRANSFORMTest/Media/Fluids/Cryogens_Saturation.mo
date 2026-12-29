within TRANSFORMTest.Media.Fluids;
model Cryogens_Saturation "Helium, nitrogen, hydrogen and parahydrogen from tables: surface tension, boiling pressure and molar mass"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  model Line "Properties along the boiling line"
    replaceable package Medium = Modelica.Media.Interfaces.PartialTwoPhaseMedium "Fluid";
    parameter SI.Temperature T_a "Temperature at the start";
    parameter SI.Temperature T_b "Temperature at the end";
    parameter SI.Time t_end=1 "Time at which T_b is reached";
    SI.Temperature T=T_a + (T_b - T_a)*time/t_end "Boiling temperature";
    Medium.SaturationProperties sat=Medium.setSat_T(T) "Saturation";
    Real sigma=1e3*Medium.surfaceTension(sat) "Surface tension in mN/m";
    Real r=1e3*Medium.saturationPressure(T)*Medium.fluidConstants[1].molarMass/(Modelica.Constants.R*T*Medium.bubbleDensity(sat))
      "Density of an ideal gas at the boiling pressure divided by that of the liquid, times 1000";
  end Line;
  Line helium(redeclare package Medium = TRANSFORM.Media.Fluids.Helium.Helium_ph, T_a=2.5, T_b=4.9) "Helium";
  Line nitrogen(redeclare package Medium = TRANSFORM.Media.Fluids.Nitrogen.Nitrogen_ph, T_a=68, T_b=120) "Nitrogen";
  Line hydrogen(redeclare package Medium = TRANSFORM.Media.Fluids.Hydrogen.Hydrogen_ph, T_a=15, T_b=31) "Hydrogen";
  Line paraHydrogen(redeclare package Medium = TRANSFORM.Media.Fluids.ParaHydrogen.ParaHydrogen_ph, T_a=14.5, T_b=31) "Parahydrogen";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={helium.sigma,helium.r,nitrogen.sigma,nitrogen.r,hydrogen.sigma,hydrogen.r,paraHydrogen.sigma,paraHydrogen.r})
    "Surface tension and ratio of densities of each fluid"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<ul>
<li>x[1], x[3], x[5], x[7]: surface tension of helium, nitrogen, hydrogen and parahydrogen in mN/m.</li>
<li>x[2], x[4], x[6], x[8]: density of an ideal gas at the boiling pressure divided by that of the boiling liquid, times 1000. It holds the boiling pressure, the molar mass and the density of the liquid.</li>
</ul>
<p>Status: validated (reference: CoolProp).</p>
</html>"));
end Cryogens_Saturation;
