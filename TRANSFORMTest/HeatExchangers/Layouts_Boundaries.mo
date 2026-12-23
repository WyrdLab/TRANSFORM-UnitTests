within TRANSFORMTest.HeatExchangers;
partial model Layouts_Boundaries
  "Fluids, geometry and boundaries of the tests of plate and printed circuit channels"
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (nV=2, nR=2)
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.GenericHX;
  parameter SI.CoefficientOfHeatTransfer alpha_tube=15;
  parameter SI.CoefficientOfHeatTransfer alpha_shell=5;
  parameter SI.MassFlowRate m_flow=0.05;
  parameter SI.Temperature T_start_tube=350;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=350,
    nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out(
    redeclare package Medium = Medium,
    p=2e5,
    T=350,
    nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=300,
    nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out(
    redeclare package Medium = Medium,
    p=2e5,
    T=300,
    nPorts=1);
  annotation (Documentation(info="<html>
<p>Water at 350 K enters the tube channels and at 300 K the shell channels, with given heat transfer coefficients. The models that extend
this one add the heat exchanger.</p>
</html>"));
end Layouts_Boundaries;
