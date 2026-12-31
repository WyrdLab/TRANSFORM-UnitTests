within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model Collector_Matrix "A matrix of heat ports joined to one"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  BC.Collector_2D collector(n1=2, n2=3);
  BC.Temperature sources[2,3](T={{300,310,320},{330,340,350}});
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance R[2,3](R_val={{1,2,4},{5,8,10}});
  BC.HeatFlow load(use_port=true);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={collector.port_b.T,sources[2, 3].port.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  load.Q_flow_ext = 20*time;
  connect(sources.port, R.port_a);
  connect(R.port_b, collector.port_a);
  connect(load.port, collector.port_b);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Collector_2D</code>: six temperatures behind six different resistances, joined to one port that takes up to 20 W.</p>
<p>x[1]: temperature of the joint. x[2]: heat flow at the source with the last row and column.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Collector_Matrix;
