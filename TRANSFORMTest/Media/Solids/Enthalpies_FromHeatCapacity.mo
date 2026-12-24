within TRANSFORMTest.Media.Solids;
model Enthalpies_FromHeatCapacity "Enthalpy of solids compared with the integral of the published heat capacity"
  extends TRANSFORM.Icons.Example;
  package Be = TRANSFORM.Media.Solids.Beryllium;
  package UN = TRANSFORM.Media.Solids.UN;
  package UC = TRANSFORM.Media.Solids.UC;
  package Al = TRANSFORM.Media.Solids.Alumina;
  package Foam = TRANSFORM.Media.Solids.FOAMGLAS;
  SI.Temperature T=400 + 1000*time;
  SI.SpecificEnthalpy hs[5]={Be.specificEnthalpy(Be.setState_T(T)),UN.specificEnthalpy(UN.setState_T(T)),UC.specificEnthalpy(UC.setState_T(T)),
      Al.specificEnthalpy(Al.setState_T(T)),Foam.specificEnthalpy(Foam.setState_T(T))} "Zero at 25 degC";
  SI.SpecificHeatCapacity cp=Al.specificHeatCapacityCp(Al.setState_T(T)) "Alumina";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x=cat(1, hs, {cp}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the enthalpy of solids. A wall stores energy as mass times enthalpy, so the enthalpy must be the integral of the heat capacity.</p>
<p>x[1] to x[5], from 400 to 1400 K: enthalpy above 25 degC of beryllium, uranium nitride, uranium carbide, alumina and cellular glass. x[6]: heat capacity of alumina.</p>
<p>Status: validated (reference: the integral, calculated by hand, of the heat capacity in the NIST-JANAF tables for beryllium, IAEA-THPH for the nitride and the carbide and the
data sheet of the supplier for cellular glass). Regression-locked only: x[4] and x[6], because the source of the heat capacity of alumina is not known.</p>
</html>"));
end Enthalpies_FromHeatCapacity;
