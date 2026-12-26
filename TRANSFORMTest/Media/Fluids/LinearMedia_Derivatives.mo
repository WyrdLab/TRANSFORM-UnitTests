within TRANSFORMTest.Media.Fluids;
model LinearMedia_Derivatives "Derivatives of the density, internal energy and pressure term of simple liquids"
  extends TRANSFORM.Icons.Example;
  package W = TRANSFORM.Media.Fluids.Water.LinearWaterHot_pT;
  package Na = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear;
  package Liquid = TRANSFORM.Media.Interfaces.Fluids.TableBased (
      mediumName="Test liquid",
      enthalpyOfT=false,
      TinK=true,
      T0=300,
      T_min=280,
      T_max=600,
      tableDensity=[300,1000; 400,900; 500,800],
      tableHeatCapacity=[300,1600; 400,1800; 500,2000],
      tableViscosity=[300,2e-3; 400,1e-3; 500,7e-4],
      tableConductivity=[300,0.5; 400,0.4; 500,0.3],
      tableVaporPressure=[300,1e3; 400,5e4; 500,5e5]) "Liquid with cp = 1000 + 2*T and d = 1300 - T";
  parameter SI.Time t_unit=1 "Unit of time";
  Real s=time/t_unit "Input, from 0 to 1";
  W.ThermodynamicState w=W.setState_pT(120e5 + 60e5*s, 480 + 110*s) "Hot water";
  Na.ThermodynamicState na=Na.setState_pT(2e5, 500 + 600*s) "Sodium";
  Liquid.ThermodynamicState liquid=Liquid.setState_pT((5 + 55*s)*1e5, 320 + 200*s) "Test liquid";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={1e9*W.density_derp_T(w)/W.reference_d,1e3*(W.density_derT_p(w) + 2*W.cp_const*W.density_derh_p(w))/W.reference_d,1e3*W.cp_const*(W.density_derp_h(w) - W.density_derp_T(w)),w.p/(W.specificEnthalpy(w) - W.specificInternalEnergy(w))/W.reference_d,1e4*Na.isobaricExpansionCoefficient(na),Liquid.specificEnthalpy(liquid),Liquid.T_ph(liquid.p, Liquid.h_pT(liquid.p, liquid.T, true))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for functions of <code>LinearWaterHot_pT</code>, <code>Sodium_simpleLinear</code> and of a liquid from tables whose enthalpy depends on the pressure. Temperature and pressure rise together.</p>
<p>x[1]: derivative of the density of hot water by the pressure, divided by the reference density: its compressibility in 1/GPa. x[2]: the derivatives by temperature and, with the factors 2 and <code>cp</code>, by enthalpy: -3
expansion coefficients in 1e-3/K. x[3]: difference of the derivatives by pressure at constant enthalpy and at constant temperature, times <code>cp</code>. x[4]: density of the state, found from the enthalpy and the internal
energy, divided by the reference density. x[5]: expansion coefficient of sodium in 1e-4/K. x[6], x[7]: enthalpy of the liquid from tables with its pressure term, and the temperature found from it.</p>
<p>Status: validated (reference: linear equation of the density and integrals of straight lines by hand; compressibility from IAPWS-IF97 at 550 K and 15.5 MPa).</p>
</html>"));
end LinearMedia_Derivatives;
