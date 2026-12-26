within TRANSFORMTest.Media.Solids;
model Beryllium_Conductivity "Conductivity of beryllium against IAEA-THPH"
  extends TRANSFORM.Icons.Example;
  package Be = TRANSFORM.Media.Solids.Beryllium;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 1560 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=1, x={Be.thermalConductivity(Be.setState_T(T))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=12.6, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the conductivity of beryllium from 300 to 1560 K.</p>
<p>x[1]: conductivity [W/(m.K)].</p>
<p>Status: validated (reference: IAEA-THPH, 2008, Table 4.11).</p>
</html>"));
end Beryllium_Conductivity;
