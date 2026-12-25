within TRANSFORMTest.Electrical;
model Generator_GridDriven "Generators whose shaft first gives and then takes power"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Electrical.PowerConverters.Generator generator(eta=0.9, nPoles=3);
  TRANSFORM.Electrical.Grid grid(f_nominal=50, Q_nominal=1e6);
  TRANSFORM.Electrical.PowerConverters.Generator_Basic basic(efficiency=0.8, omega_nominal=100);
  TRANSFORM.Electrical.PowerConverters.Generator inertia(eta=0.9, nPoles=2, J=20) "At a frequency that rises";
  TRANSFORM.Electrical.Sources.FrequencySource rising(use_port=true, f_input=40 + 10*time) "Sets the frequency of inertia";
  TRANSFORM.Electrical.PowerConverters.Generator_Basic reversed(efficiency=0.8, omega_nominal=-50) "Turns backwards";
  TRANSFORM.Electrical.PowerConverters.Generator_Basic idle(efficiency=0, omega_nominal=100) "Without electrical power";
  Modelica.Mechanics.Rotational.Sources.Torque torque_inertia "Shaft of inertia";
  Modelica.Mechanics.Rotational.Sources.Torque torque_reversed "Shaft of reversed";
  Modelica.Mechanics.Rotational.Sources.Torque torque_idle "Shaft of idle";
  Modelica.Mechanics.Rotational.Sources.Torque torque "Shaft of generator";
  Modelica.Mechanics.Rotational.Sources.Torque torque_basic "Shaft of basic";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={generator.Q_mech,generator.Q_elec,generator.shaft_rpm,basic.power,inertia.Q_loss,inertia.Q_elec,reversed.power,idle.power})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  torque.tau = 1000 - 2000*time;
  torque_basic.tau = 1000 - 2000*time;
  connect(torque.flange, generator.shaft);
  connect(generator.port, grid.port);
  connect(torque_basic.flange, basic.shaft);
  torque_inertia.tau = 1000 - 2000*time;
  torque_reversed.tau = 1000 - 2000*time;
  torque_idle.tau = 1000 - 2000*time;
  connect(torque_inertia.flange, inertia.shaft);
  connect(inertia.port, rising.port);
  connect(torque_reversed.flange, reversed.shaft);
  connect(torque_idle.flange, idle.shaft);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Generator</code> and <code>Generator_Basic</code>: the torque on the shaft falls from 1000 to -1000 N.m in 1 s, so
that the grid drives the shaft in the second half. The grid has 50 Hz and the generator 3 pole pairs, so it turns at 1000 rpm; <code>Generator_Basic</code>
turns at 100 rad/s.</p>
<p>x[1]: power of the shaft. x[2]: electrical power of <code>Generator</code>, efficiency 0.9. x[3]: its speed. x[4]: electrical power of
<code>Generator_Basic</code>, efficiency 0.8. x[5], x[6]: a <code>Generator</code> with 2 pole pairs
and an inertia of 20 kg.m2, whose frequency rises from 40 to 50 Hz: power that speeds it up, and electrical power. x[7]: a <code>Generator_Basic</code> that
turns backwards at 50 rad/s. x[8]: one with the efficiency 0, which gives and takes no electrical power.</p>
<p>Status: validated (reference: power times efficiency when generating, divided by it when driven, less J*w*dw/dt; synchronous speed 120*f/poles).</p>
</html>"));
end Generator_GridDriven;
