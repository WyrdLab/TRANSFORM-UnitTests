within TRANSFORMTest.Fluid.Machines;
model PumpPower_QuadraticEnds
  "Quadratic power characteristic function, read from below its first to past its last flow point"
  extends TRANSFORM.Icons.Example;
  // TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.power_quadraticCurve, called
  // directly for two power curves at V_flow_curve = {0, 1, 1.5} m3/s. The flow is ramped from
  // -0.5 m3/s at 0 s to 2.5 m3/s at 30 s, so it leaves the data at both ends (0 at 5 s, 1.5 at
  // 20 s). Inside the data W is the quadratic through the three points; outside it continues along
  // the quadratic's tangent at the end it leaves; W is not less than 0.
  //   W_a {0.6, 1.25, 1.5} W: rising and concave: 0.225 W at -0.5 m3/s, 1.95 W at 2.5 m3/s.
  //   W_b {0.2, 0.5, 1.2} W: rising and convex, its minimum (0.136 W) at 0.295 m3/s: 0.417 W at
  //   -0.5 m3/s, 2.967 W at 2.5 m3/s.
  //   unitTests.x: the two powers, compared with the baseline.
  // On TRANSFORM main before the curve-end fix, outside the data the line restarted from the
  // lowest or highest W of the data and took the slope of the other end: below 0 both dropped to
  // 0, past 1.5 m3/s W_a jumped from 1.5 to 2.625 W and W_b dropped from 1.2 to 0.55 W.
  // Not checked: V_flow_curve not in rising order, a curve whose line falls below 0.
  parameter SI.VolumeFlowRate V_flow_curve[3] = {0, 1, 1.5} "Flow of the three points";
  parameter SI.Power W_a_curve[3] = {0.6, 1.25, 1.5} "Rising, concave";
  parameter SI.Power W_b_curve[3] = {0.2, 0.5, 1.2} "Rising, convex";

  Modelica.Blocks.Sources.Ramp V_flow(height=3, duration=30, offset=-0.5, startTime=0)
    "Volume flow rate: -0.5 m3/s at 0 s, ramped to 2.5 m3/s at 30 s";

  SI.Power W_a = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.power_quadraticCurve(
    V_flow.y, V_flow_curve, W_a_curve);
  SI.Power W_b = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.power_quadraticCurve(
    V_flow.y, V_flow_curve, W_b_curve);

  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={W_a, W_b})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=30, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the quadratic power characteristic function continues the quadratic through
its three points along the tangent at the end it leaves.</p>
</html>"));
end PumpPower_QuadraticEnds;
