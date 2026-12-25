within TRANSFORMTest.Blocks;
model EasingRamp_Sizes "Eased ramps much higher or much lower than their duration"
  extends TRANSFORM.Icons.Example;
  parameter Real[6] height={-200,-1e5,900,1e-6,-3,1} "Heights";
  parameter SI.Time[6] duration={10,10,10,10,4,2} "Durations";
  parameter Real[6] curvature={0.5,0.5,0.5,0.5,0.95,0.8} "Curvatures";
  TRANSFORM.Blocks.Sources.EasingRamp ramp[6](height=height, duration=duration, curvature=curvature, each startTime=1);
  TRANSFORM.Blocks.Sources.EasingRamp slope(height=-1e4, duration=10, startTime=1, use_RampSlope=true);
  TRANSFORM.Blocks.Sources.EasingRamp round(height=-5, duration=10, curvature=6, startTime=1, use_RampSlope=true) "Rounder than fits: two arcs that meet in the middle";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x=cat(1, {ramp[i].y/height[i] for i in 1:6}, {slope.y/1e4,round.y}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=12, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Blocks.Sources.EasingRamp</code> with heights from 1e-6 to 1e5 in 2 to 10 s, up and down.</p>
<p>x[1] to x[6]: ramps with the given duration, divided by their height. x[7]: a ramp with <code>use_RampSlope = true</code> that falls by 1e4, divided by
1e4. x[8]: a ramp with <code>use_RampSlope = true</code> and a curvature so large that only the two arcs remain, not divided.</p>
<p>Status: validated (reference: circle arcs and the line that touches both, by hand).</p>
</html>"));
end EasingRamp_Sizes;
