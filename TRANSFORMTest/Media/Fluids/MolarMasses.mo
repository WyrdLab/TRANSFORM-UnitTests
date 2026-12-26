within TRANSFORMTest.Media.Fluids;
model MolarMasses "Molar masses of mixtures from their compositions"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.Media.Fluids;
  package Glycol = F.EthyleneGlycol.LinearEthyleneGlycol_50_Water;
  package Fuel = F.FLiBe.LinearFLiBe_12Th_05U_pT;
  package Msre = F.FLiBe.LinearFLiBe_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi;
  package FLiBe = F.FLiBe.ConstantPropertyLiquidFLiBe;
  package NaK = F.NaK.LinearNaK_22_78_pT;
  package Solar = F.NaNO3KNO3.LinearNaNO3KNO3_6040mass_pT;
  package Chloride = F.NaClKClMgCl2.LinearNaClKClMgCl2_30_20_50_pT_option2;
  parameter SI.Temperature T=900 "Temperature, without effect";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={Glycol.molarMass(Glycol.setState_pT(1e5, 300)),Fuel.molarMass(Fuel.setState_pT(1e5, T)),
      Msre.molarMass(Msre.setState_pT(1e5, T)),FLiBe.molarMass(FLiBe.setState_pT(1e5, T)),NaK.molarMass(NaK.setState_pT(1e5, T)),
      Solar.molarMass(Solar.setState_pT(1e5, 700)),Chloride.molarMass(Chloride.setState_pT(1e5, T))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the molar masses of seven mixtures.</p>
<p>x[1]: ethylene glycol with 50 % water by mass, x[2]: LiF-BeF2-ThF4-UF4 (71.5-16-12-0.5 mol %), x[3]: LiF-BeF2-ZrF4-UF4 (64-30-5-1 mol %), x[4]: LiF-BeF2 (two moles of LiF to one of BeF2),
x[5]: 22 % sodium and 78 % potassium by mass, x[6]: 60 % NaNO3 and 40 % KNO3 by mass, x[7]: NaCl-KCl-MgCl2 option 2 (21.6-40.9-37.5 mol %, the composition of its data).</p>
<p>Status: validated (reference: standard atomic masses and the compositions, by hand).</p>
</html>"));
end MolarMasses;
