within TRANSFORMTest.HeatAndMassTransfer;
model LumpedSolids_VariableHeatCapacity "Solid volumes with one temperature whose heat capacity depends on the temperature or on time"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_noMedia wall(
    th=0.01,
    surfaceArea=0.8,
    T_start=300,
    Q_gen=8e4,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Heated inside, default heat capacity";
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume volume(
    nParallel=3,
    V=2e-3,
    d=8000,
    cp=200 + 1.5*volume.T,
    T_start=900,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Cools down, three in parallel";
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume volume_time(
    V=2e-3,
    d=2500,
    cp=800 + 4*time/t_ref,
    Q_gen=7000,
    T_start=350,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Heat capacity that rises with time";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow cooling(Q_flow=-1.5e5);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow insulation[3](each Q_flow=0);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={wall.T,volume.T,volume_time.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(insulation[1].port, wall.port_a);
  connect(insulation[2].port, wall.port_b);
  connect(cooling.port, volume.port);
  connect(insulation[3].port, volume_time.port);
  annotation (experiment(StopTime=150, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the energy balance of <code>Volumes.SimpleWall_noMedia</code> and <code>UnitVolume</code> where the heat capacity is not constant.</p>
<p>x[1]: temperature of a wall that is heated inside, with the default heat capacity, which rises with the temperature. x[2]: temperature of three parallel
volumes that are cooled from 900 K. x[3]: temperature of a heated volume whose heat capacity is given as a function of time.</p>
<p>Status: validated (reference: the heat added equals the mass times the integral of the heat capacity over the temperature, solved by hand; for x[3] the integral of the
heat flow rate over the heat capacity in time).</p>
</html>"));
end LumpedSolids_VariableHeatCapacity;
