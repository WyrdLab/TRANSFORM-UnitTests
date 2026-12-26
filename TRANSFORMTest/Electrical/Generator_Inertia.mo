within TRANSFORMTest.Electrical;
model Generator_Inertia "Generators with an inertia at a grid with and without droop, and alone with a load"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Electrical.PowerConverters.Generator stiff(eta=0.95, nPoles=3, J=400, f_start=50) "At a grid of fixed frequency";
  TRANSFORM.Electrical.Grid stiffGrid(f_nominal=50, Q_nominal=2e7);
  TRANSFORM.Electrical.PowerConverters.Generator soft(eta=0.9, nPoles=1, J=300, f_start=49,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "At a grid with droop";
  TRANSFORM.Electrical.Grid softGrid(f_nominal=50, Q_nominal=5e6, droop=0.04);
  TRANSFORM.Electrical.PowerConverters.Generator noInertia(eta=0.8, nPoles=4, J=5000,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Inertia neglected, at a frequency that rises";
  TRANSFORM.Electrical.Sources.FrequencySource rising(use_port=true, f_input=48 + 2*time);
  TRANSFORM.Electrical.PowerConverters.Generator island(eta=0.85, nPoles=2, J=300, f_start=45,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Alone with a load";
  TRANSFORM.Electrical.Sources.PowerSource load(W=-3.4e5);
  TRANSFORM.Electrical.PowerConverters.Generator driven(eta=0.97) "With the inertia in a rotor on the shaft, start as given by default";
  Modelica.Mechanics.Rotational.Components.Inertia rotor(J=250) "Rotor without a start value of its own";
  TRANSFORM.Electrical.Grid driven_grid(f_nominal=58, Q_nominal=4e6, droop=0.03);
  Modelica.Mechanics.Rotational.Sources.Torque torque_stiff "Shaft of stiff";
  Modelica.Mechanics.Rotational.Sources.Torque torque_soft "Shaft of soft";
  Modelica.Mechanics.Rotational.Sources.Torque torque_noInertia "Shaft of noInertia";
  Modelica.Mechanics.Rotational.Sources.Torque torque_island "Shaft of island";
  Modelica.Mechanics.Rotational.Sources.Torque torque_driven "Shaft of driven";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={stiff.Q_elec,soft.Q_elec,soft.f,noInertia.Q_elec,island.f,driven.Q_elec})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  torque_stiff.tau = 50000*(1 + time);
  torque_soft.tau = 9000;
  torque_noInertia.tau = 6000;
  torque_island.tau = 6.0e5/island.omega_m;
  torque_driven.tau = 7000;
  connect(torque_stiff.flange, stiff.shaft);
  connect(stiff.port, stiffGrid.port);
  connect(torque_soft.flange, soft.shaft);
  connect(soft.port, softGrid.port);
  connect(torque_noInertia.flange, noInertia.shaft);
  connect(noInertia.port, rising.port);
  connect(torque_island.flange, island.shaft);
  connect(island.port, load.port);
  connect(torque_driven.flange, rotor.flange_a);
  connect(rotor.flange_b, driven.shaft);
  connect(driven.port, driven_grid.port);
  annotation (experiment(StopTime=2, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the inertia of <code>Generator</code> and its choices of <code>momentumDynamics</code>, and for <code>Grid</code> with and without droop.</p>
<p>x[1]: electrical power at a grid without droop (default), 50 Hz and 3 pole pairs: the speed is fixed, so the inertia takes no power and <code>Q_elec = eta*tau*omega</code> while the
torque rises. x[2], x[3]: electrical power and frequency at a grid with a droop of 4 %, from a start at 49 Hz. x[4]: electrical power at a frequency that rises, with the inertia neglected (<code>SteadyState</code>).
x[5]: frequency of a machine that gets 600 kW and gives 340 kW at the efficiency 0.85, from a start at 45 Hz: the remaining 200 kW speed up its 300 kg.m2.
x[6]: electrical power of a machine whose inertia is a rotor on its shaft, at a grid of 58 Hz with a droop of 3 %; it starts at its <code>f_start</code> of 60 Hz.</p>
<p>Status: validated (reference: x[1], x[4], x[5] by hand, x[2], x[3] and x[6] from an integration of <code>J*domega/dt = tau - W/(eta*omega)</code> in Python, with <code>eta*W</code> for <code>W/eta</code> while the machine takes power).</p>
</html>"));
end Generator_Inertia;
