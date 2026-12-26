within TRANSFORMTest.Media.Solids;
model FiberGlass_HeatCapacity "Heat capacity and enthalpy of FiberGlassGeneric against a handbook"
  extends TRANSFORM.Icons.Example;
  package Glass = TRANSFORM.Media.Solids.FiberGlassGeneric;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 600 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={Glass.specificHeatCapacityCp(Glass.setState_T(T)),
        Glass.specificEnthalpy(Glass.setState_T(T))/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=3, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat capacity and the enthalpy of glass fiber insulation from 300 to 600 K.</p>
<p>x[1]: heat capacity [J/(kg.K)], x[2]: enthalpy above 298.15 K [kJ/kg].</p>
<p>Status: validated (reference: Handbook of Thermal Insulation Applications, NCEL CR 83.005, 1983, Table 3-14: 0.23 Btu/(lb.&deg;F) for organically bonded glass fiber).</p>
</html>"));
end FiberGlass_HeatCapacity;
