within TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels;
model OldPackageName
  "Walls of a model that still uses the old name of the package, DiscritizedModels"
  extends TRANSFORM.Icons.Example;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  package Old = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D wall(
    redeclare package Material = Steel,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (
      nX=5, length_x=0.1, length_y=1, length_z=1),
    redeclare model InternalHeatModel = Old.BaseClasses.Dimensions_1.GenericHeatGeneration (Q_gens=fill(1000, 5)),
    T_a1_start=300,
    T_b1_start=300) "Class and closure model by the old name"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  model UserWall "A user's wall, extended from the old name"
    extends Old.Conduction_1D(
      redeclare package Material = Steel,
      redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (
        nX=5, length_x=0.1, length_y=1, length_z=1),
      T_a1_start=300,
      T_b1_start=300);
  end UserWall;
  UserWall userWall annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold[2](each T=300)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature hot[2](each T=400)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={-(wall.port_a1.Q_flow + wall.port_b1.Q_flow),userWall.port_b1.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(cold[1].port, wall.port_a1) annotation (Line(points={{-40,0},{-30,0},{-30,30},{-7,30}}, color={191,0,0}));
  connect(wall.port_b1, hot[1].port) annotation (Line(points={{7,30},{30,30},{30,0},{40,0}}, color={191,0,0}));
  connect(cold[2].port, userWall.port_a1) annotation (Line(points={{-40,0},{-30,0},{-30,-30},{-7,-30}}, color={191,0,0}));
  connect(userWall.port_b1, hot[2].port) annotation (Line(points={{7,-30},{30,-30},{30,0},{40,0}}, color={191,0,0}));
  annotation (experiment(StopTime=4000, __Dymola_NumberOfIntervals=100, Tolerance=1e-6, __Dymola_Algorithm="Dassl"));
end OldPackageName;
