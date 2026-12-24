within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model FixedMass_HeatBalance
  "Heat taken by walls in 1-D, 2-D and 3-D over a whole transient, and a strip that moves through its volumes"
  extends TRANSFORM.Icons.Example;
  package Steel = TRANSFORM.Media.Solids.SS304_TRACE;
  package Zr = TRANSFORM.Media.Solids.ZrNb_E125;
  package UC = TRANSFORM.Media.Solids.UC;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection;
  import Modelica.Fluid.Types.Dynamics;
  // Walls from 300 K in surroundings of 900 K
  DM.Conduction_1D wall_1D(
    exposeState_a1=false,
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_1D (nX=4, length_x=0.02, length_y=0.1, length_z=0.1),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=300) annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  DM.Conduction_2D wall_2D(
    exposeState_a1=false,
    redeclare package Material = Zr,
    redeclare model Geometry = Geo.Cylinder_2D_r_z (nR=3, nZ=2, r_inner=0.02, r_outer=0.03, length_z=0.1),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=300,
    T_a2_start=300) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  DM.Conduction_3D wall_3D(
    exposeState_a1=false,
    redeclare package Material = UC,
    redeclare model Geometry = Geo.Plane_3D (nX=2, nY=2, nZ=2, length_x=0.02, length_y=0.03, length_z=0.04),
    energyDynamics=Dynamics.FixedInitial,
    Ts_start=fill(300, 2, 2, 2)) annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  Convection c_1D(surfaceArea=0.01, alpha=2000) annotation (Placement(transformation(extent={{-70,60},{-90,80}})));
  Convection c_2D[2](each surfaceArea=Modelica.Constants.pi*0.04*0.05, each alpha=2000) annotation (Placement(transformation(extent={{-70,30},{-90,50}})));
  Convection c_3D[2,2](each surfaceArea=0.03*0.04/4, each alpha=2000) annotation (Placement(transformation(extent={{-70,0},{-90,20}})));
  BC.Temperature hot_1D(T=900), hot_2D[2](each T=900), hot_3D[2,2](each T=900);
  SI.Energy E_1D(start=0, fixed=true) "Heat taken by wall_1D";
  SI.Energy E_2D(start=0, fixed=true) "Heat taken by wall_2D";
  SI.Energy E_3D(start=0, fixed=true) "Heat taken by wall_3D";
  // Masses from the size and the density at 25 degC, by hand; 1 J added on both sides for the start
  Real r_1D=(E_1D + 1)/(1.5789333153349*(sum(Steel.specificEnthalpy_T(wall_1D.materials[i].T) for i in 1:4)/4 - Steel.specificEnthalpy_T(300)) + 1)
    "Heat taken over the heat in the wall";
  Real r_2D=(E_2D + 1)/(sum(m_2D[i]/2*(Zr.specificEnthalpy_T(wall_2D.materials[i, j].T) - Zr.specificEnthalpy_T(300)) for i in 1:3, j in 1:2) + 1)
    "Heat taken over the heat in the wall";
  Real r_3D=(E_3D + 1)/(0.32135485725464*(sum(UC.specificEnthalpy_T(wall_3D.materials[i, j, k].T) for i in 1:2, j in 1:2, k in 1:2)/8 - UC.specificEnthalpy_T(300)) + 1)
    "Heat taken over the heat in the wall";
  parameter SI.Mass m_2D[3]={0.2982142539,0.3440933699,0.3899724859} "Mass of the three rings, by hand";
  // Strips drawn at 2 mm/s from 1100 K through surroundings of 300 K, in both directions
  DM.Conduction_1D strip(
    exposeState_a1=false,
    exposeState_b1=false,
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_1D (nX=10, length_x=0.2, length_y=0.1, length_z=0.005),
    velocity_1=0.002,
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=1000,
    T_b1_start=500) annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  DM.Conduction_1D strip_back(
    exposeState_a1=false,
    exposeState_b1=false,
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_1D (nX=10, length_x=0.2, length_y=0.1, length_z=0.005),
    velocity_1=-0.002,
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=500,
    T_b1_start=1000) annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  BC.Temperature T_a(T=1100) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  BC.Temperature T_b(T=300) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  BC.Temperature T_a_back(T=300) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  BC.Temperature T_b_back(T=1100) annotation (Placement(transformation(extent={{60,-80},{40,-60}})));
  Convection c_strip[10](each surfaceArea=0.004, each alpha=200), c_back[10](each surfaceArea=0.004, each alpha=200);
  BC.Temperature cold[10](each T=300), cold_back[10](each T=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={r_1D,r_2D,r_3D,E_1D,E_2D,E_3D,strip.materials[5].T,strip.materials[10].T,strip_back.materials[1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(E_1D) = wall_1D.port_a1.Q_flow;
  der(E_2D) = sum(wall_2D.port_a1.Q_flow);
  der(E_3D) = sum(wall_3D.port_a1.Q_flow);
  connect(wall_1D.port_a1, c_1D.port_a);
  connect(c_1D.port_b, hot_1D.port);
  connect(wall_2D.port_a1, c_2D.port_a);
  connect(c_2D.port_b, hot_2D.port);
  connect(wall_3D.port_a1, c_3D.port_a);
  connect(c_3D.port_b, hot_3D.port);
  connect(T_a.port, strip.port_a1);
  connect(strip.port_b1, T_b.port);
  connect(T_a_back.port, strip_back.port_a1);
  connect(strip_back.port_b1, T_b_back.port);
  connect(strip.port_external, c_strip.port_a);
  connect(c_strip.port_b, cold.port);
  connect(strip_back.port_external, c_back.port_a);
  connect(c_back.port_b, cold_back.port);
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat balance of walls whose density falls with temperature. Walls of steel (1-D), a zirconium alloy (2-D, a pipe) and uranium
carbide (3-D) at 300 K are heated on one side by surroundings of 900 K until they are at 900 K: at any time the heat taken is the mass, from the size and the
density at 25 &deg;C, times the rise of the specific enthalpy. Two steel strips move at 2 mm/s from 1100 K through ten volumes, one along the first dimension
and one against it, and are cooled on the way.</p>
<p>x[1] to x[3]: heat taken over mass times rise of the average enthalpy, 1. x[4] to x[6]: heat taken by the three walls. x[7], x[8]: temperature of volumes 5
and 10 of the first strip. x[9]: temperature of volume 1 of the second strip, the last one its material passes.</p>
<p>Status: validated (reference: heat balance by hand; for the strips a separate solution of the steady heat balances of ten volumes with the same mass flow
rate at every face).</p>
</html>"));
end FixedMass_HeatBalance;
