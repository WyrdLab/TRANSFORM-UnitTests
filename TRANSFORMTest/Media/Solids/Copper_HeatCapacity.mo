within TRANSFORMTest.Media.Solids;
model Copper_HeatCapacity "Heat capacity, enthalpy and conductivity of copper OFHC_RRR200 against tables"
  extends TRANSFORM.Icons.Example;
  package Cu = TRANSFORM.Media.Solids.Copper.OFHC_RRR200;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=50 + 100*time/t_unit "Temperature, 50 to 750 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={Cu.specificHeatCapacityCp(Cu.setState_T(T)),
        Cu.specificEnthalpy(Cu.setState_T(T))/1e3,
        Cu.thermalConductivity(Cu.setState_T(T))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=7, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for copper from 50 to 750 K.</p>
<p>x[1]: heat capacity [J/(kg.K)], x[2]: enthalpy above 298.15 K [kJ/kg], x[3]: conductivity [W/(m.K)], compared from 400 K.</p>
<p>Status: validated (reference: NIST, cryogenic properties of OFHC copper, for the heat capacity from 50 to 250 K; NIST-JANAF tables, Cu-001, for the heat capacity from 400 K and the enthalpy; Ho, Powell and Liley, 1972, for the conductivity).</p>
</html>"));
end Copper_HeatCapacity;
