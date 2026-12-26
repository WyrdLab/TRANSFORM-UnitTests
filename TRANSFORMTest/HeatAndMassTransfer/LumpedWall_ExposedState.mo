within TRANSFORMTest.HeatAndMassTransfer;
model LumpedWall_ExposedState "Lumped walls whose temperature is that of one face: conductivity at the mean of the two faces"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  package Vol = TRANSFORM.HeatAndMassTransfer.Volumes;
  package Fiber "Insulation with a conductivity linear in T"
    extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(mediumName="Fiber", T_min=250, T_max=1500);
    redeclare function extends specificEnthalpy "Specific enthalpy"
    algorithm
      h := h_reference + 900*(state.T - T_reference);
    end specificEnthalpy;
    redeclare function extends density "Density"
    algorithm
      d := 70;
    end density;
    redeclare function extends thermalConductivity "Thermal conductivity"
    algorithm
      lambda := 0.004 + 1e-4*state.T;
    end thermalConductivity;
    redeclare function extends specificHeatCapacityCp "Specific heat capacity"
    algorithm
      cp := 900;
    end specificHeatCapacityCp;
  end Fiber;
  Vol.SimpleWall_Cylinder pipe(
    redeclare package Material = Fiber,
    length=8,
    r_inner=0.03,
    r_outer=0.09,
    exposeState_a=true,
    T_start=450,
    energyDynamics=Dynamics.SteadyState) "Insulation of a pipe, state at the inner face";
  Vol.SimpleWall plate(
    redeclare package Material = Fiber,
    th=0.04,
    surfaceArea=2.5,
    exposeState_b=true,
    T_start=450,
    energyDynamics=Dynamics.SteadyState) "Flat insulation, state at the hot face, port_b";
  Vol.SimpleWall_noMedia steel(
    th=0.4,
    surfaceArea=0.3,
    exposeState_a=true,
    T_start=450,
    energyDynamics=Dynamics.SteadyState) "Default properties, state at the hot face";
  Vol.SimpleWall cooling(
    redeclare package Material = Fiber,
    th=0.05,
    surfaceArea=1.2,
    exposeState_a=true,
    T_start=800,
    energyDynamics=Dynamics.FixedInitial) "Cools through port_b, no heat at port_a";
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection air[3](surfaceArea={pipe.surfaceArea_outer,2.5,1.2}, alpha={6,9,4});
  BC.Temperature hot(use_port=true, T_ext=450 + 1.5*time);
  BC.Temperature ambient(T=290);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={pipe.port_a.Q_flow,air[1].port_a.T,plate.port_b.Q_flow,steel.port_a.Q_flow,cooling.port_a.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hot.port, pipe.port_a);
  connect(hot.port, plate.port_b);
  connect(hot.port, steel.port_a);
  connect(pipe.port_b, air[1].port_a);
  connect(plate.port_a, air[2].port_a);
  connect(steel.port_b, ambient.port);
  connect(cooling.port_b, air[3].port_a);
  connect(air[1].port_b, ambient.port);
  connect(air[2].port_b, ambient.port);
  connect(air[3].port_b, ambient.port);
  annotation (experiment(StopTime=200, Interval=2, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Volumes.SimpleWall</code>, <code>SimpleWall_Cylinder</code> and <code>SimpleWall_noMedia</code> with one of <code>exposeState_a</code> and
<code>exposeState_b</code> true. The conductivity is linear in the temperature, so the steady heat flow through a wall is that with the conductivity at the
mean of its two face temperatures.</p>
<p>x[1], x[2]: steady heat flow rate through the insulation of a pipe between a hot face that rises from 450 to 750 K and air at 290 K, and the temperature of its
outer face. x[3]: the same through flat insulation. x[4]: through a steel wall with the default properties between the hot face and 290 K. x[5]: temperature of an insulation
that cools from 800 K through its other face.</p>
<p>Status: validated (reference: integral of the conductivity over the temperature, and the balance of the last wall integrated, outside Modelica).</p>
</html>"));
end LumpedWall_ExposedState;
