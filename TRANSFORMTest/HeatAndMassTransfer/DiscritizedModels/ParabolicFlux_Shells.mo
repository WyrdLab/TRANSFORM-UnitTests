within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_Shells "Steady heat flow through thick unheated layers: plane, cylinder and sphere, all state layouts"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Constants.pi;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D cyl_tf(
    exposeState_a1=true,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_cyl_tf(T=400);
  BC.Temperature b_cyl_tf(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D cyl_ft(
    exposeState_a1=false,
    exposeState_b1=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_cyl_ft(T=400);
  BC.Temperature b_cyl_ft(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D cyl_ff(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_cyl_ff(T=400);
  BC.Temperature b_cyl_ff(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D sph_tf(
    exposeState_a1=true,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_1D_r(nR=3,r_inner=1,r_outer=4.75),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_sph_tf(T=400);
  BC.Temperature b_sph_tf(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D sph_ft(
    exposeState_a1=false,
    exposeState_b1=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_1D_r(nR=3,r_inner=1,r_outer=4.75),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_sph_ft(T=400);
  BC.Temperature b_sph_ft(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D sph_ff(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_1D_r(nR=3,r_inner=1,r_outer=4.75),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_sph_ff(T=400);
  BC.Temperature b_sph_ff(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D pla_tf(
    exposeState_a1=true,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=3,length_x=3.75),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_pla_tf(T=400);
  BC.Temperature b_pla_tf(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D pla_ft(
    exposeState_a1=false,
    exposeState_b1=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=3,length_x=3.75),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_pla_ft(T=400);
  BC.Temperature b_pla_ft(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D pla_ff(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=3,length_x=3.75),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_pla_ff(T=400);
  BC.Temperature b_pla_ff(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D cyl_tt(
    exposeState_a1=true,
    exposeState_b1=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=5,r_inner=1,r_outer=4.75,length_z=1,drs={0.3,0.5,1,0.7,1.25}),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_cyl_tt(T=400);
  BC.Temperature b_cyl_tt(T=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={cyl_tf.port_a1.Q_flow, cyl_ft.port_a1.Q_flow, cyl_ff.port_a1.Q_flow, sph_tf.port_a1.Q_flow, sph_ft.port_a1.Q_flow, sph_ff.port_a1.Q_flow, pla_tf.port_a1.Q_flow, pla_ft.port_a1.Q_flow, pla_ff.port_a1.Q_flow, cyl_tt.port_a1.Q_flow}, x_reference={2*pi*20*100/log(4.75), 2*pi*20*100/log(4.75), 2*pi*20*100/log(4.75), 4*pi*20*100/(1 - 1/4.75), 4*pi*20*100/(1 - 1/4.75), 4*pi*20*100/(1 - 1/4.75), 20*100/3.75, 20*100/3.75, 20*100/3.75, 2*pi*20*100/log(4.75)}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(a_cyl_tt.port, cyl_tt.port_a1);
  connect(cyl_tt.port_b1, b_cyl_tt.port);
  connect(a_cyl_tf.port, cyl_tf.port_a1);
  connect(cyl_tf.port_b1, b_cyl_tf.port);
  connect(a_cyl_ft.port, cyl_ft.port_a1);
  connect(cyl_ft.port_b1, b_cyl_ft.port);
  connect(a_cyl_ff.port, cyl_ff.port_a1);
  connect(cyl_ff.port_b1, b_cyl_ff.port);
  connect(a_sph_tf.port, sph_tf.port_a1);
  connect(sph_tf.port_b1, b_sph_tf.port);
  connect(a_sph_ft.port, sph_ft.port_a1);
  connect(sph_ft.port_b1, b_sph_ft.port);
  connect(a_sph_ff.port, sph_ff.port_a1);
  connect(sph_ff.port_b1, b_sph_ff.port);
  connect(a_pla_tf.port, pla_tf.port_a1);
  connect(pla_tf.port_b1, b_pla_tf.port);
  connect(a_pla_ft.port, pla_ft.port_a1);
  connect(pla_ft.port_b1, b_pla_ft.port);
  connect(a_pla_ff.port, pla_ff.port_a1);
  connect(pla_ff.port_b1, b_pla_ff.port);
  annotation (experiment(StopTime=1), Documentation(info="<html>
<p>The heat flow through a thick layer does not depend on the number of volumes: it equals the exact value for the radius ratio 4.75, also with five volumes of different size and a state on both faces.</p>
</html>"));
end ParabolicFlux_Shells;
