within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_GivenFactor "Pipes whose friction factor is an input, in both flow directions"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_pT;
  package Flow = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
  model Blasius "Friction factor of a smooth pipe, 0.3164*Re^(-0.25)"
    extends Flow.SinglePhase_Developed_2Region_Simple(fRe2=0.3164*Res.^1.75);
  end Blasius;
  model Shape = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
      dimension=0.02,
      length=2.5,
      angle=asin(1.2/2.5),
      roughness=5e-5);
  model Pipe "Pipe of 2.5 m that rises by 1.2 m"
    extends TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface(
      redeclare package Medium = TRANSFORMTest.Fluid.ClosureRelations.Friction_GivenFactor.Medium,
      p_a_start=2e5,
      p_b_start=2e5,
      T_a_start=900,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
      momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState);
  end Pipe;
  parameter Integer nV[4]={2,7,3,3} "Volumes of the pipes";
  parameter SI.Time t_end=1 "Length of the run";
  Pipe smooth_2(redeclare model Geometry = Shape (nV=nV[1]), redeclare model FlowModel = Blasius) "Given friction factor, 2 volumes"
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  Pipe smooth_7(redeclare model Geometry = Shape (nV=nV[2]), redeclare model FlowModel = Blasius) "Given friction factor, 7 volumes"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  Pipe rough(redeclare model Geometry = Shape (nV=nV[3]), redeclare model FlowModel = Flow.SinglePhase_Developed_2Region_Simple) "Default friction factor, turbulent"
    annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  Pipe laminar(redeclare model Geometry = Shape (nV=nV[4]), redeclare model FlowModel = Flow.SinglePhase_Developed_2Region_Simple) "Default friction factor, laminar"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[4](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    each T=900,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Modelica.Blocks.Sources.RealExpression m_flow[4](y={3,3,3,0.15}*(1 - 2*time/t_end))
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=2e5,
    T=900,
    nPorts=4)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={smooth_2.port_a.p - smooth_2.port_b.p,smooth_7.port_a.p - smooth_7.port_b.p,
        rough.port_a.p - rough.port_b.p,laminar.port_a.p - laminar.port_b.p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source.m_flow_in);
  connect(source[1].ports[1], smooth_2.port_a);
  connect(source[2].ports[1], smooth_7.port_a);
  connect(source[3].ports[1], rough.port_a);
  connect(source[4].ports[1], laminar.port_a);
  connect(smooth_2.port_b, sink.ports[1]);
  connect(smooth_7.port_b, sink.ports[2]);
  connect(rough.port_b, sink.ports[3]);
  connect(laminar.port_b, sink.ports[4]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the pipe flow model <code>SinglePhase_Developed_2Region_Simple</code>. A fluoride salt at 900 K flows through pipes of
20 mm, 2.5 m long, that rise by 1.2 m. The flow falls through zero to the same flow in the other direction.</p>
<p>Pressure difference between the ports with the friction factor of a smooth pipe given as an input, with 2 volumes (x[1]) and 7 volumes (x[2]), and with
the default friction factor in turbulent (x[3]) and laminar flow (x[4]).</p>
<p>Status: validated (reference: friction by the formulas of Blasius, Swamee and Jain, and Hagen and Poiseuille plus the weight of the salt, by hand).</p>
</html>"));
end Friction_GivenFactor;
