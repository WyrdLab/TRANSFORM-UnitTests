within TRANSFORMTest.Electrical;
model Battery_Sensors "Battery at its limits of power and energy, with sensors for power and frequency"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_h=1000 "Unit of time";
  Real s=time/t_h "Input, from 0 to 9";
  TRANSFORM.Electrical.Batteries.SimpleBattery battery(
    capacityFrac_start=0.4,
    capacity_max=2000,
    capacity_min=500,
    chargePower_max=2000,
    chargePower_min=300,
    dischargePower_max=1500,
    dischargePower_min=200) annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Modelica.Blocks.Sources.RealExpression setPoint(y=if s < 1 then 5000 elseif s < 1.5 then 800 elseif s < 2 then 250 elseif s < 3 then 1000 elseif s < 5.5 then -4000 elseif s < 5.75 then -150 elseif s < 6 then -250 else -900)
    "Wanted power" annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Electrical.Sensors.PowerSensor power(redeclare function iconUnit = TRANSFORM.Units.Conversions.Functions.Power_W.to_hp)
    "Positive while the battery discharges" annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Electrical.Sensors.FrequencySensor frequency annotation (Placement(transformation(extent={{0,30},{20,50}})));
  TRANSFORM.Electrical.Sources.PowerSource second(use_port=true, W_input=600 - 100*s) "Second supply" annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
  TRANSFORM.Electrical.Sensors.PowerSensor total "Power into the grid" annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Electrical.Sources.FrequencySource grid(use_port=true, f_input=50 - 0.2*s) annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={battery.E/1e6,battery.W,power.y,total.W,frequency.f,battery.f + total.port_a.f})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(setPoint.y, battery.W_setpoint) annotation (Line(points={{-59,0},{-40.8,0}}, color={0,0,127}));
  connect(battery.port, power.port_a) annotation (Line(points={{-20,0},{0,0}}, color={255,0,0}));
  connect(power.port_b, total.port_a) annotation (Line(points={{20,0},{40,0}}, color={255,0,0}));
  connect(frequency.port, power.port_b) annotation (Line(points={{10,30},{30,30},{30,0},{20,0}}, color={255,0,0}));
  connect(second.port, total.port_a) annotation (Line(points={{20,-40},{30,-40},{30,0},{40,0}}, color={255,0,0}));
  connect(total.port_b, grid.port) annotation (Line(points={{60,0},{80,0}}, color={255,0,0}));
  annotation (experiment(StopTime=9000, Interval=20, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Electrical.Batteries.SimpleBattery</code>, <code>Electrical.Sensors.PowerSensor</code> and <code>Electrical.Sensors.FrequencySensor</code>. The battery holds 0.5 to 2 kWh
and starts with 1.1 kWh. The wanted power is above the maximum, between the limits and below the minimum, first for charging and then for discharging; the battery is full at 2840 s and empty at 8500 s.</p>
<p>x[1]: stored energy in MJ. x[2]: power into the battery. x[3]: power out of it as the sensor shows it, in horsepower. x[4]: power into the grid from the battery and a second supply. x[5]: frequency, which
the sensor measures without taking power. x[6]: sum of the frequencies at the battery and at the second power sensor.</p>
<p>Status: validated (reference: energy balance by hand).</p>
</html>"));
end Battery_Sensors;
