within TRANSFORMTest.HeatAndMassTransfer;
model LumpedWall_GivenProperties "Lumped plane walls with their properties as inputs, and a volume that releases a substance"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  parameter SI.Time t_end=300 "Length of the run";
  model Wall = TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_noMedia (
      th=0.04,
      surfaceArea=0.5,
      d=2000,
      cp=900,
      lambda=15,
      T_start=300,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  Wall wall(Q_gen=1500) "Resistance on both sides";
  Wall wall_a(exposeState_a=true) "Port a at the temperature of the wall";
  Wall wall_b(exposeState_b=true) "Port b at the temperature of the wall";
  Wall wall_ab(
    exposeState_a=true,
    exposeState_b=true,
    cp=300 + 0.5*wall_ab.T) "Both ports at the temperature of the wall, with a heat capacity that rises with it";
  Wall wall_steady(energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, Q_gen=1500*time/t_end) "Steady energy balance";
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass volume(
    nParallel=4,
    V=2e-3,
    d=2000,
    cp=900,
    nC=2,
    C_start={5,1},
    nC_gen={-2e-5,3e-5},
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Loses one substance and releases another";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow supply(nC=2, n_flow={4e-5,8e-5});
  BC.Temperature hot[3](each T=400);
  BC.Temperature cold[3](each T=300);
  BC.HeatFlow heat[4](Q_flow={2000,-500,3000,-1000});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={wall.T,wall.port_b.Q_flow,wall_a.T,wall_b.T,wall_b.port_a.Q_flow,wall_ab.port_a.T,wall_steady.T,volume.C[1],volume.C[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hot[1].port, wall.port_a);
  connect(cold[1].port, wall.port_b);
  connect(heat[1].port, wall_a.port_a);
  connect(cold[2].port, wall_a.port_b);
  connect(hot[2].port, wall_b.port_a);
  connect(heat[2].port, wall_b.port_b);
  connect(heat[3].port, wall_ab.port_a);
  connect(heat[4].port, wall_ab.port_b);
  connect(hot[3].port, wall_steady.port_a);
  connect(cold[3].port, wall_steady.port_b);
  connect(supply.port, volume.portM);
  annotation (experiment(StopTime=300, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Volumes.SimpleWall_noMedia</code> and <code>UnitVolume_wTraceMass</code>. All walls start at 300 K.</p>
<p>x[1], x[2]: temperature and heat flow rate at <code>port_b</code> of a wall with a heat source between 400 and 300 K, with half of the resistance at each
port. x[3]: a wall heated at the port that has the temperature of the wall, with the whole resistance at the other. x[4], x[5]: the same the other way around, with
the heat flow rate into the wall. x[6]: a wall without resistance whose heat capacity rises with its temperature, so that it
takes up <code>m</code> times the integral of <code>cp</code> over the temperature. x[7]: a wall with a steady energy balance and a rising heat source.</p>
<p>x[8], x[9]: concentrations of two substances in one of four parallel volumes of 2 liters. All four together take 4e-5 and 8e-5 mol/s through the mass port;
inside each, 2e-5 mol/s of the first are lost and 3e-5 mol/s of the second released.</p>
<p>Status: validated (reference: exponential solutions of the energy balance, the root of its integral for x[6], and the mole balance, by hand).</p>
</html>"));
end LumpedWall_GivenProperties;
