within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model FixedMass_ChangingSize "Heated walls whose size changes in time keep their material"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.SS316;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Constants.pi;
  parameter SI.HeatFlowRate Q=1e6 "Heat given to each wall";
  SI.Length r_o=0.06 + 0.003*sin(2*pi*time) "Outer radius";
  SI.Volume V=pi*(r_o^2 - 0.05^2) "Volume of each wall, 1 m long";
  DM.Conduction_1D wall_1D(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r (nR=3, r_inner=0.05, r_outer=r_o),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.GenericHeatGeneration (Q_gen=Q/3),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=600) annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  DM.Conduction_2D wall_2D(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_z (nR=3, nZ=2, r_inner=0.05, r_outer=r_o),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.GenericHeatGeneration (Q_gen=Q/6),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=600,
    T_a2_start=600) annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  DM.Conduction_3D wall_3D(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D (nR=2, nTheta=2, nZ=1, r_inner=0.05, r_outer=r_o),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.GenericHeatGeneration (Q_gen=Q/4),
    energyDynamics=Dynamics.FixedInitial,
    Ts_start=fill(600, 2, 2, 1)) annotation (Placement(transformation(extent={{0,40},{20,60}})));
  DM.HMTransfer_1D wall_trace(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r (nR=3, r_inner=0.05, r_outer=r_o),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.GenericHeatGeneration (Q_gen=Q/3),
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient (D_ab0=1e-9),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=600,
    C_a1_start={2}) annotation (Placement(transformation(extent={{40,40},{60,60}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia volume_withMedia(
    redeclare package Material = TRANSFORM.Media.Solids.SS304_TRACE,
    V=V,
    Q_gen=Q,
    energyDynamics=Dynamics.FixedInitial,
    T_start=600) annotation (Placement(transformation(extent={{-80,-20},{-60,0}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume volume(
    V=V,
    d=7990,
    cp=500,
    Q_gen=Q,
    energyDynamics=Dynamics.FixedInitial,
    T_start=600) annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_Cylinder simpleWall(
    redeclare package Material = Mat,
    length=1,
    r_inner=0.05,
    r_outer=r_o,
    Q_gen=Q,
    energyDynamics=Dynamics.FixedInitial,
    T_start=600) annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_noMedia simpleWall_noMedia(
    th=r_o - 0.05,
    surfaceArea=pi*(r_o + 0.05),
    d=7990,
    cp=500,
    Q_gen=Q,
    energyDynamics=Dynamics.FixedInitial,
    T_start=600) annotation (Placement(transformation(extent={{40,-20},{60,0}})));
  DM.ClassicalMethod.Cylinder_FD rod_FD(
    redeclare package Material = Mat,
    nR=3,
    nZ=3,
    r_outer=sqrt(r_o^2 - 0.05^2),
    length=1,
    use_q_ppp=true,
    energyDynamics=Dynamics.FixedInitial,
    Tref=600) "Solid rod with the volume V" annotation (Placement(transformation(extent={{-80,-80},{-60,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={sum(wall_1D.ms .* wall_1D.materials.T)/sum(wall_1D.ms),sum(wall_2D.ms .* wall_2D.materials.T)/sum(wall_2D.ms),
        sum(wall_3D.ms .* wall_3D.materials.T)/sum(wall_3D.ms),wall_trace.Cs[2, 1],volume_withMedia.material.T,volume.T,simpleWall.material.T,simpleWall_noMedia.T,rod_FD.solutionMethod.Ts[2, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  rod_FD.q_ppp_input = fill(Q/V, 3, 3);
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for walls whose geometry changes in time. Insulated steel cylinders at 600 K, 1 m long, inner radius 50 mm, get 1 MW each while the outer
radius goes from 60 mm to 63, 57 and back to 60 mm. The material stays, so the temperature rises as that of the mass at the start and stretching or
compressing the wall does not change it. The moles of a trace substance stay too, so its concentration follows the volume.</p>
<p>x[1] to x[3]: average temperature of <code>Conduction_1D</code>, <code>Conduction_2D</code> and <code>Conduction_3D</code>. x[4]: concentration in
<code>HMTransfer_1D</code>, 2 mol/m3 at the start. x[5] to x[8]: temperature of <code>UnitVolume_withMedia</code> (steel with a density that falls with
temperature), <code>UnitVolume</code>, <code>SimpleWall_Cylinder</code> and <code>SimpleWall_noMedia</code>. x[9]: temperature of a solid rod of the
same volume in <code>Cylinder_FD</code>.</p>
<p>Status: validated (reference: heat and mole balance of a fixed mass by hand).</p>
</html>"));
end FixedMass_ChangingSize;
