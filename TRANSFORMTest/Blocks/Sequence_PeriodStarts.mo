within TRANSFORMTest.Blocks;
model Sequence_PeriodStarts "Test signals over many periods, and with a start time before the start of the run"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Blocks.Noise.MFBS many(
    period=0.3,
    bias=0.2,
    weights={1,0.5},
    harmonics={1,3}) "100 periods" annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  TRANSFORM.Blocks.Noise.MFBS short(
    period=0.1,
    startTime=0.3,
    weights={1,0.5},
    harmonics={1,3}) "297 periods" annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Blocks.Noise.MFBS early(
    amplitude=2,
    period=0.3,
    offset=0.5,
    startTime=-0.73,
    bias=0.25,
    weights={1,0.5},
    harmonics={1,3}) "The run begins in the third period" annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Blocks.Noise.MFBS early_whole(
    period=0.1,
    startTime=-4.3,
    weights={1,0.5},
    harmonics={1,3}) "The run begins with a period" annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Blocks.Noise.PRBS binary(
    amplitude=2,
    freqHz=2,
    startTime=-1.3,
    bias=-0.5) "The run begins in the third step" annotation (Placement(transformation(extent={{0,60},{20,80}})));
  TRANSFORM.Blocks.Noise.PRBS binary_whole(freqHz=5.6, startTime=-11.25) "The run begins with the 64th step" annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Blocks.Noise.PRTS ternary(
    freqHz=2,
    offset=-1,
    startTime=-14.8,
    bias=0.25) "The run begins in the 30th step, the fourth of the second sequence" annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  TRANSFORM.Blocks.Noise.PRTS ternary_whole(freqHz=12.5, startTime=-2.32) "The run begins with the 30th step" annotation (Placement(transformation(extent={{0,-60},{20,-40}})));
  Real area_many(start=0, fixed=true) "Integral of the signal many";
  Real area_short(start=0, fixed=true) "Integral of the signal short";
  TRANSFORM.Blocks.Noise.MFBS on_change(
    period=1,
    startTime=-1.25,
    weights={1,0.5},
    harmonics={1,3}) "The run begins with a change of level" annotation (Placement(transformation(extent={{40,60},{60,80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={area_many,area_short,early.y,early_whole.y,binary.y,binary_whole.y,ternary.y,ternary_whole.y,on_change.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(area_many) = many.y;
  der(area_short) = short.y;
  annotation (experiment(StopTime=30, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Blocks.Noise.MFBS</code>, <code>PRBS</code> and <code>PRTS</code>.</p>
<p>x[1], x[2]: integrals of two signals with many periods. They move when a period begins with the wrong level, even if this occurs only in some periods. x[3] to x[9]: signals whose <code>startTime</code> lies before the start of the run.
They must have the level that belongs to the time since <code>startTime</code> from the beginning. In x[4], x[6] and x[8] the run begins together with a period or a step, where the number of periods or steps is not a whole number after rounding. In x[9] it begins with a change of level within a period.</p>
<p>Status: validated (reference: by hand from the changes at 1/6, 1/4, 1/3, 2/3, 3/4 and 5/6 of the period for <code>MFBS</code>; division of polynomials with coefficients 0 and 1 for <code>PRBS</code> and the recurrence modulo 3 for <code>PRTS</code>, calculated outside Modelica).</p>
</html>"));
end Sequence_PeriodStarts;
