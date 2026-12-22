within TRANSFORMTest.HeatExchangers;
model LogMean_EqualEnds "LMTD and UAdT_lm with equal temperature differences at the two ends"
  extends TRANSFORM.Icons.Example;
  SI.Temperature Ts_h[2]={373.15 + 10*time,333.15 + 10*time} "Hot side {inlet, outlet}";
  SI.Temperature Ts_c[2]={293.15,333.15} "Cold side {inlet, outlet}";
  SI.TemperatureDifference dT_lm "From the function LMTD";
  SI.TemperatureDifference dT_1 "Difference at the hot inlet end";
  SI.TemperatureDifference dT_2 "Difference at the hot outlet end";
  SI.TemperatureDifference dT_lm_unequal "From LMTD with 59.8 K and 30 K at the two ends at the start";
  TRANSFORM.HeatExchangers.UAdT_lm uAdT_lm(
    calcType="U",
    Ts_h=Ts_h,
    Ts_c=Ts_c,
    Q_flow=8000,
    surfaceArea_input=5) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={dT_lm,uAdT_lm.U,dT_lm_unequal},
    x_reference={40 + 10*time,8000/(5*(40 + 10*time)),29.8/log((59.8 + 10*time)/(30 + 10*time))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (dT_lm,dT_1,dT_2) = TRANSFORM.HeatExchangers.Utilities.Functions.LMTD(Ts_h[1], Ts_h[2], Ts_c[1], Ts_c[2], true);
  dT_lm_unequal = TRANSFORM.HeatExchangers.Utilities.Functions.LMTD(Ts_h[1], Ts_h[2], 303.15, 313.35, true);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>TRANSFORM.HeatExchangers.Utilities.Functions.LMTD</code> and
<code>TRANSFORM.HeatExchangers.UAdT_lm</code> in counter flow with equal heat capacity rates: the temperature difference is
the same at both ends, 40 K rising to 50 K, and so is the log mean.</p>
<p>x[1]: log mean temperature difference from LMTD. x[2]: heat transfer coefficient from UAdT_lm for 8 kW and 5 m2.
x[3]: LMTD with a cold side from 303.15 to 313.35 K, so with unequal end differences.</p>
<p>Status: validated (reference: the constant temperature difference along the exchanger; the log mean by hand for x[3]).</p>
</html>"));
end LogMean_EqualEnds;
