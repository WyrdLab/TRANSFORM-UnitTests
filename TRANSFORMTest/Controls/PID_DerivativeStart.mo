within TRANSFORMTest.Controls;
model PID_DerivativeStart "Controllers with a derivative part start without a jump when no start is asked for"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.SimpleController;
  parameter Real k=2 "Gain of the controllers";
  parameter SI.Time Ti=40 "Integral time";
  parameter SI.Time Td=1 "Derivative time";
  parameter Real slope=0.3 "Rise of the measurement per second";
  Real u_s=500 "Set point";
  Real u_m=499 + slope*time "Measurement";
  TRANSFORM.Controls.LimPID limPID(k=k, Ti=Ti, Td=Td, Nd=8) "Default start";
  TRANSFORM.Controls.LimPID limPD(controllerType=SimpleController.PD, k=k, Td=Td, Nd=8, k_m=0.5, k_s=0.5) "PD controller with factors on the inputs";
  TRANSFORM.Controls.LimPID limPID_given(k=k, Ti=Ti, Td=Td, Nd=8, xd_start=498) "Start of the derivative part given";
  TRANSFORM.Controls.LimPID limPID_noTd(k=k, Ti=Ti, Td=0) "Without a derivative time";
  TRANSFORM.Controls.PID_Control2 pid2(k=k, Ti=Ti, Td=Td, Nd=8) "Default start";
  TRANSFORM.Controls.PID_Control2 pid2_given(k=k, Ti=Ti, Td=Td, Nd=8, derMeas=false, xd_start=0.7) "Derivative of the error, start given";
  TRANSFORM.Controls.LimPID_Hysteresis hysteresis(k=k, Ti=Ti, Td=Td, Nd=8, eOn=0.5, eOff=-20, pre_y_start=true) "On from the start";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={limPID.y,limPD.y,limPID_given.y,limPID_noTd.y,pid2.y,pid2_given.y,hysteresis.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  limPID.u_s = u_s;
  limPID.u_m = u_m;
  limPD.u_s = u_s;
  limPD.u_m = u_m;
  limPID_given.u_s = u_s;
  limPID_given.u_m = u_m;
  limPID_noTd.u_s = u_s;
  limPID_noTd.u_m = u_m;
  pid2.u_s = u_s;
  pid2.u_m = u_m;
  pid2_given.u_s = u_s;
  pid2_given.u_m = u_m;
  hysteresis.u_s = u_s;
  hysteresis.u_m = u_m;
  annotation (experiment(StopTime=3, Interval=0.01, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of the start of controllers with a derivative part and <code>initType = NoInit</code>. The measurement starts at 499, the set point is 500, and the measurement rises by 0.3 per second.</p>
<p>x[1]: <code>LimPID</code>, whose derivative part starts at 0. x[2]: the same as a PD controller with factors of 0.5 on both inputs. x[3]: with <code>xd_start = 498</code>. x[4]: without a derivative time.
x[5]: <code>PID_Control2</code>. x[6]: the same with the derivative of the error and <code>xd_start = 0.7</code>. x[7]: <code>LimPID_Hysteresis</code> that is on from the start.</p>
<p>Status: validated (reference: exact solution of the three parts for a rising measurement, by hand).</p>
</html>"));
end PID_DerivativeStart;
