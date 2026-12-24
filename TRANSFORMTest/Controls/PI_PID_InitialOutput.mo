within TRANSFORMTest.Controls;
model PI_PID_InitialOutput "Controllers from blocks that start at a given output"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.Init;
  parameter Real y_start=3 "Output at the start";
  TRANSFORM.Controls.PI_Control2 PI(k=2, Ti=4, yb=0.5, initType=Init.InitialOutput, y_start=y_start, u_s=1, u_m=0.2 + 0.1*time);
  TRANSFORM.Controls.PID_Control2 PID(k=2, Ti=4, Td=2, yb=0.5, initType=Init.InitialOutput, y_start=y_start, u_s=1, u_m=0.2 + 0.1*time);
  TRANSFORM.Controls.PID_Control2 PID_error(k=2, directActing=false, derMeas=false, Ti=4, Td=2, initType=Init.InitialOutput, y_start=y_start, u_s=1, u_m=0.2 + 0.1*time);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={PI.y,PID.y,PID_error.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PI_Control2</code> and <code>PID_Control2</code> with <code>initType = InitialOutput</code>: set point 1, measurement
<code>0.2 + 0.1*time</code>, gain 2, integral time 4 s, start of the output at 3.</p>
<p>x[1]: PI controller. x[2]: PID controller with a derivative time of 2 s on the measurement. x[3]: the same on the error, with
<code>directActing = false</code>.</p>
<p>Status: validated (reference: solution of the controller equations by hand; the derivative part starts at 0).</p>
</html>"));
end PI_PID_InitialOutput;
