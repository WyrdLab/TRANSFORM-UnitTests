within TRANSFORMTest.Fluid.Pipes;
model MinorLoss_Law "Pressure drop of the loss coefficients of the pipes against the hand formula, in both flow directions"
  extends TRANSFORM.Icons.Example;
  // Hand value: sum(K)*m_flow^2/(2*d*A^2), water at 300 K and about 1 MPa, d = 996.98 kg/m3, A = pi/4*0.03^2 m2 and
  // sum(K) = 20 from port_a to port_b and 50 from port_b to port_a, at 3 kg/s per pipe:
  // 1.8067e5 Pa and -4.5168e5 Pa. Channels: 162.6 Pa and -406.5 Pa with D = 0.001 m and 1e-4 kg/s.
  import SI = Modelica.Units.SI;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  Modelica.Blocks.Sources.Cosine m_flow_set(amplitude=3, f=0.01) "Mass flow rate per pipe: 3 kg/s at 0 s, zero at 25 s, -3 kg/s at 50 s"
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Math.Gain four(k=4)
    annotation (Placement(transformation(extent={{-90,15},{-80,25}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_every_segment(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface every_segment(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, every_segment.nFM),
      Ks_ba=fill(5, every_segment.nFM)),
    p_a_start=13e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=3)
    "Loss coefficients 2 (a to b) and 5 (b to a) on each of the 10 flow segments"
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_every_segment(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,50},{40,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_parallel(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface parallel(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab={if i == 4 then 20 else 0 for i in 1:parallel.nFM},
      Ks_ba={if i == 4 then 50 else 0 for i in 1:parallel.nFM}),
    nParallel=4, p_a_start=13e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=12)
    "4 parallel pipes with 4 times the flow; 20 and 50 on one flow segment"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_parallel(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,10},{40,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_two_phase(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface two_phase(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, two_phase.nFM),
      Ks_ba=fill(5, two_phase.nFM)),
    p_a_start=13e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=3)
    "A two-phase flow model, here with liquid water, 2 and 5 on each segment"
    annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_two_phase(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_old_pipe(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe old_pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.03, length=10, nV=10),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(2, old_pipe.nFM),
      Ks_ba=fill(5, old_pipe.nFM)),
    p_a_start=13e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=3)
    "The older GenericPipe, 2 and 5 on each segment"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_old_pipe(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-70},{40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_widening(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-110},{-40,-90}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface widening(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(nV=5, dimensions={0.03,0.035,0.04,0.045,0.05}),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(4, widening.nFM),
      Ks_ba=fill(10, widening.nFM)),
    p_a_start=11e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=3)
    "A pipe that widens from 0.03 m to 0.05 m, 4 and 10 on each of 5 segments, and fills with water of 350 K after the flow reverses"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_widening(redeclare package Medium = Medium, p=10e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{60,-110},{40,-90}})));
  Modelica.Blocks.Math.Gain low(k=0.1/3)
    annotation (Placement(transformation(extent={{-90,-145},{-80,-135}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_channels(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-150},{-40,-130}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface channels(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.001, length=0.1, nV=5),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable(
      Ks_ab=fill(4, channels.nFM),
      Ks_ba=fill(10, channels.nFM)),
    nParallel=1000, p_a_start=10.1e5, p_b_start=10e5, T_a_start=300, m_flow_a_start=0.1)
    "1000 parallel channels of 1 mm with 1e-4 kg/s each, 4 and 10 on each of 5 segments"
    annotation (Placement(transformation(extent={{-10,-150},{10,-130}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_channels(redeclare package Medium = Medium, p=10e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-150},{40,-130}})));
  SI.PressureDifference dp_widening=sum(noEvent(if widening.flowModel.m_flows[i] > 0 then
    4*widening.flowModel.m_flows[i]^2/(2*Medium.density(widening.flowModel.states[i])*widening.flowModel.crossAreas[i]^2) else
    -10*widening.flowModel.m_flows[i]^2/(2*Medium.density(widening.flowModel.states[i + 1])*widening.flowModel.crossAreas[i + 1]^2)) for i in 1:widening.nFM)
    "Hand formula with the upstream density and area of every segment";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={every_segment.port_a.p - every_segment.port_b.p - sum(every_segment.flowModel.dps_fg),
    parallel.port_a.p - parallel.port_b.p - sum(parallel.flowModel.dps_fg),
    two_phase.port_a.p - two_phase.port_b.p - sum(two_phase.flowModel.dps_fg),
    old_pipe.port_a.p - old_pipe.port_b.p - sum(old_pipe.flowModel.dps_fg),
    widening.port_a.p - widening.port_b.p - sum(widening.flowModel.dps_fg) - dp_widening,
    channels.port_a.p - channels.port_b.p - sum(channels.flowModel.dps_fg)})
    "Pressure drop of each pipe less its friction and static head, in the order declared; x[5] also less the hand formula"
    annotation (Placement(transformation(extent={{70,-100},{90,-80}})));
equation
  connect(m_flow_set.y, four.u);
  connect(m_flow_set.y, source_widening.m_flow_in);
  connect(source_widening.ports[1], widening.port_a);
  connect(widening.port_b, sink_widening.ports[1]);
  connect(m_flow_set.y, low.u);
  connect(low.y, source_channels.m_flow_in);
  connect(source_channels.ports[1], channels.port_a);
  connect(channels.port_b, sink_channels.ports[1]);
  connect(m_flow_set.y, source_every_segment.m_flow_in);
  connect(source_every_segment.ports[1], every_segment.port_a);
  connect(every_segment.port_b, sink_every_segment.ports[1]);
  connect(four.y, source_parallel.m_flow_in);
  connect(source_parallel.ports[1], parallel.port_a);
  connect(parallel.port_b, sink_parallel.ports[1]);
  connect(m_flow_set.y, source_two_phase.m_flow_in);
  connect(source_two_phase.ports[1], two_phase.port_a);
  connect(two_phase.port_b, sink_two_phase.ports[1]);
  connect(m_flow_set.y, source_old_pipe.m_flow_in);
  connect(source_old_pipe.ports[1], old_pipe.port_a);
  connect(old_pipe.port_b, sink_old_pipe.ports[1]);
  annotation (experiment(StopTime=100, Interval=0.25, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of the pressure drop of the loss coefficients <code>Ks_ab</code> and <code>Ks_ba</code> of the pipe flow models. Four horizontal water pipes (diameter 0.03 m, length 10 m, 10 volumes), one that widens and 1000 small channels are tested. The four pipes carry 3 kg/s each from <code>port_a</code> to <code>port_b</code> at t = 0, no flow at 25 s, 3 kg/s from <code>port_b</code> to <code>port_a</code> at 50 s, and 3 kg/s from <code>port_a</code> to <code>port_b</code> again at 100 s. The loss coefficients of each pipe add up to 20 from a to b and 50 from b to a.</p>
<ul>
<li>x[1], <code>every_segment</code>: loss coefficients 2 (a to b) and 5 (b to a) on each of the 10 flow segments.</li>
<li>x[2], <code>parallel</code>: 4 parallel pipes with 4 times the flow; 20 and 50 on one flow segment.</li>
<li>x[3], <code>two_phase</code>: a two-phase flow model, here with liquid water, 2 and 5 on each segment.</li>
<li>x[4], <code>old_pipe</code>: the older GenericPipe, 2 and 5 on each segment.</li>
<li>x[5], <code>widening</code>: a pipe that widens from 0.03 m to 0.05 m and fills with hot water after the flow reverses, so density and area differ between the two sides of a segment.</li>
<li>x[6], <code>channels</code>: 1000 parallel channels of 1 mm diameter with 1e-4 kg/s each.</li>
</ul>
<p>unitTests.x[1] to x[4] and x[6] are the pressure drop from <code>port_a</code> to <code>port_b</code> less friction and static head (<code>dps_fg</code>), that is, the minor loss that acts on the flow. x[5] is the same less the hand formula with the upstream density and area of every segment.</p>
<p>Status: validated (reference: hand value sum(K)*m_flow^2/(2*d*A^2) with d = 996.98 kg/m3 from IAPWS-97, 1.8067e5 Pa at t = 100 s and -4.5168e5 Pa at t = 50 s; 162.6 Pa and -406.5 Pa in the channels).</p>
</html>"));
end MinorLoss_Law;
