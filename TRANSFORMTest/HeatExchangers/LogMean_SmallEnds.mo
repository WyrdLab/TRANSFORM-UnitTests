within TRANSFORMTest.HeatExchangers;
model LogMean_SmallEnds "logMean, its derivative and LMTD down to a temperature difference of zero and past it"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.HeatExchangers.Utilities.Functions.logMean;
  import TRANSFORM.HeatExchangers.Utilities.Functions.LMTD;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter SI.TemperatureDifference dT_ref=1;
  SI.TemperatureDifference dT_end=dT_ref*(0.6005 - time/t_ref) "Difference at one end, zero between two output times";
  SI.TemperatureDifference dT_lm=logMean(70 + 10*time/t_ref, dT_end) "One end goes to zero and past it";
  SI.TemperatureDifference dT_lm_tol=logMean(-19 - 19*time/t_ref, -20 - 20*time/t_ref) "Both negative, 5 % apart, the default of tol";
  SI.TemperatureDifference dT_LMTD "The same ends as dT_lm, from LMTD in counter flow";
  SI.TemperatureDifference dT_LMTD_1;
  SI.TemperatureDifference dT_LMTD_2;
  SI.TemperatureDifference dT_negative "Hot fluid colder than the cold one at both ends, from LMTD in parallel flow";
  SI.TemperatureDifference dT_negative_1;
  SI.TemperatureDifference dT_negative_2;
  Real ddT_lm(unit="K/s")=der(dT_lm);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={dT_lm,ddT_lm,dT_lm_tol,dT_LMTD,dT_negative})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (dT_LMTD,dT_LMTD_1,dT_LMTD_2) = LMTD(380 + 10*time/t_ref, 290 + dT_end, 290, 310, true);
  (dT_negative,dT_negative_1,dT_negative_2) = LMTD(300, 310, 380 + 10*time/t_ref, 330, false);
  annotation (experiment(StopTime=1, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.HeatExchangers.Utilities.Functions.logMean</code>, <code>logMean_der</code> and <code>LMTD</code>.</p>
<p>x[1]: log mean of 70 to 80 K and a difference that falls from 0.6 K through zero at 0.6 s to -0.4 K (0.6005 s, between two output times); it is zero from there on, because the
temperatures cross. x[2]: its time derivative. x[3]: log mean of two negative differences that are exactly 5 % apart. x[4]: LMTD with the ends of
x[1]. x[5]: LMTD in parallel flow with both differences negative.</p>
<p>Status: validated (reference: the exact log mean and its derivative, calculated outside Modelica).</p>
</html>"));
end LogMean_SmallEnds;
