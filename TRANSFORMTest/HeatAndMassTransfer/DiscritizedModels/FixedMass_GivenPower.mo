within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model FixedMass_GivenPower
  "Insulated steel solids at 900 K whose volumes get the same power per mass stay uniform"
  extends TRANSFORM.Icons.Example;
  package Steel = TRANSFORM.Media.Solids.SS304_TRACE;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Constants.pi;
  parameter Real q(unit="W/kg")=1000 "Heat given per mass";
  parameter SI.Density d=7894.66658 "Density of the steel at 25 degC, by hand";
  // Masses from the sizes, not from the models
  parameter SI.Length r[4]={0.02,0.022,0.025,0.03} "Radii between the rings";
  parameter SI.Length dz[2]={0.04,0.06} "Heights of the rings";
  parameter SI.Mass m_1D[3]={d*pi*(r[i + 1]^2 - r[i]^2)*0.1 for i in 1:3};
  parameter SI.Mass m_2D[3,2]={{d*pi*(r[i + 1]^2 - r[i]^2)*dz[j] for j in 1:2} for i in 1:3};
  parameter SI.Mass m_3D[2,2,2]={{{d*0.01*i*(0.02*j - 0.01)*0.02*k for k in 1:2} for j in 1:2} for i in 1:2};
  parameter SI.Mass m_hx[2,2]={{d*pi*((0.01 + 0.002*i)^2 - (0.008 + 0.002*i)^2)*0.5 for j in 1:2} for i in 1:2} "Of one tube";
  parameter SI.Length r_FD[4]={0.02,0.0225,0.0275,0.03} "Radii between the nodes of cylinder_FD";
  parameter SI.Length dz_FD[3]={0.025,0.05,0.025} "Heights of the nodes of cylinder_FD";
  parameter SI.Mass m_FD[3,3]={{d*pi*(r_FD[i + 1]^2 - r_FD[i]^2)*dz_FD[j] for j in 1:3} for i in 1:3};
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall simpleWall(
    redeclare package Material = Steel,
    th=0.02,
    surfaceArea=0.05,
    Q_gen=q*d*0.02*0.05,
    energyDynamics=Dynamics.FixedInitial,
    T_start=900) annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_Cylinder simpleWall_Cylinder(
    redeclare package Material = Steel,
    length=0.1,
    r_inner=0.02,
    r_outer=0.03,
    Q_gen=q*sum(m_1D),
    energyDynamics=Dynamics.FixedInitial,
    T_start=900) annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  DM.Conduction_2D wall_2D(
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Cylinder_2D_r_z (nR=3, nZ=2, r_inner=0.02,
      drs={{0.002,0.002},{0.003,0.003},{0.005,0.005}}, dzs={{0.04,0.06},{0.04,0.06},{0.04,0.06}}),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.GenericHeatGeneration (Q_gens=q*m_2D),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=900,
    T_a2_start=900) annotation (Placement(transformation(extent={{0,40},{20,60}})));
  DM.Conduction_3D wall_3D(
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_3D (nX=2, nY=2, nZ=2,
      dxs={{{0.01,0.01},{0.01,0.01}},{{0.02,0.02},{0.02,0.02}}},
      dys={{{0.01,0.01},{0.03,0.03}},{{0.01,0.01},{0.03,0.03}}},
      dzs={{{0.02,0.04},{0.02,0.04}},{{0.02,0.04},{0.02,0.04}}}),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.GenericHeatGeneration (Q_gens=q*m_3D),
    energyDynamics=Dynamics.FixedInitial,
    Ts_start=fill(900, 2, 2, 2)) annotation (Placement(transformation(extent={{40,40},{60,60}})));
  DM.ClassicalMethod.Cylinder_FD cylinder_FD(
    redeclare package Material = Steel,
    nR=3,
    nZ=3,
    r_inner=0.02,
    r_outer=0.03,
    length=0.1,
    use_q_ppp=true,
    energyDynamics=Dynamics.FixedInitial,
    Tref=900) annotation (Placement(transformation(extent={{-80,0},{-60,20}})));
  // Same steel, but cp = 500 J/(kg.K): these classes store m*cp*(T - T_reference)
  DM.ModelicaMethod.Conduction_1D parts_1D(
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Cylinder_1D_r (nR=3, r_inner=0.02, drs={0.002,0.003,0.005}, length_z=0.1),
    use_HeatCapacity=true,
    cp=500,
    Q_gen=q*m_1D,
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=900) annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  DM.ModelicaMethod.Conduction_12D parts_2D(
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Cylinder_2D_r_z (nR=3, nZ=2, r_inner=0.02,
      drs={{0.002,0.002},{0.003,0.003},{0.005,0.005}}, dzs={{0.04,0.06},{0.04,0.06},{0.04,0.06}}),
    use_dim2=true,
    use_HeatCapacity=true,
    cp=500,
    Q_gen=q*m_2D,
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=900,
    T_a2_start=900) annotation (Placement(transformation(extent={{0,0},{20,20}})));
  DM.ModelicaMethod.Conduction_123D parts_3D(
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_3D (nX=2, nY=2, nZ=2,
      dxs={{{0.01,0.01},{0.01,0.01}},{{0.02,0.02},{0.02,0.02}}},
      dys={{{0.01,0.01},{0.03,0.03}},{{0.01,0.01},{0.03,0.03}}},
      dzs={{{0.02,0.04},{0.02,0.04}},{{0.02,0.04},{0.02,0.04}}}),
    use_dim2=true,
    use_dim3=true,
    use_HeatCapacity=true,
    cp=500,
    Q_gen=q*m_3D,
    energyDynamics=Dynamics.FixedInitial,
    Ts_start=fill(900, 2, 2, 2)) annotation (Placement(transformation(extent={{40,0},{60,20}})));
  // Three tubes; almost no heat between the fluids and the tube wall
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hx(
    redeclare package Medium_tube = Water,
    redeclare package Medium_shell = Water,
    redeclare package Material_wall = Steel,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (
        nV=2, nR=2, nTubes=3, dimension_tube=0.02, th_wall=0.004, length_tube=1, dimension_shell=0.05, length_shell=1),
    redeclare model HeatTransfer_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=1e-6),
    redeclare model HeatTransfer_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=1e-6),
    redeclare model InternalHeatModel_wall = DM.BaseClasses.Dimensions_2.GenericHeatGeneration (Q_gens=3*q*m_hx),
    energyDynamics={Dynamics.DynamicFreeInitial,Dynamics.DynamicFreeInitial,Dynamics.FixedInitial},
    p_a_start_tube=2e5,
    p_b_start_tube=2e5,
    p_a_start_shell=2e5,
    p_b_start_shell=2e5,
    m_flow_a_start_tube=0.05,
    m_flow_a_start_shell=0.05,
    Ts_start_wall=fill(900, 2, 2)) annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in(
    redeclare package Medium = Water,
    m_flow=0.05,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out(
    redeclare package Medium = Water,
    p=2e5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{60,-70},{40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in(
    redeclare package Medium = Water,
    m_flow=0.05,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out(
    redeclare package Medium = Water,
    p=2e5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=16, x={simpleWall.material.T,simpleWall_Cylinder.material.T,min(wall_2D.materials.T),max(wall_2D.materials.T),
        min(wall_3D.materials.T),max(wall_3D.materials.T),min(cylinder_FD.solutionMethod.Ts),max(cylinder_FD.solutionMethod.Ts),min(hx.tubeWall.materials.T),
        max(hx.tubeWall.materials.T),min(parts_1D.unitCell.T),max(parts_1D.unitCell.T),min(parts_2D.unitCell.T),max(parts_2D.unitCell.T),min(parts_3D.unitCell.T),
        max(parts_3D.unitCell.T)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:3, j in 1:3 loop
    cylinder_FD.q_ppp_input[i, j] = q*m_FD[i, j]/cylinder_FD.solutionMethod.Vs[i, j];
  end for;
  connect(tube_in.ports[1], hx.port_a_tube) annotation (Line(points={{-40,-60},{-10,-60}}, color={0,127,255}));
  connect(hx.port_b_tube, tube_out.ports[1]) annotation (Line(points={{10,-60},{40,-60}}, color={0,127,255}));
  connect(shell_in.ports[1], hx.port_a_shell) annotation (Line(points={{40,-30},{20,-30},{20,-55.4},{10,-55.4}}, color={0,127,255}));
  connect(hx.port_b_shell, shell_out.ports[1]) annotation (Line(points={{-10,-55.4},{-20,-55.4},{-20,-30},{-40,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Interval=5, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the mass of every volume. Insulated solids of a steel whose density falls with temperature start at 900 K, and each of their volumes gets
1 kW per kg of its mass. The masses are calculated in the test from the sizes and the density at 25 &deg;C, so all volumes of all solids have the same
temperature at any time, and a volume with another mass, also a single corner, shows. The volumes of a wall have different sizes.</p>
<p>x[1], x[2]: temperature of <code>SimpleWall</code> and <code>SimpleWall_Cylinder</code>. Then the lowest and the highest temperature of
<code>Conduction_2D</code> (x[3], x[4]), <code>Conduction_3D</code> (x[5], x[6]), <code>Cylinder_FD</code> (x[7], x[8]) and the tube wall of
<code>GenericDistributed_HX_withMass</code> (x[9], x[10]), and, with a heat capacity of 500 J/(kg.K), of <code>ModelicaMethod.Conduction_1D</code>
(x[11], x[12]), <code>Conduction_12D</code> (x[13], x[14]) and <code>Conduction_123D</code> (x[15], x[16]).</p>
<p>Status: validated (reference: specific enthalpy of the steel by hand, h(T) - h(900 K) = 1000 W/kg times time).</p>
</html>"));
end FixedMass_GivenPower;
