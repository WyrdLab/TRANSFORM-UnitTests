within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_WireWrappedRodBundle "Friction along the rods of a hexagonal bundle with wire spacers, as a function and in a pipe"
  extends TRANSFORM.Icons.Example;
  package F = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium;
  parameter SI.Length D_rod=4.419e-3 "Rod diameter";
  parameter SI.Length D_wire=1.244e-3 "Wire diameter";
  parameter SI.Length pitch=5.664e-3 "Distance between the rod centers";
  parameter SI.Length lead=0.1524 "Axial length of one turn of the wire";
  parameter SI.Length distance_wall=5.7888e-3 "Rod diameter plus gap to the duct wall";
  parameter Real nChannels[3]={96,24,6} "61 rods: 4 rings around the center rod";
  parameter SI.Area As[3](each fixed=false) "Flow areas of the channels";
  parameter SI.Length Ss[3](each fixed=false) "Wetted perimeters of the channels";
  parameter Real C[5,4](each fixed=false) "Friction coefficients of the interior, edge and corner channel, of the bundle and of a bundle of bare rods";
  Real Re=10^(2 + 3*time) "100 to 1e5";
  Real fRe2[5]={F.fRe2_WireWrappedRodBundle(Re, C[i, 1], C[i, 2], C[i, 3], C[i, 4]) for i in 1:5} "Interior, edge, corner channel, bundle, bundle of bare rods";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_m_flow_in=true, T=650, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  Modelica.Blocks.Sources.RealExpression m_flow(y=0.02 + 7.98*time) "Laminar, transition and turbulent flow"
    annotation (Placement(transformation(extent={{-100,-32},{-80,-12}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface bundle(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(
        nV=2, crossArea=nChannels*As, perimeter=nChannels*Ss, dimension=4*(nChannels*As)/(nChannels*Ss), length=1.7),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_WireWrappedRodBundle(
        D_rod=D_rod, D_wire=D_wire, pitch=pitch, lead=lead, distance_wall=distance_wall, nChannels=nChannels),
    p_a_start=2.5e5, p_b_start=2e5, T_a_start=650, T_b_start=650, m_flow_a_start=0.2)
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=2e5, T=650, nPorts=1)
    annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={fRe2[1]/Re^2,fRe2[2]/Re^2,fRe2[3]/Re^2,fRe2[4]/Re^2,bundle.port_a.p - bundle.port_b.p,fRe2[5]/Re^2})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  (As,Ss) = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.channels_WireWrappedRodBundle(D_rod, D_wire, pitch, lead, distance_wall);
  (C[1, 1],C[1, 2],C[1, 3],C[1, 4]) = F.coefficients_WireWrappedRodBundle(D_rod, D_wire, pitch, lead, distance_wall);
  (C[2, 1],C[2, 2],C[2, 3],C[2, 4]) = F.coefficients_WireWrappedRodBundle(D_rod, D_wire, pitch, lead, distance_wall, {0,1,0});
  (C[3, 1],C[3, 2],C[3, 3],C[3, 4]) = F.coefficients_WireWrappedRodBundle(D_rod, D_wire, pitch, lead, distance_wall, {0,0,1});
  (C[4, 1],C[4, 2],C[4, 3],C[4, 4]) = F.coefficients_WireWrappedRodBundle(D_rod, D_wire, pitch, lead, distance_wall, nChannels);
  (C[5, 1],C[5, 2],C[5, 3],C[5, 4]) = F.coefficients_WireWrappedRodBundle(D_rod=0.006, D_wire=0, pitch=0.0063, lead=0, nChannels=nChannels);
equation
  connect(m_flow.y, source.m_flow_in) annotation (Line(points={{-79,-22},{-60,-22}}, color={0,0,127}));
  connect(source.ports[1], bundle.port_a) annotation (Line(points={{-40,-30},{-10,-30}}, color={0,127,255}));
  connect(bundle.port_b, sink.ports[1]) annotation (Line(points={{10,-30},{40,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>fRe2_WireWrappedRodBundle</code>, <code>coefficients_WireWrappedRodBundle</code>, <code>channels_WireWrappedRodBundle</code> and the pipe flow model
<code>SinglePhase_WireWrappedRodBundle</code>. The bundle is assembly XX09 of the reactor EBR-II: 61 rods of 4.4 mm with wires of 1.2 mm.</p>
<p>x[1] to x[4]: friction factor of an interior, an edge and a corner channel and of the bundle while the Reynolds number goes from 100 to 100000.
x[5]: pressure drop of 1.7 m of the bundle with sodium in laminar, transition and turbulent flow. x[6]: friction factor of a bundle of 61 bare rods that nearly touch (pitch 1.05 times the diameter).</p>
<p>Status: validated (reference: the published equations, calculated outside Modelica; that calculation gives the friction factors published for this assembly by the subchannel
module of MOOSE at a Reynolds number of 100: 0.8511, 0.9949 and 0.9596).</p>
</html>"));
end Friction_WireWrappedRodBundle;
