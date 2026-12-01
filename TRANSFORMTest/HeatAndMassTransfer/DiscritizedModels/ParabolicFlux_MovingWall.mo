within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_MovingWall "Steady heat flow through walls whose size changes in time with ParabolicFlux"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Constants.pi;
  Real s=sin(0.5*pi*time/100)^2 "From 0 to 1 at 100 s";
  Real L=0.010 - 0.004*s "Thickness of the plane wall";
  Real ro=2*(1 + 0.2*s) "Outer radius of the cylinder walls";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D plane(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=3,length_x=L),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_plane(T=400), b_plane(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D cyl_ff(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=ro,length_z=1,drs=(ro - 1)*{0.2,0.3,0.5}),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_cyl_ff(T=400), b_cyl_ff(T=300);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D cyl_tf(
    exposeState_a1=true,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=ro,length_z=1,drs=(ro - 1)*{0.2,0.3,0.5}),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Temperature a_cyl_tf(T=400), b_cyl_tf(T=300);
  parameter Integer nT=8 "Sectors of the ring";
  parameter Real dt=2*pi/nT;
  Real ri_r=1 + 0.5*s "Inner radius of the ring";
  Real ro_r=2 + 0.5*s "Outer radius of the ring";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_2D ring(
    exposeState_a1=false,
    exposeState_a2=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_theta(nR=4,nTheta=nT,r_inner=ri_r,r_outer=ro_r,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.ParabolicFlux);
  BC.Adiabatic_multi rga(nPorts=nT);
  BC.Temperature_multi rgs(nPorts=nT,T={300 + 100*(sin(dt*j) - sin(dt*(j - 1)))/dt for j in 1:nT});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={plane.port_a1.Q_flow,cyl_ff.port_a1.Q_flow,cyl_tf.port_a1.Q_flow,ring.port_b1[1].Q_flow + ring.port_b1[2].Q_flow + ring.port_b1[7].Q_flow + ring.port_b1[8].Q_flow},
    x_reference={20*100/L,2*pi*20*100/log(ro),2*pi*20*100/log(ro),2*20*100*(ro_r^2 - ri_r^2)/(ro_r^2 + ri_r^2)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(a_plane.port, plane.port_a1);
  connect(plane.port_b1, b_plane.port);
  connect(a_cyl_ff.port, cyl_ff.port_a1);
  connect(cyl_ff.port_b1, b_cyl_ff.port);
  connect(a_cyl_tf.port, cyl_tf.port_a1);
  connect(cyl_tf.port_b1, b_cyl_tf.port);
  connect(ring.port_a1, rga.port);
  connect(ring.port_b1, rgs.port);
  connect(ring.port_a2, ring.port_b2);
  annotation (experiment(StopTime=100), Documentation(info="<html>
<p>A plane wall that becomes thinner, a cylinder wall of uneven volumes whose outer radius grows (no state at a face, and one at the inner face) and the warm half of a closed ring whose radii both grow, each against the exact value for the current size. ParabolicFlux scales its matrix to the current size: exact for the plane wall, close for the others.</p>
</html>"));
end ParabolicFlux_MovingWall;
