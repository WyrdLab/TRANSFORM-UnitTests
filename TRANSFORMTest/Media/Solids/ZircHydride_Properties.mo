within TRANSFORMTest.Media.Solids;
model ZircHydride_Properties "Heat capacity, enthalpy and conductivity of zirconium hydride against published relations"
  extends TRANSFORM.Icons.Example;
  package ZrH = TRANSFORM.Media.Solids.ZircHydride;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 900 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={ZrH.specificHeatCapacityCp(ZrH.setState_T(T)),
        ZrH.specificEnthalpy(ZrH.setState_T(T))/1e3,
        ZrH.thermalConductivity(ZrH.setState_T(T))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=6, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for zirconium hydride with 1.89 hydrogen atoms per zirconium atom from 300 to 900 K.</p>
<p>x[1]: heat capacity [J/(kg.K)], x[2]: enthalpy above 298.15 K [kJ/kg], x[3]: conductivity [W/(m.K)].</p>
<p>Status: validated (reference: LA-UR-24-23049, Fig. 7, for the heat capacity; its integral outside Modelica for the enthalpy; diffusivity of INL/RPT-22-68555 Rev. 2, Eq. 9, times density and heat capacity for the conductivity).</p>
</html>"));
end ZircHydride_Properties;
