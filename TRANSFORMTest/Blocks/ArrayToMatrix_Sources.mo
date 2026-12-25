within TRANSFORMTest.Blocks;
model ArrayToMatrix_Sources
  "Matrices that are not square, falling and degenerate eased ramps, and a pulsed sine with a phase"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Blocks.ArrayToMatrix wide(n=6, nrows=2, ncolumns=3, u={10,20,30,40,50,60});
  TRANSFORM.Blocks.ArrayToMatrix tall(n=6, nrows=3, ncolumns=2, u={10,20,30,40,50,60});
  TRANSFORM.Blocks.Sources.EasingRamp down(height=-2, duration=0.4, curvature=0.6, offset=5, startTime=0.2);
  TRANSFORM.Blocks.Sources.EasingRamp down_slope(height=-0.3, duration=0.4, curvature=0.5, offset=5, startTime=0.2, use_RampSlope=true);
  TRANSFORM.Blocks.Sources.EasingRamp flat(height=0, duration=0.4, offset=7, startTime=0.2);
  TRANSFORM.Blocks.Sources.EasingRamp step(height=3, duration=0, offset=1, startTime=0.405);
  TRANSFORM.Blocks.Sources.PulseSine pulse(amplitude=2, f=1, phase=Modelica.Constants.pi/3, offset=0.5, startTime=0.1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={wide.y[2, 1],wide.y[2, 3],tall.y[3, 1],down.y,down_slope.y,flat.y,step.y,pulse.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Blocks.ArrayToMatrix</code>, <code>Blocks.Sources.EasingRamp</code> and <code>Blocks.Sources.PulseSine</code>.</p>
<p>x[1] to x[3]: elements of a 2 x 3 and a 3 x 2 matrix made from 10, 20, ... 60. x[4], x[5]: ramps with rounded corners that fall by 2 and by 0.3, the
second with <code>use_RampSlope = true</code>. x[6]: ramp of height 0. x[7]: ramp of duration 0, a step. x[8]: half waves of a sine that starts at a
phase of 60 deg.</p>
<p>Status: validated (reference: circle arcs and tangents by hand, and the sine).</p>
</html>"));
end ArrayToMatrix_Sources;
