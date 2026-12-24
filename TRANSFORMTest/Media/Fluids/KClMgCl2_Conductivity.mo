within TRANSFORMTest.Media.Fluids;
model KClMgCl2_Conductivity "Conductivity of the salt KCl-MgCl2 against its source"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.KClMgCl2.LinearKClMgCl2_67_33_pT;
  SI.Temperature T=773.15 + 300*time "Temperature of the salt";
  Medium.ThermodynamicState state=Medium.setState_pT(2e5, T);
  SI.ThermalConductivity lambda=TRANSFORM.Media.Fluids.KClMgCl2.Utilities_67_33.lambda_T(T) "From the relation";
  SI.ThermalConductivity lambda_medium=Medium.thermalConductivity(state) "From the medium";
  SI.PrandtlNumber Pr=Medium.prandtlNumber(state);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={lambda,lambda_medium,Pr})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the thermal conductivity of KCl-MgCl2 from 500 to 800 &deg;C.</p>
<p>x[1], x[2]: conductivity from the relation and from <code>LinearKClMgCl2_67_33_pT</code>. x[3]: Prandtl number of the medium, which uses it.</p>
<p>Status: validated (reference: ORNL/TM-2006/69, Table 6, an estimate; Prandtl number by hand).</p>
</html>"));
end KClMgCl2_Conductivity;
