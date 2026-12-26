within TRANSFORMTest.Controls;
model Integral_StartAndOff "Integral parts that start at a given value, and that wait while the controller is off"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.SimpleController;
  Real u_m=if time < 100 then 90 else 70 "Measurement of the on-off controllers";
  TRANSFORM.Controls.LimPID_Hysteresis hysteresis(controllerType=SimpleController.PI, k=2, Ti=50, k_s=1/80, k_m=1/100, yb=0.1, yMax=1000, eOn=5, u_s=80, u_m=u_m);
  TRANSFORM.Controls.LimPID_HysteresisTimer timer(controllerType=SimpleController.PI, k=3, Ti=40, k_s=1/75, k_m=1/90, yMax=1000, eOn=4, minOffTime=20, u_s=75, u_m=u_m);
  TRANSFORM.Controls.LimPID_Hysteresis hysteresis_0(controllerType=SimpleController.PI, k=2, Ti=50, k_s=0, k_m=1/100, yMax=1000, eOn=5, u_s=80, u_m=u_m) "Factor 0 on the set point";
  TRANSFORM.Controls.LimPID_HysteresisTimer timer_0(controllerType=SimpleController.PI, k=3, Ti=40, k_s=0, k_m=1/90, yMax=1000, eOn=4, minOffTime=20, u_s=75, u_m=u_m) "Factor 0 on the set point";
  TRANSFORM.Controls.PI_Control2 PI(k=3, Ti=40, yb=0.5, xi_start=1.5, u_s=1, u_m=0.8);
  TRANSFORM.Controls.PID_Control2 PID(k=2, Ti=80, Td=5, directActing=false, xi_start=-0.7, xd_start=1.2, u_s=1, u_m=1.2);
  TRANSFORM.Obsolete.Controls.LimPIDold old(controllerType=SimpleController.PI, k=1.5, Ti=30, xi_start=0.8, yMax=100, u_s=1, u_m=0.9);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={hysteresis.y,timer.y,PI.y,PID.y,old.y,hysteresis_0.y,timer_0.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the integral part of <code>LimPID_Hysteresis</code>, <code>LimPID_HysteresisTimer</code>, <code>PI_Control2</code>, <code>PID_Control2</code> and <code>LimPIDold</code>.</p>
<p>x[1], x[2]: outputs of on-off PI controllers with different factors <code>k_s</code> and <code>k_m</code>. The measurement keeps them off for 100 s; then they switch on, and the integral starts from zero.
x[3] to x[5]: outputs with <code>initType = NoInit</code> (default), a given <code>xi_start</code> and a constant control error. x[6], x[7]: as x[1] and x[2] with <code>k_s = 0</code>.</p>
<p>Status: validated (reference: <code>y = yb + Kc*(e + I0 + e*t/Ti)</code>, with <code>t</code> the time that the controller is on, by hand).</p>
</html>"));
end Integral_StartAndOff;
