within TRANSFORMTest.Controls;
model P_PI_TankLevel "Proportional and PI controllers on ramps, and a tank with on-off drain"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.Init;
  parameter SI.Time t_unit=1;
  parameter SI.Area crossArea=2 "Tank";
  parameter SI.VolumeFlowRate V_flow_in=0.1 "Flow into the tank";
  TRANSFORM.Controls.P_Control P(directActing=false, k=2, yb=1, k_s=0.5, k_m=3);
  TRANSFORM.Controls.P_Control2 P2(directActing=false, k=2, yb=1, k_s=0.5, k_m=3) "Same settings";
  TRANSFORM.Controls.PI_Control PI(
    k=3,
    Ti=40,
    yb=0.5,
    k_s=0.5,
    k_m=3,
    initType=Init.InitialOutput,
    y_start=5) "Starts at a given output";
  TRANSFORM.Controls.PI_Control PI_reverse(
    directActing=false,
    k=1.5,
    Ti=25,
    yb=-1,
    initType=Init.InitialState,
    x_start=20) "Starts at a given integral";
  TRANSFORM.Controls.TankLevelControl control(
    level_max=3,
    level_min=1,
    level=level,
    drainRate_active=0.3,
    drainRate_nonActive=0.02) "Drain rate in m3/s";
  SI.Length level(start=2, fixed=true) "Level in the tank";
  Real u_s=4 - 0.05*time/t_unit "Set point";
  Real u_m=0.2 + 0.01*time/t_unit "Measurement";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={P.y,P2.y,PI.y,PI_reverse.y,level,control.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  parameter SI.VolumeFlowRate V_flow_unit=1;
equation
  P.u_s = u_s;
  P.u_m = u_m;
  P2.u_s = u_s;
  P2.u_m = u_m;
  PI.u_s = u_s;
  PI.u_m = u_m;
  PI_reverse.u_s = u_s;
  PI_reverse.u_m = u_m;
  crossArea*der(level) = V_flow_in - control.y*V_flow_unit;
  annotation (experiment(StopTime=120, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>P_Control</code>, <code>P_Control2</code>, <code>PI_Control</code> and <code>TankLevelControl</code> of
<code>TRANSFORM.Controls</code>. The set point falls and the measurement rises, both steadily, with factors on both; the error changes its sign.</p>
<p>x[1], x[2]: the two proportional controllers. x[3]: PI controller that starts at an output of 5. x[4]: PI controller whose output falls with the error and
that starts at a given integral. x[5], x[6]: level of a tank and flow out of it; the drain opens at 3 m and closes at 1 m.</p>
<p>Status: validated (reference: the exact solutions for ramps, a parabola for the PI controllers and straight lines for the level, by hand).</p>
</html>"));
end P_PI_TankLevel;
