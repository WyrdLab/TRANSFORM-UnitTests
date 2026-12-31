within TRANSFORMTest.Media.Solids;
model MetalFuels_RodHeatedAndCooled "Metal fuel in a rod and in divided solids that store heat with the heat capacity, through the change of structure and back"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Time period=1000 "Time of one heating and cooling";
  Real q(unit="W/m3")=5e6*cos(2*pi*time/period) "Heat per volume, evenly in all solids";
  DM.ClassicalMethod.Cylinder_FD rod(
    redeclare package Material = TRANSFORM.Media.Solids.UZr,
    nR=3,
    nZ=3,
    r_inner=0,
    r_outer=0.005,
    length=0.1,
    use_q_ppp=true,
    q_ppp_input=fill(q, 3, 3),
    energyDynamics=Dynamics.FixedInitial,
    Tref=900) "Fuel of the fuel rod models" annotation (Placement(transformation(extent={{-80,0},{-60,20}})));
  DM.ModelicaMethod.Conduction_1D parts_1D(
    redeclare package Material = TRANSFORM.Media.Solids.UPuZr,
    redeclare model Geometry = Geo.Plane_1D (nX=3, length_x=0.01, length_y=0.1, length_z=0.1),
    Q_gen=fill(q*1e-4/3, 3),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=840) annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  DM.ModelicaMethod.Conduction_12D parts_2D(
    redeclare package Material = TRANSFORM.Media.Solids.UZr,
    redeclare model Geometry = Geo.Plane_2D (nX=2, nY=2, length_x=0.01, length_y=0.1, length_z=0.1),
    use_dim2=true,
    Q_gen=fill(q*1e-4/4, 2, 2),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=920) annotation (Placement(transformation(extent={{0,0},{20,20}})));
  DM.ModelicaMethod.Conduction_123D parts_3D(
    redeclare package Material = TRANSFORM.Media.Solids.UPuZr,
    redeclare model Geometry = Geo.Plane_3D (nX=2, nY=2, nZ=2, length_x=0.01, length_y=0.1, length_z=0.1),
    use_dim2=true,
    use_dim3=true,
    Q_gen=fill(q*1e-4/8, 2, 2, 2),
    energyDynamics=Dynamics.FixedInitial,
    Ts_start=fill(860, 2, 2, 2)) annotation (Placement(transformation(extent={{40,0},{60,20}})));
  Real n=sum({if rod.solutionMethod.above[i, 2, 2] then 1 else 0 for i in 1:3}) "Temperatures of Material.Ts_event below that of the rod";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={rod.solutionMethod.Ts[2, 2],parts_1D.unitCell[2].T,parts_2D.unitCell[1, 2].T,parts_3D.unitCell[2, 1, 2].T,n})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test: insulated solids of U-10Zr and U-15Pu-10Zr are heated evenly for a quarter of a period, cooled for half of it and heated again, with a power that follows a cosine. They pass through the change of structure twice.
All of them store heat with the heat capacity, not with the enthalpy, so a long time step could pass over the change and lose its heat.</p>
<p>x[1] to x[4]: temperature [K] of a rod of <code>Cylinder_FD</code> and of <code>Conduction_1D</code>, <code>Conduction_12D</code> and <code>Conduction_123D</code>. x[5]: how many of the three temperatures at which the solver has to stop lie below that of the rod.</p>
<p>Status: validated (reference: energy balance, mass at 25 &deg;C times enthalpy equals the heat supplied, solved for the temperature outside Modelica).</p>
</html>"));
end MetalFuels_RodHeatedAndCooled;
