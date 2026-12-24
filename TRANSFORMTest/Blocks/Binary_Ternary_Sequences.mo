within TRANSFORMTest.Blocks;
model Binary_Ternary_Sequences "Signals with two and three levels for exciting a system, over more than one period"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Blocks.Noise.PRBS binary(
    amplitude=2,
    freqHz=2.5,
    offset=1.5,
    startTime=0.3,
    bias=-0.5,
    nBits=4,
    seed={0,1,1,0}) "15 steps of 0.4 s, centered on the offset" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Blocks.Noise.PRTS ternary(
    amplitude=3,
    freqHz=5,
    offset=-1,
    startTime=0.3,
    bias=0.25) "26 steps of 0.2 s" annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.Blocks.Noise.MFBS cosines(
    amplitude=2,
    period=6.4,
    offset=0.5,
    startTime=0.3,
    bias=0.3,
    weights={1,0.8,-0.5,0.05},
    harmonics={1,3,8,30}) "Sign of a sum of four cosines" annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Blocks.Noise.PRBS bits2(
    nBits=2,
    freqHz=1,
    startTime=100) "Only its sequence of 3 values is used" annotation (Placement(transformation(extent={{0,60},{20,80}})));
  TRANSFORM.Blocks.Noise.PRBS bits3(
    nBits=3,
    freqHz=1,
    startTime=100) "Only its sequence of 7 values is used" annotation (Placement(transformation(extent={{0,40},{20,60}})));
  TRANSFORM.Blocks.Noise.PRBS bits5(
    nBits=5,
    freqHz=1,
    startTime=100) "Only its sequence of 31 values is used" annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Blocks.Noise.PRBS bits6(
    nBits=6,
    freqHz=1,
    startTime=100) "Only its sequence of 63 values is used" annotation (Placement(transformation(extent={{0,0},{20,20}})));
  TRANSFORM.Blocks.Noise.PRBS bits7(
    nBits=7,
    freqHz=1,
    startTime=100) "Only its sequence of 127 values is used" annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  TRANSFORM.Blocks.Noise.PRBS bits8(
    nBits=8,
    freqHz=1,
    startTime=100) "Only its sequence of 255 values is used" annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  TRANSFORM.Blocks.Noise.PRBS bits9(
    nBits=9,
    freqHz=1,
    startTime=100) "Only its sequence of 511 values is used" annotation (Placement(transformation(extent={{0,-60},{20,-40}})));
  TRANSFORM.Blocks.Noise.PRBS bits10(
    nBits=10,
    freqHz=1,
    startTime=100) "Only its sequence of 1023 values is used" annotation (Placement(transformation(extent={{0,-80},{20,-60}})));
  final parameter Real ones[8]={sum(bits2.mls),sum(bits3.mls),sum(bits5.mls),sum(bits6.mls),sum(bits7.mls),sum(bits8.mls),sum(bits9.mls),sum(bits10.mls)} "Number of ones in each sequence";
  final parameter Real pairs[8]={
      sum(bits2.mls[j]*bits2.mls[mod(j + 2, 3) + 1] for j in 1:3),
      sum(bits3.mls[j]*bits3.mls[mod(j + 2, 7) + 1] for j in 1:7),
      sum(bits5.mls[j]*bits5.mls[mod(j + 2, 31) + 1] for j in 1:31),
      sum(bits6.mls[j]*bits6.mls[mod(j + 2, 63) + 1] for j in 1:63),
      sum(bits7.mls[j]*bits7.mls[mod(j + 2, 127) + 1] for j in 1:127),
      sum(bits8.mls[j]*bits8.mls[mod(j + 2, 255) + 1] for j in 1:255),
      sum(bits9.mls[j]*bits9.mls[mod(j + 2, 511) + 1] for j in 1:511),
      sum(bits10.mls[j]*bits10.mls[mod(j + 2, 1023) + 1] for j in 1:1023)} "Number of ones with another one three steps later";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={binary.y,ternary.y,cosines.y,ones*{2.0^(-i) for i in 1:8},pairs*{2.0^(-i) for i in 1:8}})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=15, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Blocks.Noise.PRBS</code> with <code>Math.max_len_seq</code>, <code>Blocks.Noise.PRTS</code> and <code>Blocks.Noise.MFBS</code>.</p>
<p>x[1]: binary sequence of 15 steps with own start values, centered on its offset, two and a half times in a row. x[2]: ternary sequence of 26 steps with a bias, nearly three times. x[3]: signal that changes its level where
a sum of four cosines changes its sign, more than two periods. All three are equal to their offset until 0.3 s. x[4], x[5]: sums over the sequences of 2, 3 and 5 to 10 bits with the default generators, each divided by a power of two:
the number of ones, and the number of ones with another one three steps later. A generator that repeats too soon changes them.</p>
<p>Status: validated (reference: division of polynomials with coefficients 0 and 1 for x[1], the recurrence modulo 3 for x[2], the sign of the sum of cosines for x[3], calculated outside Modelica; for x[4] and x[5]
the known counts of a sequence of maximum length, 2^(n-1) and 2^(n-2), and 2 of 3 values for two bits).</p>
</html>"));
end Binary_Ternary_Sequences;
