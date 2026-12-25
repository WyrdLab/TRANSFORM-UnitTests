within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model Classical_Interfaces "Power, heat ports and parallel elements between the nodes of a cylinder and a pipe"
  extends TRANSFORM.Icons.Example;
  package Int = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Interfaces;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  package Res = TRANSFORM.HeatAndMassTransfer.Resistances.Heat;
  parameter SI.Time t_end=1 "Length of the run";
  Real f=1 + time/t_end "Rises from 1 to 2";
  Int.AxialPowToNodeVolHeat_2DCyl power(
    nParallel=4,
    nR=3,
    nZ=5,
    r_inner=0.004,
    r_outer=0.01,
    length=0.4,
    Power_in={100,300*f,200,400}) "Four sections of four hollow cylinders";
  parameter SI.Volume V_section=Modelica.Constants.pi*(0.01^2 - 0.004^2)*0.1 "Section of one cylinder";
  SI.Power P=4*V_section*(0.5*power.q_ppp[1, 1] + sum(power.q_ppp[1, 2:4]) + 0.5*power.q_ppp[1, 5]) "Heat of all nodes, that of an end node from half a section";
  // Five nodes and four pipe volumes, each behind a resistance
  Int.NodeToVolumeHeatPort nodes(nNodes=5);
  BC.Temperature solid[5](each use_port=true, T_ext={400,430*f,480,450,410});
  Res.Specified_Resistance R_solid[5](R_val={2,1,0.5,1,3});
  Res.Specified_Resistance R_fluid[4](R_val={0.2,0.3,0.4,0.5});
  BC.Temperature fluid[4](T={300,310,320,330});
  // Three nodes of one element; seven elements heat the other side
  Int.ScalePower same(nParallel=7, nNodes=3);
  Int.ScalePower reversed(nParallel=7, nNodes=3, counterCurrent=true);
  BC.HeatFlow element[2, 3](each use_port=true, Q_flow_ext={{10*f,20,30},{10*f,20,30}});
  Res.Specified_Resistance R_sink[2, 3](R_val={{0.1,0.2,0.3},{0.1,0.2,0.3}});
  BC.Temperature sink[2, 3](T={{300,320,340},{300,320,340}});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={power.q_ppp[2, 1],power.q_ppp[3, 3],P,nodes.heatPorts_FD[1].Q_flow,nodes.heatPorts_DynP[2].T,nodes.heatPorts_DynP[4].Q_flow,
        same.heatPorts_a[1].T,reversed.heatPorts_a[1].T,sink[2, 3].port.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(solid.port, R_solid.port_a);
  connect(R_solid.port_b, nodes.heatPorts_FD);
  connect(nodes.heatPorts_DynP, R_fluid.port_a);
  connect(R_fluid.port_b, fluid.port);
  connect(element[1, :].port, same.heatPorts_a);
  connect(element[2, :].port, reversed.heatPorts_a);
  connect(same.heatPorts_b, R_sink[1, :].port_a);
  connect(reversed.heatPorts_b, R_sink[2, :].port_a);
  connect(R_sink.port_b, sink.port);
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>AxialPowToNodeVolHeat_2DCyl</code>, <code>NodeToVolumeHeatPort</code> and <code>ScalePower</code> of
<code>ClassicalMethod.Interfaces</code>.</p>
<p>x[1], x[2]: volumetric heat of four parallel cylinders at the lowest and at the middle of five axial nodes. x[3]: heat of all nodes, which is the power of the four
sections. x[4], x[5], x[6]: five surface nodes joined with four pipe volumes, each behind a resistance: heat into the first node, temperature of the second volume, heat into the
fourth. x[7], x[8]: temperature of the first of three nodes when seven elements heat the other side, in the same and in the reversed order. x[9]: heat into the third sink
in the reversed order.</p>
<p>Status: validated (reference: mean values and heat balances, by hand and as a linear system outside Modelica).</p>
</html>"));
end Classical_Interfaces;
