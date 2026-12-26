within TRANSFORMTest.Fluid.Pipes;
model WallContact_OneNode "Pipe with two walls of one radial node each and a contact resistance between them"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Aluminum = TRANSFORM.Media.Solids.CustomSolids.Lambda_230_d_2700_cp_1000;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=0.05,
    T=310,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=310,
    nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature outside[2](each T=360)
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 pipe(
    redeclare package Medium = Medium,
    redeclare package Material = Aluminum,
    redeclare package Material_2 = Aluminum,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.StraightPipe (
        nV=2,
        dimension=0.03,
        length=1.5,
        th_wall=0.001,
        th_wall_2=0.0015),
    redeclare model HeatTransfer =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=3000),
    Rc_pps={1e-3,4e-4},
    use_HeatTransferOuter=true,
    p_a_start=1e5,
    T_a_start=310,
    T_a1_start=310,
    T_a2_start=310,
    m_flow_a_start=0.05,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  SI.TemperatureDifference dTs[2]=pipe.wall_2.port_a1.T - pipe.wall.port_b1.T "Across the contact";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x=cat(1, pipe.pipe.mediums.T, dTs))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a);
  connect(pipe.port_b, sink.ports[1]);
  connect(outside.port, pipe.heatPorts);
  annotation (experiment(StopTime=400, Interval=2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2</code> with one radial node in each wall, the default of the geometry, and a contact
resistance between the walls. Water at 310 K, 0.05 kg/s, in a pipe of 30 mm and 1.5 m in two volumes; walls of 1 and 1.5 mm of aluminum, the outside at 360 K;
0.001 and 0.0004 m2.K/W between the walls in the two volumes.</p>
<p>x[1], x[2]: temperatures of the water. x[3], x[4]: temperature differences across the contact.</p>
<p>Status: validated at the end (reference: steady balances of the two volumes with the resistances in series, by hand).</p>
</html>"));
end WallContact_OneNode;
