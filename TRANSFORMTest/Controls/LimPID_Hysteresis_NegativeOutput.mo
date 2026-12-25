within TRANSFORMTest.Controls;
model LimPID_Hysteresis_NegativeOutput "On-off PID controllers with a negative gain that heat with a negative output"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.SimpleController;
  parameter SI.Temperature T_set=310 "Set point";
  parameter SI.HeatCapacity C=5000 "Heat capacity of each volume";
  parameter SI.ThermalConductance K=10 "To the surroundings";
  parameter SI.Power Q_unit=20 "Heat per unit of output";
  SI.Temperature T_ambient=if time < 2000 then 307 elseif time < 4000 then 315 else 304 "Surroundings";
  SI.Temperature T[2](each start=312, each fixed=true) "Temperatures of the two volumes";
  TRANSFORM.Controls.LimPID_Hysteresis heating(controllerType=SimpleController.P, k=-1, yMin=-2.1, yMax=0, eOn=1, eOff=-1)
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Controls.LimPID_HysteresisTimer heating_timer(controllerType=SimpleController.P, k=-1, yMin=-2.1, yMax=0, eOn=1, eOff=-1, minOffTime=1000)
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  Modelica.Blocks.Sources.Constant setPoint(k=T_set)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Sources.RealExpression measurement[2](y=T)
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={T[1],heating.y,T[2],heating_timer.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  C*der(T) = {K*(T_ambient - T[1]) - Q_unit*heating.y,K*(T_ambient - T[2]) - Q_unit*heating_timer.y};
  connect(setPoint.y, heating.u_s) annotation (Line(points={{-59,0},{-40,0},{-40,30},{-12,30}}, color={0,0,127}));
  connect(setPoint.y, heating_timer.u_s) annotation (Line(points={{-59,0},{-40,0},{-40,-30},{-12,-30}}, color={0,0,127}));
  connect(measurement[1].y, heating.u_m) annotation (Line(points={{-59,-80},{-30,-80},{-30,10},{0,10},{0,18}}, color={0,0,127}));
  connect(measurement[2].y, heating_timer.u_m) annotation (Line(points={{-59,-80},{0,-80},{0,-42}}, color={0,0,127}));
  annotation (experiment(StopTime=6000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>LimPID_Hysteresis</code> and <code>LimPID_HysteresisTimer</code> with a negative gain and limits of -2.1 and 0: two volumes that start at 312 K are kept near 310 K by a
heater whose heat counts as negative output, while the surroundings are at 307, then 315, then 304 K.</p>
<p>x[1], x[2]: temperature and output with <code>LimPID_Hysteresis</code>, on from 309 K until 311 K. x[3], x[4]: the same with <code>LimPID_HysteresisTimer</code>, which may switch on after 1000 s at the
earliest, so that it starts at the limit of its output.</p>
<p>Status: validated (reference: the heat balances integrated outside Modelica between the times of switching).</p>
</html>"));
end LimPID_Hysteresis_NegativeOutput;
