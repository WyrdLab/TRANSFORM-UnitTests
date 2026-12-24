within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model ClosedRings_States "Closed rings of unequal sectors in 2-D and 3-D, for each choice of the exposed states"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_50_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  model Rings "Three rings heated in sector 1 and cooled in sector 3, their ends connected"
    parameter Boolean exposeState_a "State of the first sector at the port";
    parameter Boolean exposeState_b "State of the last sector at the port";
    input SI.HeatFlowRate Q "Heat into sector 1 of each ring";
    parameter Integer n=5 "Sectors";
    parameter SI.Angle dtheta[n]=2*Modelica.Constants.pi*{0.1,0.2,0.3,0.25,0.15} "Angles of the sectors";
    DM.Conduction_2D ring_1(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      T_a1_start=300,
      T_a2_start=300,
      exposeState_a1=exposeState_a,
      exposeState_b1=exposeState_b,
      redeclare model Geometry = Geo.Cylinder_2D_theta_z(nTheta=n, nZ=1, r_inner=0.1, r_outer=0.12, length_z=0.5, dthetas={{dtheta[j]} for j in 1:n}),
      redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.GenericHeatGeneration (Q_gens={{if j == 1 then Q else 0} for j in 1:n})) "2-D, around in dimension 1";
    DM.Conduction_2D ring_2(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      T_a1_start=300,
      T_a2_start=300,
      exposeState_a2=exposeState_a,
      exposeState_b2=exposeState_b,
      redeclare model Geometry = Geo.Cylinder_2D_r_theta(nR=1, nTheta=n, r_inner=0.1, r_outer=0.12, length_z=0.5, dthetas={dtheta}),
      redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.GenericHeatGeneration (Q_gens={{if j == 1 then Q else 0 for j in 1:n}})) "2-D, around in dimension 2";
    DM.Conduction_3D ring_3(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      T_a1_start=300,
      T_a2_start=300,
      T_a3_start=300,
      exposeState_a2=exposeState_a,
      exposeState_b2=exposeState_b,
      redeclare model Geometry = Geo.Cylinder_3D(nR=1, nTheta=n, nZ=1, r_inner=0.1, r_outer=0.12, length_z=0.5, dthetas={{{dtheta[j]} for j in 1:n}}),
      redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.GenericHeatGeneration (Q_gens={{{if j == 1 then Q else 0} for j in 1:n}})) "3-D, around in dimension 2";
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature sink[3](each T=300);
    SI.TemperatureDifference dT_2D=0.5*(ring_1.materials[1, 1].T + ring_2.materials[1, 1].T) - 300 "Heated above cooled sector, mean of the 2-D rings";
    SI.TemperatureDifference dT_3D=ring_3.materials[1, 1, 1].T - 300 "Heated above cooled sector, 3-D";
  equation
    connect(ring_1.port_a1, ring_1.port_b1);
    connect(ring_2.port_a2, ring_2.port_b2);
    connect(ring_3.port_a2, ring_3.port_b2);
    connect(sink[1].port, ring_1.port_external[3, 1]);
    connect(sink[2].port, ring_2.port_external[1, 3]);
    connect(sink[3].port, ring_3.port_a1[3, 1]);
  end Rings;
  parameter SI.HeatFlowRate Q=100 "Heat into sector 1 of each ring";
  Rings first(exposeState_a=true, exposeState_b=false, Q=Q);
  Rings last(exposeState_a=false, exposeState_b=true, Q=Q);
  Rings none(exposeState_a=false, exposeState_b=false, Q=Q);
  Rings both(exposeState_a=true, exposeState_b=true, Q=Q);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={first.dT_2D,last.dT_2D,none.dT_2D,both.dT_2D,first.dT_3D,last.dT_3D,none.dT_3D,both.dT_3D})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the step across the seam of a closed ring, where the last sector meets the first. Steady rings of five sectors of 36, 72,
108, 90 and 54 degrees are heated in sector 1 with 100 W and cooled at 300 K in sector 3: two rings of <code>Conduction_2D</code>, one
divided first around the axis and one second, and a ring of <code>Conduction_3D</code>.</p>
<p>x[1] to x[4]: heated above cooled sector, mean of the two 2-D rings, with the state exposed at the first port, at the last port, at none and
at both. x[5] to x[8]: the same for the 3-D ring.</p>
<p>The step across the seam goes from the center of the last sector to the center of the first. With both states exposed, the first and the last
sector have the same temperature, that of the seam: the steps to their neighbors then start at the seam.</p>
<p>Status: validated (reference: two thermal resistances in parallel around the ring, by hand).</p>
</html>"));
end ClosedRings_States;
