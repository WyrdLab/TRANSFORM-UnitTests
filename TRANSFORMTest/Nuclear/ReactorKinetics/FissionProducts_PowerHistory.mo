within TRANSFORMTest.Nuclear.ReactorKinetics;
model FissionProducts_PowerHistory "Fission products that start after a power history, and 100 days more"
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
  record Xenon "Xe-135 between I-135 and Cs-135, the amount of which depends on how much xenon decays"
    extends RK.Data.FissionProducts.PartialFissionProduct(
      extraPropertiesNames={"I135","Xe135","Cs135"},
      fissionSourceNames={"U235"},
      fissionTypes={"thermal"},
      fissionYields={{{0.063}},{{0.003}},{{0}}},
      lambdas={2.93e-5,2.1e-5,9.5e-15},
      sigmasA={0,2.6e-22,8.7e-28},
      parents=[[0,0,0]; [1,0,0]; [0,1,0]]);
  end Xenon;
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
    use_history=true,
    history=[0,3e9; 2*year,3e9],
    traceDynamics=Dynamics.FixedInitial) "91 products after two years";
  RK.PointKinetics_L1_powerBased kinetics(
    redeclare record Data_FP = Products,
    Q_nominal=Q,
    specifyPower=true,
    V=2,
    SigmaF_start=15,
    use_history=true,
    history=[0,Q; year,Q],
    traceDynamics=Dynamics.FixedInitial) "After one year";
  RK.PointKinetics_L1_powerBased xenon(
    redeclare record Data_FP = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    Q_nominal=Q,
    specifyPower=true,
    V=2,
    SigmaF_start=15,
    use_history=true,
    history=[0,Q; year,Q; year,0; year + 36000,0],
    energyDynamics=Dynamics.FixedInitial) "Back to power after a pause of 10 hours";
  RK.PointKinetics_L1_powerBased ramps(
    redeclare record Data_FP = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    redeclare record Data_DH = RK.Data.DecayHeat.decayHeat_11_TRACEdefault,
    Q_nominal=Q,
    specifyPower=true,
    V=2,
    SigmaF_start=15,
    use_history=true,
    includeDH=true,
    history=[0,0; 432000,Q; 864000,Q; 871200,0.25*Q; 900000,0.25*Q; 921600,0.75*Q],
    Q_fission_input=0.75*Q,
    energyDynamics=Dynamics.FixedInitial) "After ramps of fission power and decay heat together";
  RK.PointKinetics_L1_powerBased steady(
    redeclare record Data_FP = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    Q_nominal=Q,
    specifyPower=true,
    V=2,
    SigmaF_start=15,
    use_history=true,
    history=[0,Q; year,Q; year,0; year + 36000,0],
    energyDynamics=Dynamics.FixedInitial,
    fissionProductDynamics=Dynamics.SteadyStateInitial) "A steady start of the products does not use the history";
  RK.Reactivity.FissionProducts groups(
    redeclare record Data = Groups,
    fissionSources_start={0.7,0.3},
    fissionTypes_start={{0.9,0.1},{0.6,0.4}},
    Q_fission_start=Q,
    V_start=2,
    SigmaF_start=15,
    use_history=true,
    history=[0,0.5*Q; 0.1*year,0.5*Q; 0.1*year,Q; 0.3*year,Q],
    traceDynamics=Dynamics.DynamicFreeInitial) "After a step of the power";
  RK.Reactivity.FissionProducts slowRise(
    redeclare record Data = Xenon,
    Q_fission_start=Q,
    V_start=2,
    SigmaF_start=15,
    use_history=true,
    history=[0,Q; 0.1*year,Q; 0.1*year,0; 0.1*year + 36000,0; year,Q],
    traceDynamics=Dynamics.FixedInitial) "After a slow rise of the power";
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
    use_history=true,
    history=[0,Q_core; year,Q_core],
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
    use_history=true,
    history=[0,Q_core; year,Q_core; year,0.5*Q_core; 2*year,0.5*Q_core],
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
    use_history=true,
    history=[0,0; year,Q_core; 3*year,Q_core],
    p_a_start=5e5,
    T_a_start=350,
    Teffref_fuel=500,
    Teffref_coolant=350,
    fissionProductDynamics=Dynamics.FixedInitial,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=16, x={sum(long.mCs)/1e27,long.mCs[53]/1e22,long.mCs[58]/1e26,long.mCs[79]/1e22,kinetics.fissionProducts.mCs[2]/1e25,kinetics.fissionProducts.mCs[3]/1e25,
        bare.kinetics.fissionProducts.mCs[2]/1e22,clad.kinetics.fissionProducts.mCs[2]/1e22,gap.kinetics.fissionProducts.mCs[2]/1e22,groups.mCs[1]/1e24,groups.mCs[2]/1e24,
        xenon.fissionProducts.mCs[3]/1e22,100*xenon.rho,ramps.fissionProducts.mCs[3]/1e22,1 + 100*steady.rho,slowRise.mCs[3]/1e24})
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
<p>Validation test for the fission products in <code>use_history</code>. Each model starts with what a power history from fresh fuel has made, and runs on for 100 days.</p>
<p>x[1]: all atoms of <code>fissionProducts_91_U235_Pu239</code> after two years, in 1e27. x[2], x[3], x[4]: Xe-135 (1e22), Cs-137 (1e26) and Sm-149 (1e22) among them. x[5], x[6]: in the point kinetics after one year, one product that absorbs neutrons and one that
neither decays nor absorbs, in 1e25. x[7], x[8], x[9]: a stable product in <code>Regions_1</code> after one year, in <code>Regions_2</code> after two years with a step of the power and in <code>Regions_3</code> after three years that begin with a ramp, in 1e22. x[10], x[11]: two lumped groups after a step of the power, in which a part of the decays leads to the same group, with two fissile sources and two types of fission, in 1e24.</p>
<p>x[12], x[13]: Xe-135, in 1e22, and the change of reactivity, in percent, when the power returns after a pause of 10 hours. x[14]: Xe-135 after ramps of a power that contains the decay heat, in 1e22. x[15]: 1 and the change of reactivity, in percent, for products that start steady; they begin at equilibrium, and a warning says that the history does not set them. x[16]: Cs-135, in 1e24, which xenon leaves behind in a slow rise of the power after a pause.</p>
<p>Status: validated (reference: exact solution of each decay chain, and the balances integrated along the history).</p>
</html>"));
end FissionProducts_PowerHistory;
