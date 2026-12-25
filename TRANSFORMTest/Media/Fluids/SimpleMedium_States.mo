within TRANSFORMTest.Media.Fluids;
model SimpleMedium_States "Enthalpy, entropy and internal energy with a heat capacity that is a straight line, and back to the temperature"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear;
  package Steep = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear (cp_T_coef={2,1000}, T0=300) "Liquid with cp = 1000 + 2*T";
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=20e5 "Pressure";
  SI.Temperature T=400 + 800*time/t_unit "Temperature of sodium";
  SI.SpecificEnthalpy h=1e5 + 1e6*time/t_unit "Specific enthalpy of the other liquid";
  SI.SpecificEntropy s=300 + 1500*time/t_unit "Specific entropy of the other liquid";
  SI.Temperature T_s=Steep.temperature(Steep.setState_psX(p, s)) "Temperature of the other liquid from its entropy";
  Real dT_s(unit="K/s")=der(T_s) "Its time derivative";
  Na.BaseProperties medium;
  Na.ThermodynamicState state=Na.setState_pTX(p, T);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={Na.temperature_phX(p, medium.h, Na.reference_X),Na.temperature(Na.setState_psX(p, Na.specificEntropy(state))),
      medium.h,Na.specificEntropy(state),medium.u,Na.specificInternalEnergy(state),Steep.temperature(Steep.setState_phX(p, h)),
      T_s,Steep.specificHeatCapacityCp_h(h),dT_s})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  medium.p = p;
  medium.T = T;
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the states of <code>TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other</code>, with <code>Sodium_simpleLinear</code> from 400 to 1200 K and with a liquid
whose heat capacity rises steeply.</p>
<p>x[1], x[2]: temperature of sodium from its enthalpy and from its entropy. x[3], x[4]: enthalpy and entropy. x[5], x[6]: internal energy from the model of the medium
and from the function. x[7], x[8]: temperature of the other liquid from enthalpy and from entropy. x[9]: its heat capacity from the enthalpy, the tangent at the zero of the enthalpy.
x[10]: time derivative of x[8].</p>
<p>Status: validated (reference: integrals of the straight lines by hand).</p>
</html>"));
end SimpleMedium_States;
