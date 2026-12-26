within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model StartValues_OneDirection "Heated 2-D and 3-D solids with start values given for the first direction only"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  parameter Real q(unit="W/m3")=2e6 "Heat source, 0.5 K/s";
  DM.Conduction_2D plate(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D (nX=4, nY=3, length_x=0.2, length_y=0.1, length_z=0.5),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.VolumetricHeatGeneration (q_ppp=q),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=600) "One temperature";
  DM.Conduction_2D profile(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D (nX=4, nY=3, length_x=0.2, length_y=0.1, length_z=0.5),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.VolumetricHeatGeneration (q_ppp=q),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=650,
    T_b1_start=500) "Two temperatures";
  DM.HMTransfer_2D plate_C(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D (nX=3, nY=4, length_x=0.2, length_y=0.1, length_z=0.5),
    nC=2,
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_2.VolumetricMassGeneration (n_ppp={0.01,0.03}),
    energyDynamics=Dynamics.FixedInitial,
    C_a1_start={5,2});
  DM.HMTransfer_3D solid(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_3D (nX=3, nY=4, nZ=3, length_x=0.2, length_y=0.1, length_z=0.3),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.VolumetricHeatGeneration (q_ppp=1.5*q),
    nC=2,
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_3.VolumetricMassGeneration (n_ppp={0.02,0.04}),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=700,
    T_b1_start=760,
    C_a1_start={4,3},
    C_b1_start={6,8});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={plate.materials[2, 1].T,sum(profile.materials.T)/12,plate_C.Cs[2, 1, 2],sum(solid.materials.T)/36,
        sum(solid.Cs[:, :, :, 2])/36})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start values of <code>Conduction_2D</code>, <code>HMTransfer_2D</code> and <code>HMTransfer_3D</code> when only those of the first direction are given: the other
directions take their mean. The solids are insulated and have a source that is the same everywhere, so their means rise at a constant rate from the mean of the given values.</p>
<p>x[1]: temperature of a volume of a plate that starts at 600 K. x[2]: mean temperature of a plate that starts at 650 K on one side and 500 K on the other. x[3]: concentration of the second
of two substances. x[4], x[5]: mean temperature and mean concentration of the second substance in a block with a value for each side.</p>
<p>Status: validated (reference: mean of the given values and constant rates, by hand).</p>
</html>"));
end StartValues_OneDirection;
