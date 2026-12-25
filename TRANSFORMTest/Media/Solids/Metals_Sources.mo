within TRANSFORMTest.Media.Solids;
model Metals_Sources "Properties of metals and alloys compared with published values"
  extends TRANSFORM.Icons.Example;
  package S304 = TRANSFORM.Media.Solids.SS304;
  package S316 = TRANSFORM.Media.Solids.SS316;
  package T304 = TRANSFORM.Media.Solids.SS304_TRACE;
  package T316 = TRANSFORM.Media.Solids.SS316_TRACE;
  package AN = TRANSFORM.Media.Solids.AlloyN;
  package HN = TRANSFORM.Media.Solids.Hastelloy_N_Haynes;
  package Zr = TRANSFORM.Media.Solids.ZrNb_E125;
  package HT9 = TRANSFORM.Media.Solids.HT9;
  package Mo = TRANSFORM.Media.Solids.Molybdenum;
  package W = TRANSFORM.Media.Solids.Tungsten;
  package Re = TRANSFORM.Media.Solids.Rhenium;
  package Be = TRANSFORM.Media.Solids.Beryllium;
  package Cu = TRANSFORM.Media.Solids.Copper.OFHC_RRR200;
  package Na = TRANSFORM.Media.Solids.Sodium;
  SI.Temperature T_s=373.15 + 400*time "Steels";
  SI.Temperature T_n=473.15 + 500*time "Alloy N";
  SI.Temperature T=400 + 600*time "Other alloys";
  SI.Temperature T_9=400 + 800*time "HT9";
  SI.Temperature T_h=600 + 900*time "Molybdenum and tungsten";
  SI.Temperature T_c=100 + 200*time "Copper";
  SI.ThermalConductivity lambdas[8]={S304.thermalConductivity(S304.setState_T(T_s)),S316.thermalConductivity(S316.setState_T(T_s)),
      T304.thermalConductivity(T304.setState_T(T)),T316.thermalConductivity(T316.setState_T(T)),
      AN.thermalConductivity(AN.setState_T(T_n)),HN.thermalConductivity(HN.setState_T(T_n)),
      Zr.thermalConductivity(Zr.setState_T(T)),HT9.thermalConductivity(HT9.setState_T(T_9))};
  SI.ThermalConductivity lambdas_pure[3]={Mo.thermalConductivity(Mo.setState_T(T_h)),W.thermalConductivity(W.setState_T(T_h)),
      Cu.thermalConductivity(Cu.setState_T(T_c))};
  SI.Density ds[4]={T304.density(T304.setState_T(T)),T316.density(T316.setState_T(T)),Zr.density(Zr.setState_T(T)),Na.density(Na.setState_T(T))};
  SI.SpecificHeatCapacity cps[6]={AN.specificHeatCapacityCp(AN.setState_T(T_n)),Zr.specificHeatCapacityCp(Zr.setState_T(T)),
      Be.specificHeatCapacityCp(Be.setState_T(T)),Mo.specificHeatCapacityCp(Mo.setState_T(T_h)),
      W.specificHeatCapacityCp(W.setState_T(T_h)),Na.specificHeatCapacityCp(Na.setState_T(T))};
  SI.SpecificEnthalpy hs[6]={AN.specificEnthalpy(AN.setState_T(T)),T304.specificEnthalpy(T304.setState_T(T)),Zr.specificEnthalpy(Zr.setState_T(T)),
      Mo.specificEnthalpy(Mo.setState_T(T_h)) - Mo.specificEnthalpy(Mo.setState_T(298.15)),
      W.specificEnthalpy(W.setState_T(T_h)) - W.specificEnthalpy(W.setState_T(298.15)),
      Re.specificEnthalpy(Re.setState_T(T)) - Re.specificEnthalpy(Re.setState_T(300))} "Differences from 25 degC, for rhenium from 300 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=27, x=cat(1, lambdas, lambdas_pure, ds, cps, hs))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of properties of metals and alloys.</p>
<p>x[1] to x[8], conductivity: SS304 and SS316 from 100 to 500 degC, SS304_TRACE and SS316_TRACE from 400 to 1000 K, AlloyN and Hastelloy_N_Haynes from
200 to 700 degC, ZrNb_E125 from 400 to 1000 K, HT9 from 400 to 1200 K, across the change of its structure near 1040 K. x[9], x[10]: molybdenum and tungsten from 600 to 1500 K, x[11]: copper from 100 to 300 K.</p>
<p>x[12] to x[15], density from 400 to 1000 K: SS304_TRACE, SS316_TRACE, ZrNb_E125, sodium (constant). x[16] to x[21], heat capacity: AlloyN from 200 to
700 degC, ZrNb_E125 and beryllium from 400 to 1000 K, molybdenum and tungsten from 600 to 1500 K, sodium (constant).</p>
<p>x[22] to x[27], enthalpy above 25 degC: AlloyN, SS304_TRACE and ZrNb_E125 from 400 to 1000 K, molybdenum and tungsten from 600 to 1500 K, rhenium
above 300 K.</p>
<p>Status: validated (reference: AK Steel bulletins, ANL-75-55, Haynes International, IAEA-THPH, a report of 1988 on HT9, NIST cryogenic data and the NIST-JANAF tables;
measurements of the Georgia Institute of Technology for the heat capacity of alloy N). Regression-locked only: x[22], x[23] and x[27], integrals by hand of the heat
capacities in the packages.</p>
</html>"));
end Metals_Sources;
