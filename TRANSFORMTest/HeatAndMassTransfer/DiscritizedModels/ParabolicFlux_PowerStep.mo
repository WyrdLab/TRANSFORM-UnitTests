within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_PowerStep "Rod of three volumes after a power step, with convection; three volumes with ParabolicFlux; the reference is ForwardDifference_1O with 60 volumes"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  parameter Real q=1e6 "Source from 10 s";
  model Rod
    parameter Integer n;
    replaceable model Con = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux
      constrainedby TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.PartialDistributedFlow;
    input Real q_in;
    package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
    TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D w(
      exposeState_a1=true,
      T_a1_start=300,
      T_b1_start=300,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      redeclare package Material = Mat,
      redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_r(nR=n,r_inner=0,r_outer=0.05,length_z=1),
      redeclare model ConductionModel = Con,
      redeclare model InternalHeatModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.VolumetricHeatGeneration(q_ppp=q_in));
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic ad;
    TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection conv(surfaceArea=w.geometry.crossAreas_1[end],alpha=2000);
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature bb(T=300);
  equation
    connect(w.port_a1, ad.port);
    connect(w.port_b1, conv.port_a);
    connect(conv.port_b, bb.port);
  end Rod;
  Rod coarse(n=3,q_in=qt);
  Rod fine(n=60,q_in=qt,redeclare model Con = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ForwardDifference_1O);
  Real qt=if time > 10 then q else 0;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={coarse.w.port_b1.Q_flow,coarse.w.materials[1].T,coarse.w.summary.T_effective},
    x_reference={fine.w.port_b1.Q_flow,fine.w.materials[1].T,fine.w.summary.T_effective})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=300), Documentation(info="<html>
<p>After a power step, the surface heat flow, the axis temperature and the mean temperature of a rod with three volumes, with a 60-volume rod of ForwardDifference_1O as the reference values.</p>
</html>"));
end ParabolicFlux_PowerStep;
