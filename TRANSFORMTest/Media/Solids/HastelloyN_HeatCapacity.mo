within TRANSFORMTest.Media.Solids;
model HastelloyN_HeatCapacity "Heat capacity and enthalpy of Hastelloy_N_Haynes against the table of the supplier"
  extends TRANSFORM.Icons.Example;
  package N = TRANSFORM.Media.Solids.Hastelloy_N_Haynes;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=373.15 + 100*time/t_unit "Temperature, 373.15 to 973.15 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={N.specificHeatCapacityCp(N.setState_T(T)),
        (N.specificEnthalpy(N.setState_T(T)) - N.specificEnthalpy(N.setState_T(373.15)))/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=6, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat capacity and the enthalpy of Hastelloy N from 100 to 700 &deg;C.</p>
<p>x[1]: heat capacity [J/(kg.K)], x[2]: enthalpy above 100 &deg;C [kJ/kg].</p>
<p>Status: validated (reference: table of the supplier in INL/EXT-11-23076, Table 2-20; for the enthalpy its integral by the trapezoidal rule).</p>
</html>"));
end HastelloyN_HeatCapacity;
