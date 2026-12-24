within TRANSFORMTest.Electrical;
model Generator_GridDriven "Generators whose shaft first gives and then takes power"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Electrical.PowerConverters.Generator generator(eta=0.9, nPoles=3);
  TRANSFORM.Electrical.Grid grid(f_nominal=50, Q_nominal=1e6);
  TRANSFORM.Electrical.PowerConverters.Generator_Basic basic(efficiency=0.8, omega_nominal=100);
  Modelica.Mechanics.Rotational.Sources.Torque torque "Shaft of generator";
  Modelica.Mechanics.Rotational.Sources.Torque torque_basic "Shaft of basic";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={generator.Q_mech,generator.Q_elec,generator.shaft_rpm,basic.power})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  torque.tau = 1000 - 2000*time;
  torque_basic.tau = 1000 - 2000*time;
  connect(torque.flange, generator.shaft);
  connect(generator.port, grid.port);
  connect(torque_basic.flange, basic.shaft);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Generator</code> and <code>Generator_Basic</code>: the torque on the shaft falls from 1000 to -1000 N.m in 1 s, so
that the grid drives the shaft in the second half. The grid has 50 Hz and the generator 3 pole pairs, so it turns at 1000 rpm; <code>Generator_Basic</code>
turns at 100 rad/s.</p>
<p>x[1]: power of the shaft. x[2]: electrical power of <code>Generator</code>, efficiency 0.9. x[3]: its speed. x[4]: electrical power of
<code>Generator_Basic</code>, efficiency 0.8.</p>
<p>Status: validated (reference: power times efficiency when generating, divided by it when driven; synchronous speed 120*f/poles).</p>
</html>"));
end Generator_GridDriven;
