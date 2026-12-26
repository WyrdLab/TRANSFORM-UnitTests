within TRANSFORMTest.Fluid.Pipes;
model UpwardFlow_WarmBelow "Slow upward flow in a vertical pipe whose lower end is at times the warmer one"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.MassFlowRate m_flow=0.05 "Mass flow rate, never reversed";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, m_flow=m_flow, use_T_in=true, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.05, length=8, dheight=8, nV=6),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable (continuousFlowReversal=true),
    p_a_start=2.8e5, p_b_start=2e5, T_a_start=300, m_flow_a_start=m_flow) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Blocks.Sources.Sine T_in(amplitude=5, f=1/(120*Modelica.Constants.pi), offset=300) "300 +- 5 K"
    annotation (Placement(transformation(extent={{-100,-6},{-80,14}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pipe.port_a.p - pipe.port_b.p,pipe.mediums[3].T,pipe.mediums[6].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source.T_in) annotation (Line(points={{-79,4},{-62,4}}, color={0,0,127}));
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, sink.ports[1]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  annotation (experiment(StopTime=3000, Interval=10, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>continuousFlowReversal = true</code> with flow in one direction only. The inlet temperature swings by 5 K, so that the lighter water is below about half of the time.
The simulation must finish, and the static head must be that of the upstream volumes: a smoothing of the two heads would raise it by up to their difference.</p>
<p>x[1]: pressure drop. x[2], x[3]: temperature of the third and the last volume.</p>
<p>Status: validated (reference: energy balances of six stirred volumes, weight of the water of IAPWS-IF97 and laminar friction, calculated outside Modelica).</p>
</html>"));
end UpwardFlow_WarmBelow;
