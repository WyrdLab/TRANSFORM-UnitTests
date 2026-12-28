within TRANSFORMTest.Media.Fluids;
model R134a_PressureTemperature "R134a from pressure and temperature through the boiling point and close to the critical pressure"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.R134a.R134a_ph;
  parameter SI.Pressure p[2]={8e5,39.5e5};
  parameter SI.Temperature T_sat[2]=Medium.saturationTemperature(p);
  SI.Pressure p_low=400 + 200*time "Range where the tables and the equation of state differ most at saturation";
  Medium.ThermodynamicState boiling=Medium.setState_pT(p[1], T_sat[1] - 3 + 6*time) "Liquid, then vapor";
  Medium.ThermodynamicState liquid=Medium.setState_pT(p[2], T_sat[2] - 21 + 20*time) "Liquid at 97 % of the critical pressure";
  Medium.ThermodynamicState saturated=Medium.setState_pT(p_low, Medium.saturationTemperature(p_low)) "Exactly at the boiling point";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={Medium.density(boiling),Medium.specificEnthalpy(boiling),Medium.specificHeatCapacityCp(boiling),
        Medium.density(liquid),Medium.specificHeatCapacityCp(saturated)}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the states of <code>TRANSFORM.Media.Fluids.R134a.R134a_ph</code> from pressure and temperature.</p>
<p>x[1], x[2], x[3]: density, specific enthalpy and heat capacity at 8 bar from 3 K below saturation to 3 K above it. x[4]: density of liquid at 39.5 bar from 21 K to 1 K below saturation. x[5]: heat capacity exactly at saturation from
400 to 600 Pa, that of the liquid.</p>
<p>Status: validated (reference: CoolProp, calculated outside Modelica).</p>
</html>"));
end R134a_PressureTemperature;
