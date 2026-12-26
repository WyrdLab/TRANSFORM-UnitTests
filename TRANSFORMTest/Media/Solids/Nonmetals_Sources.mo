within TRANSFORMTest.Media.Solids;
model Nonmetals_Sources "Properties of fuel, graphite, insulation and custom solids compared with published values"
  extends TRANSFORM.Icons.Example;
  package UO2 = TRANSFORM.Media.Solids.UO2;
  package UC = TRANSFORM.Media.Solids.UC;
  package UN = TRANSFORM.Media.Solids.UN;
  package G0 = TRANSFORM.Media.Solids.Graphite.Graphite_0;
  package G1 = TRANSFORM.Media.Solids.Graphite.Graphite_1;
  package G2 = TRANSFORM.Media.Solids.Graphite.Graphite_2;
  package G3 = TRANSFORM.Media.Solids.Graphite.Graphite_3;
  package G4 = TRANSFORM.Media.Solids.Graphite.Graphite_4;
  package Foam = TRANSFORM.Media.Solids.FOAMGLAS;
  package Glass = TRANSFORM.Media.Solids.FiberGlassGeneric;
  package ZrH = TRANSFORM.Media.Solids.ZircHydride;
  package YSZ = TRANSFORM.Media.Solids.YSZ;
  package C1 = TRANSFORM.Media.Solids.CustomSolids.Lambda_2_8_d_2250_cp_749;
  package C2 = TRANSFORM.Media.Solids.CustomSolids.Lambda_fT_d_7763_cp_fT;
  SI.Temperature T=500 + 1000*time "Fuel, graphite and custom solids";
  SI.Temperature T_f=283.15 + 194*time "Insulation";
  Real fuel[10]={UO2.density(UO2.setState_T(T)),UO2.specificHeatCapacityCp(UO2.setState_T(T)),UO2.thermalConductivity(UO2.setState_T(T)),
      UO2.specificEnthalpy(UO2.setState_T(T)),UC.density(UC.setState_T(T)),UC.specificHeatCapacityCp(UC.setState_T(T)),
      UC.thermalConductivity(UC.setState_T(T)),UN.density(UN.setState_T(T)),UN.specificHeatCapacityCp(UN.setState_T(T)),
      UN.thermalConductivity(UN.setState_T(T))} "UO2, UC and UN";
  Real graphite[7]={G0.specificHeatCapacityCp(G0.setState_T(T)),G0.specificEnthalpy(G0.setState_T(T)),G0.thermalConductivity(G0.setState_T(T)),
      G1.thermalConductivity(G1.setState_T(T)),G2.thermalConductivity(G2.setState_T(T)),G3.thermalConductivity(G3.setState_T(T)),
      G4.thermalConductivity(G4.setState_T(T))};
  Real others[8]={Foam.thermalConductivity(Foam.setState_T(T_f)),Glass.thermalConductivity(Glass.setState_T(T_f)),ZrH.density(ZrH.setState_T(T)),
      C1.specificEnthalpy(C1.setState_T(T)),C1.density(C1.setState_T(T))*C1.thermalConductivity(C1.setState_T(T)),
      C2.thermalConductivity(C2.setState_T(T)),C2.specificEnthalpy(C2.setState_T(T)),YSZ.MM_const};
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=25, x=cat(1, fuel, graphite, others))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of properties of fuel, graphite, insulation and custom solids.</p>
<p>From 500 to 1500 K: x[1] to x[4] UO2 (density, heat capacity, conductivity, enthalpy), x[5] to x[7] UC (density, heat capacity, conductivity), x[8] to x[10] UN
(density, which is constant at its value for 1000 K, heat capacity, conductivity), x[11] to x[17] graphite (heat capacity, enthalpy, conductivity of the variants 0 to 4).</p>
<p>From 10 to 204 degC: x[18] and x[19], conductivity of cellular glass and glass fiber.</p>
<p>From 500 to 1500 K: x[20] density of zirconium hydride, x[21] and x[22] enthalpy and density times conductivity of Lambda_2_8_d_2250_cp_749, x[23] and x[24] conductivity
and enthalpy of Lambda_fT_d_7763_cp_fT. x[25]: molar mass of YSZ, that of ZrO2.</p>
<p>Status: validated (reference: ORNL/TM-2000/351 for UO2, IAEA-THPH for UC, UN, graphite and zirconium hydride, supplier's data sheet for cellular glass, NIST for the molar mass, and
EN 1993-1-2, the constant for plain carbon steel above 800 &deg;C, for x[23] from 1073 K on). x[21] and x[22]
follow from the numbers in the name. Regression-locked only: x[12] to x[17], x[19], x[23] below 1073 K, and x[24].</p>
</html>"));
end Nonmetals_Sources;
