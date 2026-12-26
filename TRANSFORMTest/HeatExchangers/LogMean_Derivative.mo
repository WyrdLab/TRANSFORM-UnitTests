within TRANSFORMTest.HeatExchangers;
model LogMean_Derivative "logMean_der, the derivative function of logMean, on each of its branches"
  extends TRANSFORM.Icons.Example;
  import logMean = TRANSFORM.HeatExchangers.Utilities.Functions.logMean;
  SI.TemperatureDifference dT_near=logMean(-20 - 5*time, -10 - 20*time) "Standard formula and series";
  SI.TemperatureDifference dT_cross=logMean(time - 0.501, -10 - 4*time) "One changes sign, the other stays negative";
  SI.TemperatureDifference dT_crossPos=logMean(0.501 - time, 10 + 4*time) "The same with the signs exchanged";
  SI.TemperatureDifference dT_small=logMean(-0.6, -0.6*(0.1 + 0.8*time)) "Both below small_dT";
  SI.TemperatureDifference dT_edge=logMean(1, 50 + time) "The first difference is exactly small_dT";
  Real ddTs[5](each unit="K/s")={der(dT_near),der(dT_cross),der(dT_crossPos),der(dT_small),der(dT_edge)};
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x=ddTs)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>TRANSFORM.HeatExchangers.Utilities.Functions.logMean_der</code>: time derivatives of log means
whose temperature differences change in time. One difference of x[2] and x[3] passes zero at 0.501 s, between two output times; from there on
the log mean and its derivative are zero.</p>
<p>x[1]: the differences are -20 to -25 K and -10 to -30 K. x[2]: -0.501 to 0.499 K and -10 to -14 K. x[3]: the same with both signs
exchanged. x[4]: -0.6 K and -0.06 to -0.54 K. x[5]: 1 K, the default of <code>small_dT</code>, and 50 to 51 K.</p>
<p>Status: validated (reference: the derivative of the exact log mean).</p>
</html>"));
end LogMean_Derivative;
