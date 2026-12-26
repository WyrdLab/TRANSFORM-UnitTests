within TRANSFORMTest.Media.Fluids;
model SimpleMedium_LinearProperties "Properties that are straight lines in temperature or enthalpy"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear;
  package Other = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear (cv_T_coef={1,500}, cp_h_coef={1e-4,1200});
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=600 + 400*time/t_unit "Temperature";
  SI.SpecificEnthalpy h=2e5 + 6e5*time/t_unit "Specific enthalpy";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={Na.density_T(T),Na.dynamicViscosity_T(T)/1e-4,Na.specificHeatCapacityCp_T(T),Na.thermalConductivity_T(T),
      Na.velocityOfSound_T(T),Other.specificHeatCapacityCv_T(T),Other.specificHeatCapacityCp_h(h),Na.isobaricExpansionCoefficient(Na.setState_pT(1e5, T))/1e-4,
      Na.specificHeatCapacityCv(Na.setState_pT(1e5, T))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the property functions of <code>TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other</code> with <code>Sodium_simpleLinear</code>, from 600 to 1000 K.</p>
<p>x[1] to x[5]: density, viscosity in 1e-4 Pa.s, heat capacity at constant pressure, conductivity and velocity of sound of sodium. x[6]: heat capacity at constant volume
with own coefficients. x[7]: heat capacity at constant pressure as a function of the enthalpy with own coefficients. x[8]: expansion coefficient of sodium in 1e-4 1/K. x[9]: heat capacity at constant volume
of sodium, the slope of its internal energy.</p>
<p>Status: validated (reference: the straight lines by hand; the coefficients of sodium were not taken from a source).</p>
</html>"));
end SimpleMedium_LinearProperties;
