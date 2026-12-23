within TRANSFORMTest.Nuclear.CoreSubchannels;
model CoolantAbsorber_Channels
  "Two absorbers in the coolant of the core channels, both absent at the start"
  extends TRANSFORM.Icons.Example;
  import CC = TRANSFORM.Nuclear.CoreSubchannels;
  import CS = TRANSFORM.Media.Solids.CustomSolids;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater (extraPropertiesNames={"B1","B2"}, C_nominal={1e22,1e22});
  model Channel = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
      crossArea=5e-4,
      perimeter=0.12,
      length=2,
      nPins=4);
  parameter Real nP=100 "# of parallel channels";
  parameter SI.Power Q=1e6 "Fission power of each core";
  parameter SI.Area sigmasA[2]={3840e-28,760e-28} "Absorption cross-sections";
  parameter Real C[2]={2e21,4e21} "Atoms of the absorbers in 1 kg of the inlet water";
  CC.Regions_1 core1(
    redeclare package Medium = Medium,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare model Geometry = Channel (rs_outer={0.0045}),
    nParallel=nP,
    Q_nominal=Q,
    specifyPower=true,
    SigmaF_start=40,
    sigmasA_add_start=sigmasA,
    p_a_start=2e5,
    T_a_start=300,
    T_start_1=300,
    m_flow_a_start=50,
    Teffref_fuel=300,
    Teffref_coolant=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  CC.Regions_2 core2(
    redeclare package Medium = Medium,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Channel (rs_outer={0.004,0.0045}),
    nParallel=nP,
    Q_nominal=Q,
    specifyPower=true,
    SigmaF_start=40,
    sigmasA_add_start=sigmasA,
    p_a_start=2e5,
    T_a_start=300,
    T_start_1=300,
    T_start_2=300,
    m_flow_a_start=50,
    Teffref_fuel=300,
    Teffref_coolant=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  CC.Regions_3 core3(
    redeclare package Medium = Medium,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_0_33_d_1200_cp_500,
    redeclare package Material_3 = CS.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Channel (rs_outer={0.0038,0.004,0.0045}),
    nParallel=nP,
    Q_nominal=Q,
    specifyPower=true,
    SigmaF_start=40,
    sigmasA_add_start=sigmasA,
    p_a_start=2e5,
    T_a_start=300,
    T_start_1=300,
    T_start_2=300,
    T_start_3=300,
    m_flow_a_start=50,
    Teffref_fuel=300,
    Teffref_coolant=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  Modelica.Fluid.Sources.MassFlowSource_T inlet[3](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each m_flow=50,
    each T=300,
    each use_C_in=true);
  Modelica.Fluid.Sources.Boundary_pT outlet[3](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each p=1.9e5,
    each T=300,
    each C=C);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={core1.kinetics.fissionProducts.rhos_add[1],core2.kinetics.fissionProducts.rhos_add[1],core3.kinetics.fissionProducts.rhos_add[1],
        core1.kinetics.fissionProducts.rhos_add[2],core2.kinetics.fissionProducts.rhos_add[2],core3.kinetics.fissionProducts.rhos_add[2],
        sum(core1.coolantSubchannel.internalTraceGen.mC_flows[:, 2]),sum(core2.coolantSubchannel.internalTraceGen.mC_flows[:, 2]),sum(core3.coolantSubchannel.internalTraceGen.mC_flows[:, 2])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:3 loop
    inlet[i].C_in = {C[1],if time < 20 then 0 else C[2]};
  end for;
  connect(inlet[1].ports[1], core1.port_a);
  connect(inlet[2].ports[1], core2.port_a);
  connect(inlet[3].ports[1], core3.port_a);
  connect(core1.port_b, outlet[1].ports[1]);
  connect(core2.port_b, outlet[2].ports[1]);
  connect(core3.port_b, outlet[3].ports[1]);
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the trace substances that absorb neutrons in <code>CoreSubchannels.Regions_1</code>, <code>Regions_2</code> and
<code>Regions_3</code>: 100 channels of 2 m with four pins each, 0.1 m3 of water in all and 1 MW of fission power. At the
start the water holds no absorber. The first enters with the water, the second from 20 s on.</p>
<p>x[1] to x[3]: reactivity of the first absorber in the three models. x[4] to x[6]: of the second. x[7] to x[9]: loss of the second by
absorption in all volumes, negative.</p>
<p>Status: validated (reference: atoms in the water at one flux with the fuel, <code>-sigma*N/(nu*SigmaF*V)</code>, by hand).</p>
</html>"));
end CoolantAbsorber_Channels;
