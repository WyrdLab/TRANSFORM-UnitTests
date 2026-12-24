within TRANSFORMTest.Blocks;
model ShapeFactor_Sizes "Signal split over arrays whose shares add up to one only within rounding"
  extends TRANSFORM.Icons.Example;
  constant Real pi=Modelica.Constants.pi;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.Blocks.ShapeFactor seven(n=7) "Equal shares";
  TRANSFORM.Blocks.ShapeFactor fourteen(n=14, dSF={if i == 1 then 0.05*time/t_end elseif i == 14 then -0.05*time/t_end else 0 for i in 1:14}) "Equal shares at the start";
  TRANSFORM.Blocks.ShapeFactor sine(n=4, SF_start={sin(pi*(i - 0.5)/4)/sum(sin(pi*(k - 0.5)/4) for k in 1:4) for i in 1:4}) "Shares of a sine";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={seven.y[7],fourteen.y[1],fourteen.y[14],sine.y[1],sine.y[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  seven.u = 700 + 700*time/t_end;
  fourteen.u = 1400;
  sine.u = 100 - 300*time/t_end;
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ShapeFactor</code> with sizes and shapes whose shares, as rounded numbers, do not add up to exactly 1. The run must not stop.</p>
<p>x[1]: last of 7 equal shares of a rising signal. x[2], x[3]: first and last of 14 shares, which move from the last to the first. x[4], x[5]: outer and inner share of a sine shape.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end ShapeFactor_Sizes;
