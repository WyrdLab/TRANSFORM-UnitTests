within TRANSFORMTest.HeatAndMassTransfer;
model LumpedWall_HotDefault "Lumped plane walls with their default material, heated above 800 degC"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_noMedia wall(
    th=0.04,
    surfaceArea=0.5,
    T_start=700,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Default properties";
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall wall_material(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_fT_d_7763_cp_fT,
    th=0.025,
    surfaceArea=2,
    exposeState_b=true,
    T_start=850,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "The same properties from the material package";
  BC.Temperature hot[2](T={1800,1650.5});
  BC.Temperature cold(T=1000);
  BC.HeatFlow cooling(Q_flow=-2e5);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={wall.T,wall.port_b.Q_flow,wall_material.port_b.T,wall_material.port_a.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hot[1].port, wall.port_a);
  connect(cold.port, wall.port_b);
  connect(hot[2].port, wall_material.port_a);
  connect(cooling.port, wall_material.port_b);
  annotation (experiment(StopTime=1200, Interval=5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default properties of <code>Volumes.SimpleWall_noMedia</code> and for the material <code>Lambda_fT_d_7763_cp_fT</code>, whose
conductivity falls up to 800 &deg;C and stays constant above.</p>
<p>x[1], x[2]: temperature, and heat flow rate at <code>port_b</code>, of a wall between 1800 and 1000 K that starts at 700 K, with half of the resistance at
each port. x[3], x[4]: temperature, and heat flow rate into <code>port_a</code>, of a wall of the material that starts at 850 K, with 1650.5 K at one port and 200 kW
taken from the other, which has the temperature of the wall. Its conductivity is that at the mean of the two ports.</p>
<p>Status: validated (reference: energy balance of the wall with the published lines of the material, integrated outside Modelica).</p>
</html>"));
end LumpedWall_HotDefault;
