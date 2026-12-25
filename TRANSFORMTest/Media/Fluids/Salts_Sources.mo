within TRANSFORMTest.Media.Fluids;
model Salts_Sources "Properties of molten salts and lead-lithium against their sources"
  extends TRANSFORM.Icons.Example;
  package Zr = TRANSFORM.Media.Fluids.NaFZrF4.LinearNaFZrF4_pT;
  package PbLi = TRANSFORM.Media.Fluids.PbLi.ConstantPropertyLiquidPbLi;
  package B = TRANSFORM.Media.Fluids.NaFNaBF4.ConstantPropertyLiquidNaFNaBF4;
  package Cl = TRANSFORM.Media.Fluids.NaClKClMgCl2.LinearNaClKClMgCl2_30_20_50_pT;
  SI.Temperature T=800 + 200*time "Temperature of NaF-ZrF4";
  SI.Temperature T_Cl=693.15 + 190*time "Temperature of NaCl-KCl-MgCl2";
  SI.Temperature T_PbLi=743 "Temperature of lead-lithium";
  SI.Temperature T_B=813 "Temperature of NaF-NaBF4";
  SI.SpecificEnthalpy h_Zr=Zr.specificEnthalpy(Zr.setState_pT(1e5, T));
  SI.ThermalConductivity lambda_PbLi=PbLi.thermalConductivity(PbLi.setState_pT(1e5, T_PbLi));
  SI.DynamicViscosity eta_B=B.dynamicViscosity(B.setState_pT(1e5, T_B));
  SI.ThermalConductivity lambda_B=B.thermalConductivity(B.setState_pT(1e5, T_B));
  SI.Density d_Cl=TRANSFORM.Media.Fluids.NaClKClMgCl2.Utilities_30_20_50.d_T(T_Cl) "From the relation";
  SI.Density d_Cl_medium=Cl.density(Cl.setState_pT(1e5, T_Cl)) "From the medium";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={h_Zr,lambda_PbLi,eta_B,lambda_B,d_Cl,d_Cl_medium})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for corrected data of four liquids.</p>
<p>x[1]: specific enthalpy of <code>LinearNaFZrF4_pT</code> from 800 to 1000 K, zero at 273.15 K. x[2]: conductivity of <code>ConstantPropertyLiquidPbLi</code>. x[3],
x[4]: viscosity and conductivity of <code>ConstantPropertyLiquidNaFNaBF4</code>. x[5], x[6]: density of NaCl-KCl-MgCl2 from 420 to 610 degC, from the
relation and from <code>LinearNaClKClMgCl2_30_20_50_pT</code>.</p>
<p>Status: validated (reference: ORNL/TM-2006/69 for the fluorides, Zinkle 1998 for lead-lithium, BNL-627 for the chloride, by hand).</p>
</html>"));
end Salts_Sources;
