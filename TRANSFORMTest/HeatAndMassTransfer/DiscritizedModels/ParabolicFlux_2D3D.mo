within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_2D3D "Two- and three-dimensional walls with exact heat flows"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Constants.pi;
  function I0
    input Real x;
    output Real y;
  protected
    Real t;
  algorithm
    y := 1;
    t := 1;
    for k in 1:30 loop
      t := t*(x/2)^2/k^2;
      y := y + t;
    end for;
  end I0;
  function I1
    input Real x;
    output Real y;
  protected
    Real t;
  algorithm
    t := x/2;
    y := t;
    for k in 1:30 loop
      t := t*(x/2)^2/(k*(k + 1));
      y := y + t;
    end for;
  end I1;
  parameter Integer nR=3;
  parameter Integer nZ=5;
  parameter Real L=0.1;
  parameter Real R=0.05;
  parameter Real q0=1e6;
  parameter Real b=pi/L;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_2D rod(
    exposeState_a1=false,
    exposeState_a2=false,
    T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_z(nR=nR,nZ=nZ,r_inner=0,r_outer=R,length_z=L),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.ParabolicFlux,
    redeclare model InternalHeatModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.VolumetricHeatGeneration(
      q_ppps={{q0*(cos(b*L*(j - 1)/nZ) - cos(b*L*j/nZ))/(b*L/nZ) for j in 1:nZ} for i in 1:nR}));
  BC.Adiabatic_multi ra(nPorts=nZ);
  BC.Temperature_multi za(nPorts=nR,T=fill(300,nR)), zb(nPorts=nR,T=fill(300,nR)), rs(nPorts=nZ,T=fill(300,nZ));
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_3D cyl(
    exposeState_a1=false,
    exposeState_a2=true,
    exposeState_a3=false,
    T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D(nR=3,nTheta=4,nZ=2,r_inner=0,r_outer=0.05,length_z=0.1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3.ParabolicFlux,
    redeclare model InternalHeatModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3.VolumetricHeatGeneration(q_ppp=1e6));
  BC.Adiabatic_multi ca[4](each nPorts=2), cza[3](each nPorts=4), czb[3](each nPorts=4);
  BC.Temperature_multi cs[4](each nPorts=2,each T=fill(300,2));
  parameter Integer nT=8 "Sectors of the ring";
  parameter Real dt=2*pi/nT;
  parameter Real A=100/(2 + 1/2);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_2D ring(
    exposeState_a1=false,
    exposeState_a2=true,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_theta(nR=4,nTheta=nT,r_inner=1,r_outer=2,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.ParabolicFlux,
    T_a1_start=300);
  BC.Adiabatic_multi rga(nPorts=nT);
  BC.Temperature_multi rgs(nPorts=nT,T={300 + 100*(sin(dt*j) - sin(dt*(j - 1)))/dt for j in 1:nT});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={-sum(rod.port_b1.Q_flow),cyl.port_a1[1, 1].T,sum(max(0, ring.port_b1[j].Q_flow) for j in 1:nT)},
    x_reference={2*pi*R*2*q0/b^2*I1(b*R)/I0(b*R),300 + 1e6*0.05^2/4/20,20*A*(1 - 1/4)*2*2})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ring.port_a1, rga.port);
  connect(ring.port_b1, rgs.port);
  connect(ring.port_a2, ring.port_b2);
  connect(rod.port_a1, ra.port);
  connect(rod.port_b1, rs.port);
  connect(rod.port_a2, za.port);
  connect(rod.port_b2, zb.port);
  for j in 1:4 loop
    connect(cyl.port_a1[j, :], ca[j].port);
    connect(cyl.port_b1[j, :], cs[j].port);
  end for;
  for i in 1:3 loop
    connect(cyl.port_a3[i, :], cza[i].port);
    connect(cyl.port_b3[i, :], czb[i].port);
    for k in 1:2 loop
      connect(cyl.port_a2[i, k], cyl.port_b2[i, k]);
    end for;
  end for;
  annotation (experiment(StopTime=2e7, Tolerance=1e-8), Documentation(info="<html>
<p>The heat through the surface of a rod with sine-shaped power (exact: modified Bessel functions) and the axis temperature of a uniformly heated cylinder divided in three dimensions, and the heat through a thick closed ring with a cosine surface temperature (exact values).</p>
</html>"));
end ParabolicFlux_2D3D;
