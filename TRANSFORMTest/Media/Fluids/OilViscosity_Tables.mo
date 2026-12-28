within TRANSFORMTest.Media.Fluids;
model OilViscosity_Tables "Viscosity of three oils and two liquid metals compared with their sources"
  extends TRANSFORM.Icons.Example;
  package Dow = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  package T66 = TRANSFORM.Media.Fluids.Therminol_66.TableBasedTherminol66;
  package Engine = TRANSFORM.Media.Fluids.Incompressible.EngineOilUnused;
  package Li = TRANSFORM.Media.Fluids.Lithium.Lithium_Incompressible;
  package Na = TRANSFORM.Media.Fluids.Sodium.Sodium_Incompressible;
  SI.Temperature T_Dow=288.15 + 390*time "15 to 405 degC";
  SI.Temperature T_T66=273.15 + 380*time "0 to 380 degC";
  SI.Temperature T_Engine=260 + 140*time;
  SI.Temperature T_Li=455 + 1045*time;
  SI.Temperature T_Na=400 + 1100*time;
  SI.DynamicViscosity eta_Dow=Dow.dynamicViscosity(Dow.setState_pT(2e6, T_Dow));
  SI.DynamicViscosity eta_T66=T66.dynamicViscosity(T66.setState_pT(1e6, T_T66));
  SI.DynamicViscosity eta_Engine=Engine.dynamicViscosity(Engine.setState_pT(1e5, T_Engine));
  SI.DynamicViscosity eta_Li=Li.dynamicViscosity(Li.setState_pT(1e5, T_Li));
  SI.DynamicViscosity eta_Na=Na.dynamicViscosity(Na.setState_pT(1e5, T_Na));
  // the logarithm: the viscosity falls by a factor of 40 to 4700 over the run
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={log(eta_Dow),log(eta_T66),log(eta_Engine),log(eta_Li),log(eta_Na)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the viscosity of three heat transfer oils over their whole range: LinearDOWTHERM_A_95C from 15 to 405 &deg;C (x[1]), TableBasedTherminol66 from 0 to 380 &deg;C (x[2]) and
EngineOilUnused from 260 to 400 K (x[3]); and of two liquid metals: Lithium_Incompressible from 455 to 1500 K (x[4]) and Sodium_Incompressible from 400 to 1500 K (x[5]). Each is the natural logarithm of the viscosity in Pa.s, so a difference of 0.03 is 3 %.</p>
<p>Status: validated (reference: the tables of Dow, form 176-01472, of Solutia, 1998, and of Bejan, 2004; the equations of Zinkle, 1998, for lithium and of Fink and Leibowitz, ANL/RE-95/2, for sodium).</p>
</html>"));
end OilViscosity_Tables;
