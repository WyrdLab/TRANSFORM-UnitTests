within TRANSFORMTest.Fluid.Pipes;
model TwoWalls_UnequalThickness "Pipe with two walls whose thickness and contact resistance differ along the pipe"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Fluid = TRANSFORM.Fluid;
  parameter SI.Length ths[2]={0.002,0.006} "Thickness of the inner wall";
  parameter SI.Length ths_2[2]={0.005,0.003} "Thickness of the outer wall";
  Fluid.Pipes.GenericPipe_withWallx2 pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.GenericPipe (
        nV=2,
        dimensions={0.02,0.02},
        crossAreas=fill(Modelica.Constants.pi*0.01^2, 2),
        perimeters=fill(Modelica.Constants.pi*0.02, 2),
        dlengths={4,6},
        nR=6,
        nR_2=5,
        ths_wall=ths,
        ths_wall_2=ths_2),
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_10_d_7990_cp_500,
    redeclare package Material_2 = TRANSFORM.Media.Solids.CustomSolids.Lambda_1_5_d_7990_cp_500,
    use_HeatTransfer=true,
    redeclare model HeatTransfer = Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=3000),
    use_HeatTransferOuter=true,
    counterCurrent=false,
    Rc_pps={2e-3,0},
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall_2=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_a_start=2e5,
    T_a_start=300,
    T_a1_start=310,
    T_a1_start_2=320,
    m_flow_a_start=2)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, m_flow=2, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature outside[2](T={400,390})
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={pipe.heatPorts[1].Q_flow,pipe.heatPorts[2].Q_flow,pipe.contact[1].port_b.T - pipe.contact[1].port_a.T,sum(pipe.wall_2.geometry.Vs[:, 2]),pipe.wall_2.materials[3, 1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a);
  connect(pipe.port_b, sink.ports[1]);
  connect(outside.port, pipe.heatPorts);
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>GenericPipe_withWallx2</code>. The thickness of both walls differs between the two lengths of the pipe, so the second wall begins at
another radius in each, and the walls have a contact resistance in the first length only.</p>
<p>x[1], x[2]: heat flow rate into the outer face of both lengths. x[3]: temperature step at the contact. x[4]: volume of the second wall in the second length.
x[5]: temperature in the middle of the second wall in the first length; it starts at the 320 K given for that wall, not at the 310 K of the first.</p>
<p>Status: validated (reference: steady heat flow through the resistances in a row, calculated outside Modelica; the nodes of the walls make the heat flow 0.4 % larger).</p>
</html>"));
end TwoWalls_UnequalThickness;
