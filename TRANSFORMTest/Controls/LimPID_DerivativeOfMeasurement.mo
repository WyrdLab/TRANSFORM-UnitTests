within TRANSFORMTest.Controls;
model LimPID_DerivativeOfMeasurement
  "PID controllers with the derivative of the measurement, against the Modelica Standard Library's"
  extends TRANSFORM.Icons.Example;
  // Six loops with the same tuning, set point step (1 s) and load step (40 s) on the plant
  // 1/((10 s + 1)(2 s + 1)). With derMeas = true (the default) the derivative part is
  // -Td*d(u_m)/dt, which is what Modelica.Blocks.Continuous.LimPID does with wd = 0, so all
  // measurements must be the same. wd = 1 is set in loop 1, where it must have no effect. Loop 5
  // has a negative gain and a plant that lowers the measurement. The hysteresis controllers stay
  // on: their thresholds are far below any control error here.
  import Modelica.Blocks.Types.Init;
  parameter Real k=5 "Gain";
  parameter SI.Time Ti=10 "Integral time";
  parameter SI.Time Td=1.5 "Derivative time";
  TRANSFORM.Controls.LimPID c1(k=k, Ti=Ti, Td=Td, wd=1, yMax=1e3, initType=Init.InitialState)
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  TRANSFORM.Controls.LimPIDold c2(k=k, Ti=Ti, Td=Td, yMax=1e3, initType=Init.InitialState)
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  TRANSFORM.Controls.LimPID_Hysteresis c3(k=k, Ti=Ti, Td=Td, yMax=1e3, yMin=-1e3,
    initType=Init.InitialState, eOn=-100, eOff=-200, pre_y_start=true)
    annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  TRANSFORM.Controls.LimPID_HysteresisTimer c4(k=k, Ti=Ti, Td=Td, yMax=1e3, yMin=-1e3,
    initType=Init.InitialState, eOn=-100, eOff=-200, pre_y_start=true, minOffTime=0)
    annotation (Placement(transformation(extent={{-40,-30},{-20,-10}})));
  TRANSFORM.Controls.LimPID c5(k=-k, Ti=Ti, Td=Td, yMax=1e3, initType=Init.InitialState)
    "Negative gain"
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  Modelica.Blocks.Continuous.LimPID ref(k=k, Ti=Ti, Td=Td, yMax=1e3, initType=Init.InitialState)
    "Reference, wd = 0"
    annotation (Placement(transformation(extent={{-40,-90},{-20,-70}})));
  Modelica.Blocks.Math.Add load[6](k1={1,1,1,1,-1,1}) "Controller output and load"
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  Modelica.Blocks.Continuous.TransferFunction plant[6](each b={1}, each a={20,12,1},
    each initType=Init.InitialState)
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  Modelica.Blocks.Sources.Step setPoint(startTime=1)
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  Modelica.Blocks.Sources.Step loadStep(height=-2, startTime=40)
    annotation (Placement(transformation(extent={{-90,-90},{-70,-70}})));
  Real gap(start=0, fixed=true)
    "Integral of the squared differences between the measurements and the reference";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x=cat(1, plant[1:5].y, {gap}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(gap) = sum((plant[i].y - plant[6].y)^2 for i in 1:5);
  connect(setPoint.y, c1.u_s) annotation (Line(points={{-69,0},{-56,0},{-56,70},{-42,70}}, color={0,0,127}));
  connect(setPoint.y, c2.u_s) annotation (Line(points={{-69,0},{-56,0},{-56,40},{-42,40}}, color={0,0,127}));
  connect(setPoint.y, c3.u_s) annotation (Line(points={{-69,0},{-56,0},{-56,10},{-42,10}}, color={0,0,127}));
  connect(setPoint.y, c4.u_s) annotation (Line(points={{-69,0},{-56,0},{-56,-20},{-42,-20}}, color={0,0,127}));
  connect(setPoint.y, c5.u_s) annotation (Line(points={{-69,0},{-56,0},{-56,-50},{-42,-50}}, color={0,0,127}));
  connect(setPoint.y, ref.u_s) annotation (Line(points={{-69,0},{-56,0},{-56,-80},{-42,-80}}, color={0,0,127}));
  connect(c1.y, load[1].u1) annotation (Line(points={{-19,70},{-10,70},{-10,6},{-2,6}}, color={0,0,127}));
  connect(c2.y, load[2].u1) annotation (Line(points={{-19,40},{-10,40},{-10,6},{-2,6}}, color={0,0,127}));
  connect(c3.y, load[3].u1) annotation (Line(points={{-19,10},{-10,10},{-10,6},{-2,6}}, color={0,0,127}));
  connect(c4.y, load[4].u1) annotation (Line(points={{-19,-20},{-10,-20},{-10,6},{-2,6}}, color={0,0,127}));
  connect(c5.y, load[5].u1) annotation (Line(points={{-19,-50},{-10,-50},{-10,6},{-2,6}}, color={0,0,127}));
  connect(ref.y, load[6].u1) annotation (Line(points={{-19,-80},{-10,-80},{-10,6},{-2,6}}, color={0,0,127}));
  for i in 1:6 loop
    connect(loadStep.y, load[i].u2) annotation (Line(points={{-69,-80},{-62,-80},{-62,-96},{-6,-96},{-6,-6},{-2,-6}}, color={0,0,127}));
  end for;
  connect(load.y, plant.u) annotation (Line(points={{21,0},{38,0}}, color={0,0,127}));
  connect(plant[1].y, c1.u_m) annotation (Line(points={{61,0},{70,0},{70,54},{-30,54},{-30,58}}, color={0,0,127}));
  connect(plant[2].y, c2.u_m) annotation (Line(points={{61,0},{70,0},{70,24},{-30,24},{-30,28}}, color={0,0,127}));
  connect(plant[3].y, c3.u_m) annotation (Line(points={{61,0},{70,0},{70,-6},{-30,-6},{-30,-2}}, color={0,0,127}));
  connect(plant[4].y, c4.u_m) annotation (Line(points={{61,0},{70,0},{70,-36},{-30,-36},{-30,-32}}, color={0,0,127}));
  connect(plant[5].y, c5.u_m) annotation (Line(points={{61,0},{70,0},{70,-66},{-30,-66},{-30,-62}}, color={0,0,127}));
  connect(plant[6].y, ref.u_m) annotation (Line(points={{61,0},{70,0},{70,-98},{-30,-98},{-30,-92}}, color={0,0,127}));
  annotation (experiment(StopTime=80, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: with <code>derMeas = true</code> the PID controllers of
<code>TRANSFORM.Controls</code> act on the derivative of the measurement as
<code>Modelica.Blocks.Continuous.LimPID</code> does with <code>wd = 0</code>, for a positive and a
negative gain.</p>
</html>"));
end LimPID_DerivativeOfMeasurement;
