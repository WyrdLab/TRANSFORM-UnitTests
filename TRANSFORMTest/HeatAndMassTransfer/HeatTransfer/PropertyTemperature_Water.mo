within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model PropertyTemperature_Water "Vapor of water where the tables stop the run: temperature moved by a few hundredths of a kelvin"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  function T_call = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature;
  // 10 mK above saturation, 1 mK below it, 2 and 10 mK below the boundary between the regions 2 and 3, and 350 degC
  parameter SI.Pressure p[5]={167e5,167e5,185e5,725e5,200e5};
  parameter SI.Temperature T_23[2]={Modelica.Media.Water.IF97_Utilities.BaseIF97.Regions.boundary23ofp(p[i]) for i in 3:4};
  parameter SI.Temperature T[5]={Medium.saturationTemperature(p[1]) + 0.01,Medium.saturationTemperature(p[2]) - 0.001,T_23[1] - 0.002,T_23[2] - 0.01,623.15};
  SI.Density d[5]={Medium.density(Medium.setState_pT(p[i], T_call(p[i], T[i]))) for i in 1:5} "Density with the moved temperature";
  SI.Temperature T_sweep=625 + 20*time "Temperature across saturation and the boundary at 185 bar";
  SI.TemperatureDifference shift=T_call(p[3], T_sweep) - T_sweep "Shift at 185 bar";
  SI.TemperatureDifference below=T_call(160e5, T_sweep) - T_sweep "Shift at 160 bar, where the tables need none";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={d[1],d[2],d[3],d[4],shift,below,d[5]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.0001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>propertyTemperature</code>. Without it the run stops at each of the five densities.</p>
<p>x[1], x[2]: density of water at 167 bar, 10 mK above and 1 mK below saturation. x[3], x[4]: at 185 and 725 bar, 2 and 10 mK below the boundary between the regions 2 and 3 of IAPWS-IF97. x[5]: shift of the
temperature at 185 bar while it rises from 625 to 645 K, at most 0.03 K at this pressure. x[6]: the same at 160 bar, zero. x[7]: density at 200 bar and 350 &deg;C.</p>
<p>Status: validated (reference: density of CoolProp at the temperature before the shift; the largest shift by definition).</p>
</html>"));
end PropertyTemperature_Water;
