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
  Medium.ThermodynamicState critical=Medium.setState_pT(40.5e5 + 0.2e5*time, 365) "Liquid while the pressure passes the critical one";
  SI.Pressure p_moving[2]={8e5 + 1e4*time,60e5 + 1e5*time};
  SI.Temperature T_moving[2]={280 + 20*time,350 + 20*time} "Liquid, and above the critical pressure";
  Medium.ThermodynamicState bubble=Medium.setBubbleState(Medium.setSat_p(p[1] + 1e5*time)) "Saturated liquid";
  SI.Density d_moving[2]=Medium.density_pT(p_moving, T_moving);
  SI.SpecificEnthalpy h_moving[2]=Medium.specificEnthalpy_pT(p_moving, T_moving);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={Medium.density(boiling),Medium.specificEnthalpy(boiling),Medium.specificHeatCapacityCp(boiling),
        Medium.density(liquid),Medium.specificHeatCapacityCp(saturated),
        Medium.density(critical),der(d_moving[1]),der(d_moving[2]),der(h_moving[1]),der(h_moving[2]),Medium.specificHeatCapacityCp(bubble)}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the states of <code>TRANSFORM.Media.Fluids.R134a.R134a_ph</code> from pressure and temperature.</p>
<p>x[1], x[2], x[3]: density, specific enthalpy and heat capacity at 8 bar from 3 K below saturation to 3 K above it. x[4]: density of liquid at 39.5 bar from 21 K to 1 K below saturation. x[5]: heat capacity exactly at saturation from
400 to 600 Pa, that of the liquid. x[6]: density of liquid at 365 K from 40.5 to 40.7 bar, through the critical pressure of 40.59 bar. x[7], x[9]: time derivatives of density and specific enthalpy of a liquid at 8 bar and 280 K
while the pressure rises by 0.1 bar/s and the temperature by 20 K/s. x[8], x[10]: the same at 60 bar and 350 K with 1 bar/s. x[11]: heat capacity of saturated liquid from 8 to 9 bar.</p>
<p>Status: validated (reference: CoolProp, calculated outside Modelica).</p>
</html>"));
end R134a_PressureTemperature;
