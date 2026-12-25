within TRANSFORMTest.HeatAndMassTransfer.BoundaryConditions;
model ParallelCounter_HeatAndMass "Boundaries of several ports, flows shared by parallel components, and reversed port order"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions;
  // Two substances into three bundles of five parallel resistances, the far side in reversed order
  BC.Mass.MassFlow_multi source(nPorts=3, nC=2, use_port=true, n_flow_ext={{1e-3*i*(1 + time),-4e-3*i} for i in 1:3})
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  BC.Mass.ParallelFlow bundle[3](each nC=2, each nParallel=5)
    annotation (Placement(transformation(extent={{-70,40},{-50,60}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Specified_Resistance path[3](each nC=2, R_val={{100*i,300} for i in 1:3})
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  BC.Mass.CounterFlow reversed(nC=2, n=3, counterCurrent=true)
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  BC.Mass.Concentration_multi sink(nPorts=3, nC=2, use_port=true, C_ext={{2*i + time,10*i} for i in 1:3})
    annotation (Placement(transformation(extent={{40,40},{20,60}})));
  // Values given as parameters, port order kept
  BC.Mass.MassFlow_multi sourceFixed(nPorts=2, nC=2, n_flow={{0.1,0.2},{0.3,0.4}})
    annotation (Placement(transformation(extent={{-100,0},{-80,20}})));
  BC.Mass.CounterFlow straight(nC=2, n=2)
    annotation (Placement(transformation(extent={{-10,0},{10,20}})));
  BC.Mass.Concentration_multi sinkFixed(nPorts=2, nC=2, C={{1,2},{3,4}})
    annotation (Placement(transformation(extent={{40,0},{20,20}})));
  // Heat: three parallel walls of 0.5 K/W each, the far side in reversed order
  BC.Heat.HeatFlow_multi heater(nPorts=2, Q_flow={60,120})
    annotation (Placement(transformation(extent={{-100,-40},{-80,-20}})));
  BC.Heat.ParallelFlow walls[2](each nParallel=3)
    annotation (Placement(transformation(extent={{-70,-40},{-50,-20}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance wall[2](each R_val=0.5)
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  BC.Heat.CounterFlow reversedHeat(n=2, counterCurrent=true)
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  BC.Heat.Temperature_multi cooler(nPorts=2, T={300,350})
    annotation (Placement(transformation(extent={{40,-40},{20,-20}})));
  BC.Parallel_Real share(nParallel=4, port_1=6*(1 + time))
    annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={source.port[1].C[1],source.port[3].C[2],sink.port[3].n_flow[1],
        sourceFixed.port[2].C[1] + 10*sourceFixed.port[1].C[2] + 100*sinkFixed.port[2].n_flow[1],heater.port[1].T,heater.port[2].T,
        cooler.port[2].Q_flow,share.port_n})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.port, bundle.port_1);
  connect(bundle.port_n, path.port_a);
  connect(path.port_b, reversed.port_a);
  connect(reversed.port_b, sink.port);
  connect(sourceFixed.port, straight.port_a);
  connect(straight.port_b, sinkFixed.port);
  connect(heater.port, walls.port_1);
  connect(walls.port_n, wall.port_a);
  connect(wall.port_b, reversedHeat.port_a);
  connect(reversedHeat.port_b, cooler.port);
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the boundaries with several mass ports, <code>MassFlow_multi</code> and <code>Concentration_multi</code>, with values from
inputs and from parameters, and for <code>ParallelFlow</code>, <code>CounterFlow</code> and <code>Parallel_Real</code>.</p>
<p>Two substances flow from three ports into bundles of five parallel resistances each and on to three concentrations in reversed order. x[1],
x[2]: concentration at the first and third port of the source, for the first and the second substance, which flows the other way. x[3]: molar
flow rate of one component into the third port of the sink. x[4]: a second source, joined
straight to its sink: the concentration of the first substance at port 2, plus 10 times that of the second at port 1, plus 100 times the molar flow
rate of the first substance into port 2 of the sink. x[5], x[6]: temperature of two heaters that feed three parallel walls each. x[7]: heat of one wall
into the second cooler. x[8]: a number shared by four.</p>
<p>Status: validated (reference: the resistance of each path by hand).</p>
</html>"));
end ParallelCounter_HeatAndMass;
