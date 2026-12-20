within TRANSFORMTest.Fluid.Pipes;
model MinorLoss_Rest "Flow through wide pipes with loss coefficients reverses and comes to rest, in air and in water"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Air = Modelica.Media.Air.DryAirNasa;
  package Water = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  Modelica.Blocks.Sources.TimeTable p_air(offset=1.2e5, table=[0,2e3; 10,2e3; 12,-2e3; 22,-2e3; 24,0; 60,0])
    "Pressure drives the flow forward, then backward, then not at all"
    annotation (Placement(transformation(extent={{-100,38},{-80,58}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source_air(redeclare package Medium = Air, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_air(redeclare package Medium = Air, R=1)
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_air(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.3, length=5, nV=5),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, pipe_air.nFM),
      Ks_ba=fill(5, pipe_air.nFM)),
    p_a_start=1.2e5 + 2e3, p_b_start=1.2e5, T_a_start=300, T_b_start=320, m_flow_a_start=0)
    annotation (Placement(transformation(extent={{0,30},{20,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_air(redeclare package Medium = Air, p=1.2e5, T=320, nPorts=1)
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  SI.PressureDifference excess_air=sum(pipe_air.flowModel.dps_K) - sum(noEvent(if pipe_air.flowModel.m_flows[i] > 0 then
    2*pipe_air.flowModel.m_flows[i]^2/(2*Air.density(pipe_air.flowModel.states[i])*pipe_air.flowModel.crossAreas[i]^2) else
    -5*pipe_air.flowModel.m_flows[i]^2/(2*Air.density(pipe_air.flowModel.states[i + 1])*pipe_air.flowModel.crossAreas[i + 1]^2)) for i in 1:pipe_air.nFM)
    "Minor loss less the hand formula";
  Modelica.Blocks.Sources.TimeTable p_water(offset=6e5, table=[0,2e4; 10,2e4; 12,-2e4; 22,-2e4; 24,0; 60,0])
    "Pressure drives the flow forward, then backward, then not at all"
    annotation (Placement(transformation(extent={{-100,-22},{-80,-2}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source_water(redeclare package Medium = Water, use_p_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-70,-30},{-50,-10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_water(redeclare package Medium = Water, R=1)
    annotation (Placement(transformation(extent={{-40,-30},{-20,-10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_water(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.3, length=5, nV=5),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, pipe_water.nFM),
      Ks_ba=fill(5, pipe_water.nFM)),
    p_a_start=6e5 + 2e4, p_b_start=6e5, T_a_start=300, T_b_start=320, m_flow_a_start=0)
    annotation (Placement(transformation(extent={{0,-30},{20,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_water(redeclare package Medium = Water, p=6e5, T=320, nPorts=1)
    annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
  SI.PressureDifference excess_water=sum(pipe_water.flowModel.dps_K) - sum(noEvent(if pipe_water.flowModel.m_flows[i] > 0 then
    2*pipe_water.flowModel.m_flows[i]^2/(2*Water.density(pipe_water.flowModel.states[i])*pipe_water.flowModel.crossAreas[i]^2) else
    -5*pipe_water.flowModel.m_flows[i]^2/(2*Water.density(pipe_water.flowModel.states[i + 1])*pipe_water.flowModel.crossAreas[i + 1]^2)) for i in 1:pipe_water.nFM)
    "Minor loss less the hand formula";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe_air.port_a.m_flow,pipe_water.port_a.m_flow,excess_air,excess_water})
    "Flow rates, and minor losses less the hand formula"
    annotation (Placement(transformation(extent={{60,80},{80,100}})));
equation
  connect(p_air.y, source_air.p_in);
  connect(source_air.ports[1], resistance_air.port_a);
  connect(resistance_air.port_b, pipe_air.port_a);
  connect(pipe_air.port_b, sink_air.ports[1]);
  connect(p_water.y, source_water.p_in);
  connect(source_water.ports[1], resistance_water.port_a);
  connect(resistance_water.port_b, pipe_water.port_a);
  connect(pipe_water.port_b, sink_water.ports[1]);
  annotation (
    experiment(StopTime=60, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of the loss coefficients <code>Ks_ab</code> and <code>Ks_ba</code> of the pipe flow models when the flow comes to rest. Two wide pipes (diameter 0.3 m, length 5 m, 5 volumes), one with air and one with water, have coefficients of 2 (a to b) and 5 (b to a) on every segment. The pressures drive the flow forward, then backward, and are equal from 24 s.</p>
<ul>
<li>x[1], x[2]: flow rates of air and water. Where the loss is not smooth enough near zero flow, solvers can stall here.</li>
<li>x[3], x[4]: the minor loss less the hand formula K*m_flow^2/(2*d*A^2) of the upstream side. The smoothing may add at most 0.25 Pa per segment, 1.25 Pa for 5 segments.</li>
</ul>
<p>Status: validated (reference: that hand formula).</p>
</html>"));
end MinorLoss_Rest;
