within TRANSFORMTest.Controls;
model LimPID_Hysteresis_Direction "On-off PID controllers for a device that lowers the measurement"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.SimpleController;
  parameter SI.Time period=10 "Period of the measurement";
  Real e=0.3 + 2*sin(2*Modelica.Constants.pi*time/period) "Measurement less set point";
  TRANSFORM.Controls.LimPID_Hysteresis cooling(controllerType=SimpleController.P, k=3, directActing=false, yMax=50, eOn=1.2, eOff=-0.4)
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Controls.LimPID_HysteresisTimer cooling_timer(controllerType=SimpleController.P, k=3, directActing=false, yMax=50, eOn=1.2, eOff=-0.4, minOffTime=5.4)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Controls.LimPID_Hysteresis heating(controllerType=SimpleController.P, k=2, yMax=50, eOn=1.2, eOff=-0.4)
    "On while the measurement is below the set point"
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  Modelica.Blocks.Sources.Constant setPoint(k=20)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Sources.RealExpression measurement(y=20 + e)
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  Real Y[3](each start=0, each fixed=true) "Integrals of the outputs";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x=cat(1, Y, {cooling_timer.y}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(Y) = {cooling.y,cooling_timer.y,heating.y};
  connect(setPoint.y, cooling.u_s) annotation (Line(points={{-59,0},{-40,0},{-40,50},{-12,50}}, color={0,0,127}));
  connect(setPoint.y, cooling_timer.u_s) annotation (Line(points={{-59,0},{-12,0}}, color={0,0,127}));
  connect(setPoint.y, heating.u_s) annotation (Line(points={{-59,0},{-40,0},{-40,-50},{-12,-50}}, color={0,0,127}));
  connect(measurement.y, cooling.u_m) annotation (Line(points={{-59,-80},{-30,-80},{-30,30},{0,30},{0,38}}, color={0,0,127}));
  connect(measurement.y, cooling_timer.u_m) annotation (Line(points={{-59,-80},{-30,-80},{-30,-20},{0,-20},{0,-12}}, color={0,0,127}));
  connect(measurement.y, heating.u_m) annotation (Line(points={{-59,-80},{0,-80},{0,-62}}, color={0,0,127}));
  annotation (experiment(StopTime=25, Interval=0.05, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the switching of <code>LimPID_Hysteresis</code> and <code>LimPID_HysteresisTimer</code>: a measurement that swings around the set point, from 1.7 below to 2.3
above it, in 10 s.</p>
<p>x[1]: integral of the output of a P controller with <code>directActing = false</code>, as for a cooler, which is on from 1.2 above the set point until the measurement is 0.4 below it. x[2]: the same with at least 5.4 s
off, which delays every start. x[3]: the integral of a controller with <code>directActing = true</code>, on from 1.2 below the set point until 0.4 above it. x[4]: output of the controller of x[2].</p>
<p>Status: validated (reference: the times of switching and the integrals of the sine between them, by hand).</p>
</html>"));
end LimPID_Hysteresis_Direction;
