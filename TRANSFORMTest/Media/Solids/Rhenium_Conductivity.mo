within TRANSFORMTest.Media.Solids;
model Rhenium_Conductivity "Conductivity of rhenium against recommended values"
  extends TRANSFORM.Icons.Example;
  package Re = TRANSFORM.Media.Solids.Rhenium;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 2600 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={Re.thermalConductivity(Re.setState_T(T)),
        Re.thermalConductivity(Re.ThermodynamicState(T=-600))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=23, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the conductivity of rhenium from 300 to 2600 K.</p>
<p>x[1]: conductivity [W/(m.K)], x[2]: conductivity at -600 K, which a solver can try in its search for a start: the value at 0 K, not the other side of the pole of the fit at -150 K.</p>
<p>Status: validated (reference: Ho, Powell and Liley, 1972, recommended values); x[2] by hand.</p>
</html>"));
end Rhenium_Conductivity;
