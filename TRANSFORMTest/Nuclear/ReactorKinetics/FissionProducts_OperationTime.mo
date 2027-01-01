within TRANSFORMTest.Nuclear.ReactorKinetics;
model FissionProducts_OperationTime "Fission products that start with what one or two years of operation have made, and 100 days more at the same power"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package CoreGeometry = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
  model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=5000);
  parameter SI.Time year=3.15576e7 "One year";
  parameter SI.Power Q=4e8 "Fission power";
  parameter SI.Power Q_core=2e5 "Fission power of each core";
  record Products "Four products, one of each kind"
    extends RK.Data.FissionProducts.PartialFissionProduct(
      extraPropertiesNames={"decays","absorbs","neither","notMade"},
      fissionSourceNames={"U235"},
      fissionTypes={"thermal"},
      fissionYields={{{0.06}},{{0.01}},{{0.05}},{{0}}},
      lambdas={2e-5,0,0,1e-4},
      sigmasA={0,5e-25,0,0},
      parents=[[0,0,0,0]; [1,0,0,0]; [0,0,0,0]; [0,0,0,0]]);
  end Products;
  record Pair "A product that decays to a stable one"
    extends RK.Data.FissionProducts.PartialFissionProduct(
      extraPropertiesNames={"decays","stable"},
      fissionSourceNames={"U235"},
      fissionTypes={"thermal"},
      fissionYields={{{0.06}},{{0.01}}},
      lambdas={4e-8,0},
      sigmasA={0,0},
      parents=[[0,0]; [1,0]]);
  end Pair;
  record Groups "Two lumped groups, in which a decay can lead to the same group, with two fissile sources and two types of fission"
    extends RK.Data.FissionProducts.PartialFissionProduct(
      extraPropertiesNames={"first","second"},
      fissionSourceNames={"U235","Pu239"},
      fissionTypes={"thermal","fast"},
      fissionYields={{{0.05,0.04},{0.03,0.06}},{{0.01,0.02},{0.005,0.03}}},
      lambdas={4e-7,1e-7},
      sigmasA={0,1e-25},
      parents=[[0.2,0]; [0.7,0.4]]);
  end Groups;
  RK.Reactivity.FissionProducts long(
    redeclare record Data = RK.Data.FissionProducts.fissionProducts_91_U235_Pu239,
    fissionSources_start={1,0},
    fissionTypes_start={{1,0},{1,0}},
    Q_fission_start=3e9,
    V_start=10,
    SigmaF_start=15,
    t_operation=2*year,
    traceDynamics=Dynamics.FixedInitial) "91 products after two years";
  RK.PointKinetics_L1_powerBased kinetics(
    redeclare record Data_FP = Products,
    Q_nominal=Q,
    specifyPower=true,
    V=2,
    SigmaF_start=15,
    t_operation=year,
    traceDynamics=Dynamics.FixedInitial) "After one year";
  RK.Reactivity.FissionProducts groups(
    redeclare record Data = Groups,
    fissionSources_start={0.7,0.3},
    fissionTypes_start={{0.9,0.1},{0.6,0.4}},
    Q_fission_start=Q,
    V_start=2,
    SigmaF_start=15,
    t_operation=0.3*year,
    traceDynamics=Dynamics.FixedInitial) "After 0.3 years";
  RK.Reactivity.FissionProducts fresh(
    redeclare record Data = Groups,
    fissionSources_start={0.7,0.3},
    fissionTypes_start={{0.9,0.1},{0.6,0.4}},
    Q_fission_start=Q,
    V_start=2,
    SigmaF_start=15,
    t_operation=0,
    traceDynamics=Dynamics.FixedInitial) "Fresh fuel";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[3](redeclare each package Medium = Medium, each m_flow=5, each T=350, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[3](redeclare each package Medium = Medium, each p=5e5, each T=350, each nPorts=1);
  TRANSFORM.Nuclear.CoreSubchannels.Regions_1 bare(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare model Geometry = CoreGeometry.SquareSubChannel (length=1, pitch=0.014, rs_outer={0.005}),
    redeclare model HeatTransfer = HeatTransfer,
    redeclare record Data_FP = Pair,
    nParallel=100,
    specifyPower=true,
    Q_nominal=Q_core,
    Q_fission_start=Q_core,
    t_operation=year,
    p_a_start=5e5,
    T_a_start=350,
    Teffref_fuel=500,
    Teffref_coolant=350,
    fissionProductDynamics=Dynamics.FixedInitial,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState);
  TRANSFORM.Nuclear.CoreSubchannels.Regions_2 clad(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare package Material_2 = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = CoreGeometry.SquareSubChannel (length=1, pitch=0.014, rs_outer={0.0045,0.005}),
    redeclare model HeatTransfer = HeatTransfer,
    redeclare record Data_FP = Pair,
    nParallel=100,
    specifyPower=true,
    Q_nominal=Q_core,
    Q_fission_start=Q_core,
    t_operation=2*year,
    p_a_start=5e5,
    T_a_start=350,
    Teffref_fuel=500,
    Teffref_coolant=350,
    fissionProductDynamics=Dynamics.FixedInitial,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState);
  TRANSFORM.Nuclear.CoreSubchannels.Regions_3 gap(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare package Material_2 = TRANSFORM.Media.Solids.Helium,
    redeclare package Material_3 = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = CoreGeometry.SquareSubChannel (length=1, pitch=0.014, rs_outer={0.0044,0.0045,0.005}),
    redeclare model HeatTransfer = HeatTransfer,
    redeclare record Data_FP = Pair,
    nParallel=100,
    specifyPower=true,
    Q_nominal=Q_core,
    Q_fission_start=Q_core,
    t_operation=3*year,
    p_a_start=5e5,
    T_a_start=350,
    Teffref_fuel=500,
    Teffref_coolant=350,
    fissionProductDynamics=Dynamics.FixedInitial,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x={sum(long.mCs)/1e27,long.mCs[53]/1e22,long.mCs[58]/1e26,long.mCs[79]/1e22,kinetics.fissionProducts.mCs[2]/1e25,kinetics.fissionProducts.mCs[3]/1e25,
        bare.kinetics.fissionProducts.mCs[2]/1e22,clad.kinetics.fissionProducts.mCs[2]/1e22,gap.kinetics.fissionProducts.mCs[2]/1e22,groups.mCs[1]/1e24,groups.mCs[2]/1e24,fresh.mCs[2]/1e24})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], bare.port_a);
  connect(bare.port_b, sink[1].ports[1]);
  connect(source[2].ports[1], clad.port_a);
  connect(clad.port_b, sink[2].ports[1]);
  connect(source[3].ports[1], gap.port_a);
  connect(gap.port_b, sink[3].ports[1]);
  annotation (experiment(StopTime=8640000, Interval=86400, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the parameter <code>t_operation</code>. Fuel that was fresh up to three years ago runs on for 100 days at the same power, so its products must stay on the exact solution that began with fresh fuel.</p>
<p>x[1]: all atoms of <code>fissionProducts_91_U235_Pu239</code> after two years, in 1e27. x[2], x[3], x[4]: Xe-135 (1e22), Cs-137 (1e26) and Sm-149 (1e22) among them. x[5], x[6]: in the point kinetics, one product that absorbs neutrons and one that
neither decays nor absorbs, in 1e25. x[7], x[8], x[9]: a stable product in <code>Regions_1</code>, <code>Regions_2</code> and <code>Regions_3</code>, in 1e22. x[10], x[11]: two lumped groups after 0.3 years, in which a part of the decays leads to the same group, with two fissile sources and two types of fission, in 1e24. x[12]: the second group in fresh fuel, <code>t_operation = 0</code>.</p>
<p>Status: validated (reference: exact solution of each decay chain).</p>
</html>"));
end FissionProducts_OperationTime;
