within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model TotalHeat_UnequalVolumes "Tubes with a given total heat that is shared equally by volumes of unequal size"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Fluid.Types.Dynamics;
  parameter Integer N=3 "Tubes in parallel";
  parameter SI.Length dzs[2]={0.1,0.3} "Uneven slices along the tube";
  SI.HeatFlowRate Q=1200*(1 + time) "Heat of all tubes";
  DM.Conduction_1D tube1(nParallel=N, energyDynamics=Dynamics.SteadyState, exposeState_a1=false, T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=4, r_inner=0.004, r_outer=0.02, length_z=0.4),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.TotalHeatGeneration(Q_gen=Q));
  DM.Conduction_2D tube2(nParallel=N, energyDynamics=Dynamics.SteadyState, exposeState_a1=false, T_a1_start=300,
    adiabaticDims={false,true},
    exposeState_b2=true,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_z(nR=4, nZ=2, r_inner=0.004, r_outer=0.02, dzs={{dzs[k] for k in 1:2} for i in 1:4}),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.TotalHeatGeneration(Q_gen=Q));
  DM.Conduction_3D tube3(nParallel=N, energyDynamics=Dynamics.SteadyState, exposeState_a1=false, T_a1_start=300,
    adiabaticDims={false,true,true},
    exposeState_b2=true,
    exposeState_b3=true,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D(nR=4, nTheta=3, nZ=2, r_inner=0.004, r_outer=0.02, dzs={{{dzs[k] for k in 1:2} for j in 1:3} for i in 1:4}),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.TotalHeatGeneration(Q_gen=Q));
  // The same tube with the heat spread evenly over its volume, for comparison
  DM.Conduction_1D even(nParallel=N, energyDynamics=Dynamics.SteadyState, exposeState_a1=false, T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=4, r_inner=0.004, r_outer=0.02, length_z=0.4),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.VolumetricHeatGeneration(
      q_ppp=Q/(N*Modelica.Constants.pi*(0.02^2 - 0.004^2)*0.4)));
  BC.Temperature s1(T=300), s2[2](each T=300), s3[3,2](each T=300), sEven(T=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={tube1.materials[1].T,tube2.materials[1, 1].T,tube2.materials[1, 2].T,
        tube3.materials[1, 2, 1].T,tube3.materials[2, 3, 2].T,-sum(tube3.port_b1.Q_flow),even.materials[1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(tube1.port_b1, s1.port);
  connect(tube2.port_b1, s2.port);
  connect(tube3.port_b1, s3.port);
  connect(even.port_b1, sEven.port);
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TotalHeatGeneration</code> in one, two and three dimensions. Three parallel tubes, 0.4 m long, make 1200 to
2400 W together. Each is divided into four rings of equal thickness, so of unequal volume, in 2-D also into slices of 0.1 and 0.3 m and in 3-D also
into three sectors. Every volume gets the same heat. The slices and sectors are insulated from each other, the inner surface is insulated and the outer surface is at 300 K.</p>
<p>x[1]: temperature of the innermost ring in 1-D. x[2], x[3]: the same in the short and the long slice in 2-D. x[4]: innermost ring of the
short slice in 3-D. x[5]: second ring of the long slice in 3-D. x[6]: heat through the outer surface. x[7]: innermost ring with the same total spread
evenly over the volume by <code>VolumetricHeatGeneration</code>.</p>
<p>Status: validated (reference: the resistances between the rings in series, outside Modelica).</p>
</html>"));
end TotalHeat_UnequalVolumes;
