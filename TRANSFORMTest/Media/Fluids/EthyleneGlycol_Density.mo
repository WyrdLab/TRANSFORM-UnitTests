within TRANSFORMTest.Media.Fluids;
model EthyleneGlycol_Density "Density of ethylene glycol with 50 % water by mass against the table of a supplier"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.EthyleneGlycol.LinearEthyleneGlycol_50_Water;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=255.372222 + 138.888889*time/t_unit "Temperature, 0 to 250 degF";
  SI.Density d=TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water.d_T(T) "From the function";
  SI.Density d_medium=Medium.density(Medium.setState_pT(1e5, T)) "From the medium";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={d,d_medium})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the density of ethylene glycol with 50 % water by mass from -18 to 121 degC.</p>
<p>x[1]: density from <code>Utilities_EthyleneGlycol_50_Water.d_T</code>, x[2]: from <code>LinearEthyleneGlycol_50_Water</code>, a straight line through the value at 20 degC, both in kg/m3.</p>
<p>Status: validated (reference: MEGlobal, Ethylene Glycol Product Guide, Figure 17, at 0, 50, 100, 150, 200 and 250 degF).</p>
</html>"));
end EthyleneGlycol_Density;
