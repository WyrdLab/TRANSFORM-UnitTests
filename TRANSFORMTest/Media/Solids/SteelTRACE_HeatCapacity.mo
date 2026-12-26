within TRANSFORMTest.Media.Solids;
model SteelTRACE_HeatCapacity "Heat capacity and enthalpy of SS304_TRACE and SS316_TRACE against ANL-75-55"
  extends TRANSFORM.Icons.Example;
  package SS304 = TRANSFORM.Media.Solids.SS304_TRACE;
  package SS316 = TRANSFORM.Media.Solids.SS316_TRACE;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 1700 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={SS304.specificHeatCapacityCp(SS304.setState_T(T)),
        SS316.specificHeatCapacityCp(SS316.setState_T(T)),
        SS304.specificEnthalpy(SS304.setState_T(T))/1e3,
        SS316.specificEnthalpy(SS316.setState_T(T))/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=14, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat capacity and the enthalpy of the steels 304 and 316 from 300 to 1700 K.</p>
<p>x[1], x[2]: heat capacity of <code>SS304_TRACE</code> and <code>SS316_TRACE</code> [J/(kg.K)], x[3], x[4]: their enthalpy above 298.15 K [kJ/kg].</p>
<p>Status: validated (reference: Kim, ANL-75-55, 1975, Table 2, with 4.184 J/cal).</p>
</html>"));
end SteelTRACE_HeatCapacity;
