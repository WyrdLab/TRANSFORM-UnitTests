within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model OhmicHeat_2D3D "Heat of a current through a bar and through a disk, divided in one, two and three dimensions"
  extends TRANSFORM.Icons.Example;
  package Mat "Constant properties, 1.7e-8 Ohm.m"
    extends TRANSFORM.Media.Solids.CustomSolids.Lambda_300_d_7990_cp_500;
    redeclare function extends electricalResistivity
    algorithm
      rho_e := 1.7e-8;
    end electricalResistivity;
  end Mat;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  SI.Current I=50*(1 + time) "Current through the cross-section, along dimension 1";
  // Bar of 0.1 m x 0.02 m x 0.01 m, the current along the 0.1 m
  DM.Conduction_1D bar1(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=4, length_x=0.1, length_y=0.02, length_z=0.01),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.OhmicHeatGeneration(I=I));
  DM.Conduction_2D bar2(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D(nX=4, nY=2, length_x=0.1, length_y=0.02, length_z=0.01),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.OhmicHeatGeneration(I=I/2));
  DM.Conduction_3D bar3(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_3D(nX=4, nY=2, nZ=3, length_x=0.1, length_y=0.02, length_z=0.01),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.OhmicHeatGeneration(I=I/6));
  // Disk of 5 mm, the current from its hole of 0.02 m radius to its edge of 0.03 m radius
  DM.Conduction_2D disk(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_z(nR=10, nZ=2, r_inner=0.02, r_outer=0.03, length_z=0.005),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.OhmicHeatGeneration(I=I/2));
  // The same disk with few volumes: a wrong face area shows
  DM.Conduction_3D disk3(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D(nR=2, nTheta=3, nZ=2, r_inner=0.02, r_outer=0.03, length_z=0.005),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.OhmicHeatGeneration(I=I/6));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={sum(bar1.internalHeatModel.Q_flows),sum(bar2.internalHeatModel.Q_flows),
        sum(bar3.internalHeatModel.Q_flows),sum(disk.internalHeatModel.Q_flows),sum(disk3.internalHeatModel.Q_flows)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>OhmicHeatGeneration</code> in one, two and three dimensions, with a current of 50 to 100 A and a constant resistivity. The
volumes that lie side by side share the current equally.</p>
<p>x[1] to x[3]: heat in a bar divided 4, 4 x 2 and 4 x 2 x 3, the same for all. x[4]: heat in a disk with a hole, the current along the radius.
x[5]: the same disk divided 2 x 3 x 2, so that each volume has a small and a large face.</p>
<p>Status: validated (reference: resistance rho*L/A of the bar and rho*ln(r2/r1)/(2*pi*b) of the disk, by hand; for x[5] the sum
over two volumes with the mean of their face areas).</p>
</html>"));
end OhmicHeat_2D3D;
