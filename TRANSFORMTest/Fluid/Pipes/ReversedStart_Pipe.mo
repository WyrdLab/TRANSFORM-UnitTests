within TRANSFORMTest.Fluid.Pipes;
model ReversedStart_Pipe
  "Pipe that starts with flow from port_b to port_a"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=2e5,
    T=600,
    nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=0.5,
    T=600,
    nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.02,
        length=5,
        nV=3),
    p_a_start=2e5,
    T_a_start=600,
    m_flow_a_start=-0.5,
    exposeState_a=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pipe.mediums[1].p,pipe.mediums[2].p,pipe.mediums[3].p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(sink.ports[1], pipe.port_a);
  connect(source.ports[1], pipe.port_b);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default start pressures of <code>GenericPipe</code> with a negative start flow: they rise toward <code>port_b</code>, where
the fluid enters. Sodium, 0.5 kg/s.</p>
<p>x[1] to x[3]: pressure in the three volumes.</p>
<p>Status: validated at the start (reference: 1 kPa more at <code>port_b</code> than at <code>port_a</code>, evenly spread); the rest of the run is
regression-locked only.</p>
</html>"));
end ReversedStart_Pipe;
