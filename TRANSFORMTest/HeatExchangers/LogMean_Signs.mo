within TRANSFORMTest.HeatExchangers;
model LogMean_Signs "logMean with negative temperature differences, equal differences and a change of sign"
  extends TRANSFORM.Icons.Example;
  import logMean = TRANSFORM.HeatExchangers.Utilities.Functions.logMean;
  SI.TemperatureDifference dT_near=logMean(-20, -20*(0.5 + time))
    "Both negative; the second passes the first, so the log mean passes its equal-difference limit";
  SI.TemperatureDifference dT_cross=logMean(time - 0.5, -10 - 4*time) "One changes sign, the other stays negative";
  SI.TemperatureDifference dT_crossPos=logMean(0.5 - time, 10 + 4*time) "The same with the signs exchanged";
  SI.TemperatureDifference dT_edge=logMean(1, 50 + time) "The first difference is exactly small_dT";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={dT_near,dT_cross,dT_crossPos,dT_edge})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for the sign of <code>TRANSFORM.HeatExchangers.Utilities.Functions.logMean</code>. The log mean is odd:
changing the sign of both differences changes the sign of the result.</p>
<p>x[1]: log mean of -20 K and a difference that goes from -10 to -30 K. x[2]: one difference goes from -0.5 to 0.5 K, the
other from -10 to -14 K; the result fades to zero. x[3]: the same with both signs exchanged. x[4]: log mean of 1 K, the
default of <code>small_dT</code>, and 50 to 51 K.</p>
<p>Status: validated (reference: the exact log mean for x[1] and x[4]; half of the larger difference times the documented fade for x[3], and its
mirror image for x[2]).</p>
</html>"));
end LogMean_Signs;
