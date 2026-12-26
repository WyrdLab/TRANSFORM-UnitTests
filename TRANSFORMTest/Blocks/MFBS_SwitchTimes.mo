within TRANSFORMTest.Blocks;
model MFBS_SwitchTimes "Times at which multi-frequency binary sequences change their level"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Blocks.Noise.MFBS low(period=1, startTime=0.1) "56 changes in a period" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Blocks.Noise.MFBS high(
    period=1,
    startTime=0.1,
    use_SetWeight=3) "Third set of weights, 96 changes in a period" annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.Blocks.Noise.MFBS few(
    period=1,
    startTime=0.1,
    weights={1,0.5},
    harmonics={1,3}) "Two low frequencies, 6 changes in a period" annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Blocks.Noise.MFBS touch(
    period=1,
    startTime=0.1,
    weights={1,1},
    harmonics={0,3}) "The sum touches zero three times in a period and stays positive" annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  final parameter Integer nTouch=TRANSFORM.Math.cosineSum_signChanges({1,1}, {0,3}) "Changes of sign in the sum of touch";
  final parameter Real tPair[:]=TRANSFORM.Math.max_len_seq__sine_time({1,1.000000004}, {3,6}) "12 changes, among them three pairs that are very close";
  final parameter Real tFlat[:]=TRANSFORM.Math.max_len_seq__sine_time({35,21,7,1}, {1,3,5,7}) "The sum is 64*cos(2*pi*t)^7, very flat where it changes its sign";
  Real share[3](each start=0, each fixed=true) "Time at the upper level so far; after one period its share of the period";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={low.y,high.y,few.y,touch.y + nTouch,share[1],share[2],share[3],size(tPair, 1),1e6*(tPair[3] - tPair[2]),tFlat[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(share) = {low.y,high.y,few.y};
  annotation (experiment(StopTime=1.5, Interval=0.0002, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Blocks.Noise.MFBS</code> with <code>Math.max_len_seq__sine_time</code> and <code>Math.cosineSum_signChanges</code>.</p>
<p>x[1], x[2]: level with the default harmonics and the first and third set of weights. x[3]: level with the harmonics 1 and 3 only. All are compared 0 to 0.2 ms before and after some of their changes, in the first and
the second period of 1 s. x[4]: a sum of cosines that touches zero without a change of sign; its level, plus the number of its changes, stays at 1. x[5] to x[7]: time that the first three have spent at the upper level, which is its share of the period at 1.1 s.
x[8], x[9]: number of entries for a sum that rises above zero by only 4e-9 for a very short time, and the length of this time in millionths of the period. x[10]: first change of a sum that is very flat there, within 0.001 of the period.</p>
<p>Status: validated (reference: roots of the sum of cosines, found outside Modelica between 400000 points in a period; those of x[3] are 1/6, 1/4, 1/3, 2/3, 3/4 and 5/6 of the period by hand; x[8] and x[9] from the quadratic equation for the cosine of the angle; x[10] is 1/4).</p>
</html>"));
end MFBS_SwitchTimes;
