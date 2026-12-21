within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model SteadyWall_States
  "A steady wall leaves the choice of states to the fluid, which starts from its own start values"
  extends TRANSFORM.Icons.Example;
  // The wall's energy balance is steady, so its temperatures are not states and its start
  // values (600 K, far from the fluid's 500 K) are only guesses. The fluid's balances are
  // dynamic with a free start: it starts from its own start values, and the wall passes the
  // heat of the heaters straight to it at every time.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system
    annotation (Placement(transformation(extent={{80,-100},{100,-80}})));
  Modelica.Blocks.Sources.Step T_in(
    height=20,
    offset=500,
    startTime=60) annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=1,
    use_T_in=true,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=50e5,
    T=500,
    nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe
        (
        dimension=0.05,
        length=5,
        th_wall=0.005,
        nV=10,
        nR=3),
    p_a_start=50.1e5,
    p_b_start=50e5,
    T_a_start=500,
    T_b_start=500,
    m_flow_a_start=1,
    T_a1_start=600,
    T_b1_start=600,
    T_a2_start=600,
    T_b2_start=600,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.SteadyState,
    use_HeatTransferOuter=true) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heaters[10](each Q_flow=1e4)
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe.pipe.mediums[10].T,
        pipe.pipe.mediums[10].h, sum(pipe.pipe.heatPorts.Q_flow), pipe.wall.materials[3, 10].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source.T_in)
    annotation (Line(points={{-79,0},{-70,0},{-70,4},{-62,4}}, color={0,0,127}));
  connect(source.ports[1], pipe.port_a)
    annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, sink.ports[1])
    annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  connect(heaters.port, pipe.heatPorts)
    annotation (Line(points={{10,40},{20,40},{20,20},{0,20},{0,5}}, color={191,0,0}));
  annotation (experiment(StopTime=120, __Dymola_NumberOfIntervals=1200, Tolerance=1e-6,
        __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test for the state choice of heat-conduction volumes with a steady energy balance
(<code>energyDynamics = SteadyState</code>): their temperatures are not states, so the tool takes
the states of the dynamic fluid. A water pipe with a steady wall, ten heaters of 10 kW on the
wall, 1 kg/s at 500 K, inlet stepped to 520 K at 60 s. The wall starts from 600 K, the fluid
from 500 K, both free.</p>
<p>x[1]: outlet temperature; at t = 0 it is the fluid's start value, 500 K. x[2]: outlet
specific enthalpy; at 55 s it is the inlet enthalpy plus 100 kW / 1 kg/s. x[3]: heat from the
wall to the fluid; 100 kW at every time, because a steady wall stores nothing. x[4]: the
temperature of the outer wall volume at the outlet (regression-locked only).</p>
<p>Status: validated (reference: the start values of the fluid at t = 0; the steady energy
balance of the pipe, h_out = h_in + Q/m_flow, with h_in from IAPWS-IF97 at 500 K; the heat of
the heaters for x[3]).</p>
</html>"));
end SteadyWall_States;
