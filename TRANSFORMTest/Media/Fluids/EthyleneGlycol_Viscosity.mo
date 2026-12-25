within TRANSFORMTest.Media.Fluids;
model EthyleneGlycol_Viscosity "Viscosity of ethylene glycol with 50 % water by mass against the table of a supplier"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.EthyleneGlycol.LinearEthyleneGlycol_50_Water;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=255.372222 + 138.888889*time/t_unit "Temperature, 0 to 250 degF";
  SI.DynamicViscosity eta=TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water.eta_T(T) "From the function";
  SI.DynamicViscosity eta_medium=Medium.dynamicViscosity(Medium.setState_pT(1e5, T)) "From the medium";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={eta/1e-3,eta_medium/1e-3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the viscosity of ethylene glycol with 50 % water by mass from -18 to 121 degC.</p>
<p>x[1]: viscosity from <code>Utilities_EthyleneGlycol_50_Water.eta_T</code>, x[2]: from <code>LinearEthyleneGlycol_50_Water</code>, both in 1e-3 Pa.s.</p>
<p>Status: validated (reference: MEGlobal, Ethylene Glycol Product Guide, Figure 7, at 0, 10, 30, 50, 100, 150, 200 and 250 degF).</p>
</html>"));
end EthyleneGlycol_Viscosity;
