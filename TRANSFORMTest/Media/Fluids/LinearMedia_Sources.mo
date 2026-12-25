within TRANSFORMTest.Media.Fluids;
model LinearMedia_Sources "Density and Prandtl number of 20 liquids compared with published relations"
  extends TRANSFORM.Icons.Example;
  package Dow = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  package Gly = TRANSFORM.Media.Fluids.EthyleneGlycol.LinearEthyleneGlycol_50_Water;
  package F1 = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_pT;
  package F2 = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_9999Li7_pT;
  package F3 = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_12Th_05U_pT;
  package F4 = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi;
  package FNK = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  package KCl = TRANSFORM.Media.Fluids.KClMgCl2.LinearKClMgCl2_67_33_pT;
  package KZr = TRANSFORM.Media.Fluids.KFZrF4.LinearKFZrF4_pT;
  package Cl2 = TRANSFORM.Media.Fluids.NaClKClMgCl2.LinearNaClKClMgCl2_30_20_50_pT_option2;
  package NZr = TRANSFORM.Media.Fluids.NaFZrF4.LinearNaFZrF4_pT;
  package NaK = TRANSFORM.Media.Fluids.NaK.LinearNaK_22_78_pT;
  package Sol = TRANSFORM.Media.Fluids.NaNO3KNO3.LinearNaNO3KNO3_6040mass_pT;
  package Na = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  package T66 = TRANSFORM.Media.Fluids.Therminol_66.LinearTherminol66_A_250C;
  package Wat = TRANSFORM.Media.Fluids.Water.LinearWaterHot_pT;
  package NaC = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium;
  package NaS = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear;
  package NaI = TRANSFORM.Media.Fluids.Sodium.Sodium_Incompressible;
  package T66b = TRANSFORM.Media.Fluids.Therminol_66.TableBasedTherminol66;
  SI.Temperature Ts[16]={368.15,293.15,800,800,800,800,800,1030,800,800,800,550,723.15,800,523.15,550} .+ 60*time "Temperature of each linear medium";
  SI.Temperature T_Na=620 + 330*time "Temperature of the other sodium media";
  SI.Temperature T_T66=423.15 + 150*time "Temperature of Therminol 66 from tables";
  Real ds[16]={Dow.density(Dow.setState_pT(1e5, Ts[1])),Gly.density(Gly.setState_pT(1e5, Ts[2])),F1.density(F1.setState_pT(1e5, Ts[3]))
     ,F2.density(F2.setState_pT(1e5, Ts[4])),F3.density(F3.setState_pT(1e5, Ts[5])),F4.density(F4.setState_pT(1e5, Ts[6])),FNK.density(FNK.setState_pT(1e5, Ts[7]))
     ,KCl.density(KCl.setState_pT(1e5, Ts[8])),KZr.density(KZr.setState_pT(1e5, Ts[9])),Cl2.density(Cl2.setState_pT(1e5, Ts[10]))
     ,NZr.density(NZr.setState_pT(1e5, Ts[11])),NaK.density(NaK.setState_pT(1e5, Ts[12])),Sol.density(Sol.setState_pT(1e5, Ts[13]))
     ,Na.density(Na.setState_pT(1e5, Ts[14])),T66.density(T66.setState_pT(1e5, Ts[15])),Wat.density(Wat.setState_pT(1.55e7, Ts[16]))} "Densities";
  Real Prs[16]={Dow.prandtlNumber(Dow.setState_pT(1e5, Ts[1])),Gly.prandtlNumber(Gly.setState_pT(1e5, Ts[2])),F1.prandtlNumber(F1.setState_pT(1e5, Ts[3]))
     ,F2.prandtlNumber(F2.setState_pT(1e5, Ts[4])),F3.prandtlNumber(F3.setState_pT(1e5, Ts[5])),F4.prandtlNumber(F4.setState_pT(1e5, Ts[6])),FNK.prandtlNumber(FNK.setState_pT(1e5, Ts[7]))
     ,KCl.prandtlNumber(KCl.setState_pT(1e5, Ts[8])),KZr.prandtlNumber(KZr.setState_pT(1e5, Ts[9])),Cl2.prandtlNumber(Cl2.setState_pT(1e5, Ts[10]))
     ,NZr.prandtlNumber(NZr.setState_pT(1e5, Ts[11])),NaK.prandtlNumber(NaK.setState_pT(1e5, Ts[12])),Sol.prandtlNumber(Sol.setState_pT(1e5, Ts[13]))
     ,Na.prandtlNumber(Na.setState_pT(1e5, Ts[14])),T66.prandtlNumber(T66.setState_pT(1e5, Ts[15])),Wat.prandtlNumber(Wat.setState_pT(1.55e7, Ts[16]))} "Prandtl numbers";
  Real others[8]={NaC.density(NaC.setState_pT(1e5, 640)),NaC.prandtlNumber(NaC.setState_pT(1e5, 640)),NaS.density(NaS.setState_pT(1e5, T_Na)),
      NaS.thermalConductivity(NaS.setState_pT(1e5, T_Na)),NaI.density(NaI.setState_pT(1e5, T_Na)),NaI.thermalConductivity(NaI.setState_pT(1e5, T_Na)),
      T66b.density(T66b.setState_pT(1e5, T_T66)),T66b.specificHeatCapacityCp(T66b.setState_pT(1e5, T_T66))};
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=40, x=cat(1, ds, Prs, others))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the liquids in Media.Fluids.</p>
<p>x[1] to x[16], density, and x[17] to x[32], Prandtl number, of DOWTHERM A, ethylene glycol with water, FLiBe (four mixtures: LinearFLiBe_pT, 9999Li7, 12Th_05U and
64LiF_30BeF2_5ZrF4_1UF4), FLiNaK, KCl-MgCl2, KF-ZrF4, NaCl-KCl-MgCl2 (option 2), NaF-ZrF4, NaK, solar salt, sodium, Therminol 66 and hot water, over 60 K upwards from the
reference temperature of each medium; for KCl-MgCl2 from 1030 K, with its constant conductivity of 0.40 W/(m.K), an estimate. The heat capacity in the Prandtl number is the constant value at the reference temperature.</p>
<p>Hot water is compared at 550 and 580 K only: its density is a straight line through 550 K, 4.0 % above the reference at 580 K and 12.7 % at 610 K, where the medium should
not be used. The viscosity of solar salt is an exponential fit of the polynomial of the source, 5 % above it at 450 degC and 2 % below it at 510 degC; the tolerances follow
the fit.</p>
<p>x[33], x[34]: density and Prandtl number of ConstantPropertyLiquidSodium at 640 K. x[35] to x[38], from 620 to 950 K: density and conductivity of Sodium_simpleLinear
and Sodium_Incompressible. x[39], x[40], from 150 to 300 degC: density and heat capacity of TableBasedTherminol66.</p>
<p>Status: validated (reference: the relations and tables of the sources named on the pages of the media, typed in from there: Dow, ORNL/TM-2006/12, ORNL/TM-2006/69, ORNL-TM-3832,
ORNL-4865, INL/EXT-10-18297, NREL/TP-5500-78047, IAEA-THPH, SAND2001-2100, ANL/RE-95/2, Solutia 1998, IAPWS-IF97 for the density of water). Regression-locked only: x[18], x[30] and x[32],
from the fits in the library.</p>
</html>"));
end LinearMedia_Sources;
