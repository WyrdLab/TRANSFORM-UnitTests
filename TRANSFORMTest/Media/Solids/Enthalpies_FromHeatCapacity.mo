within TRANSFORMTest.Media.Solids;
model Enthalpies_FromHeatCapacity "Enthalpy of solids compared with the integral of the published heat capacity"
  extends TRANSFORM.Icons.Example;
  package Be = TRANSFORM.Media.Solids.Beryllium;
  package UN = TRANSFORM.Media.Solids.UN;
  package UC = TRANSFORM.Media.Solids.UC;
  package Al = TRANSFORM.Media.Solids.Alumina;
  package Foam = TRANSFORM.Media.Solids.FOAMGLAS;
  package Cu = TRANSFORM.Media.Solids.Copper.OFHC_RRR200;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=400 + 1000*time;
  SI.SpecificEnthalpy hs[5]={Be.specificEnthalpy(Be.setState_T(T)),UN.specificEnthalpy(UN.setState_T(T)),UC.specificEnthalpy(UC.setState_T(T)),
      Al.specificEnthalpy(Al.setState_T(T)),Foam.specificEnthalpy(Foam.setState_T(T))} "Zero at 25 degC";
  SI.SpecificHeatCapacity cp=Al.specificHeatCapacityCp(Al.setState_T(T)) "Alumina";
  SI.Temperature T_Be=1360 + 200*time/t_unit "Beryllium, across the change of its structure at 1527 K up to its melting point";
  SI.SpecificEnthalpy q_Be(start=2972553.9, fixed=true) "Integral of the heat capacity of beryllium, from 25 degC to 1360 K by hand";
  SI.Temperature T_Cu=2*time/t_unit "Copper near 0 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x=cat(1, hs, {cp,Be.specificEnthalpy(Be.setState_T(T_Be)),q_Be,
        Cu.specificEnthalpy(Cu.setState_T(T_Cu)) - Cu.specificEnthalpy(Cu.setState_T(0))}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(q_Be) = Be.specificHeatCapacityCp(Be.setState_T(T_Be))*der(T_Be);
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the enthalpy of solids. A wall stores energy as mass times enthalpy, so the enthalpy must be the integral of the heat capacity.</p>
<p>x[1] to x[5], from 400 to 1400 K: enthalpy above 25 degC of beryllium, uranium nitride, uranium carbide, alumina and cellular glass. x[6]: heat capacity of alumina.</p>
<p>x[7], x[8]: enthalpy of beryllium and the integral of its heat capacity from 1360 to 1560 K, where the change of its structure takes up 760 kJ/kg. x[9]: enthalpy of copper from 0 to 2 K, above that at 0 K;
its heat capacity is 0.05575 J/(kg.K) below 1 K and 0.05575 T above.</p>
<p>Status: validated (reference: the integral, calculated by hand, of the heat capacity in the NIST-JANAF tables for beryllium, and the enthalpy in its table Be-001 for x[7] and x[8], IAEA-THPH for the nitride and the carbide and the
data sheet of the supplier for cellular glass). Regression-locked only: x[4] and x[6], because the source of the heat capacity of alumina is not known, and x[9], the integral by hand of the heat capacity in the package.</p>
</html>"));
end Enthalpies_FromHeatCapacity;
