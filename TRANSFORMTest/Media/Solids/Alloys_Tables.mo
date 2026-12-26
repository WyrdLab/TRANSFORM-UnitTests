within TRANSFORMTest.Media.Solids;
model Alloys_Tables "Heat capacity, density and conductivity of three alloys against the tables of their sources"
  extends TRANSFORM.Icons.Example;
  package Cr = TRANSFORM.Media.Solids.Cr225Mo1;
  package In625 = TRANSFORM.Media.Solids.Inconel625;
  package In690 = TRANSFORM.Media.Solids.Inconel690;
  parameter SI.Time t_unit=1 "Unit of time";
  Real s=time/t_unit "Input, from 0 to 1";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Cr.specificHeatCapacityCp_T(293.15 + 980*s),In625.specificHeatCapacityCp_T(294.15 + 961*s),In625.thermalConductivity_T(294.15 + 961*s),In690.thermalConductivity_T(373.15 + 900*s),Cr.specificEnthalpy_T(293.15 + 980*s)/1e3,Cr.density_T(293.15 + 980*s)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the alloys whose properties are polynomials through a table. The temperatures run through the rows of the tables.</p>
<p>x[1]: heat capacity of the steel with 2.25 % chromium and 1 % molybdenum from 20 to 1000 degC. x[2], x[3]: heat capacity and conductivity of Inconel 625 from 21 to 982 degC. x[4]: conductivity of Inconel 690
from 100 to 1000 degC. x[5]: enthalpy of the steel in kJ/kg. x[6]: its density, from 20 to 1000 degC the value of the source at 20 degC.</p>
<p>Status: validated (reference: IAEA-THPH, 2008, Tables 6.10 and 6.13 and Eq. 6.23 for steels with 2 % chromium; tables of the bulletins of the supplier for Inconel 625 and 690).</p>
</html>"));
end Alloys_Tables;
