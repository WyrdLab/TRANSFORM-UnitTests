within TRANSFORMTest.Media.Fluids;
model Cryogens_Limits "Helium, nitrogen, hydrogen and parahydrogen from tables: cold and hot end of the range"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  model Range "Ends of the range at a pressure"
    replaceable package Medium = TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium "Fluid";
    parameter SI.SpecificEnthalpy h=1e5 "Any specific enthalpy inside the range";
    SI.AbsolutePressure p=2e5*200^time "Pressure, 2 to 400 bar";
    Real h_low=1e-3*Medium.item_ph(p, h, Medium.props_ph(p, h), 13) "Lowest specific enthalpy in kJ/kg";
    Real cp=1e-3*(Medium.h_max - Medium.specificEnthalpy_pT(p, 300))/(Medium.temperature_ph(p, Medium.h_max) - 300)
      "Mean heat capacity from 300 K to the highest specific enthalpy in kJ/(kg.K)";
  end Range;
  Range helium(redeclare package Medium = TRANSFORM.Media.Fluids.Helium.Helium_ph, h=5e5) "Helium";
  Range nitrogen(redeclare package Medium = TRANSFORM.Media.Fluids.Nitrogen.Nitrogen_ph, h=5e5) "Nitrogen";
  Range hydrogen(redeclare package Medium = TRANSFORM.Media.Fluids.Hydrogen.Hydrogen_ph, h=5e6) "Hydrogen";
  Range paraHydrogen(redeclare package Medium = TRANSFORM.Media.Fluids.ParaHydrogen.ParaHydrogen_ph, h=5e6) "Parahydrogen";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={helium.h_low,helium.cp,nitrogen.h_low,nitrogen.cp,hydrogen.h_low,hydrogen.cp,paraHydrogen.h_low,paraHydrogen.cp})
    "Lowest specific enthalpy and mean heat capacity of each fluid"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<ul>
<li>x[1], x[3], x[5], x[7]: lowest specific enthalpy of helium, nitrogen, hydrogen and parahydrogen from 2 to 400 bar in kJ/kg, where the run stops with a message. It lies a little above the melting line.</li>
<li>x[2], x[4], x[6], x[8]: mean heat capacity from 300 K to the highest specific enthalpy in kJ/(kg.K).</li>
</ul>
<p>Status: validated (reference: CoolProp at the temperature of the cold end; the cold end itself is a choice of the tables).</p>
</html>"));
end Cryogens_Limits;
