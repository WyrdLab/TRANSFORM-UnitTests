within TRANSFORMTest.Nuclear.CoreSubchannels;
model StartTemperatures_Regions "Default start temperatures of pins made of different materials"
  extends TRANSFORM.Icons.Example;
  import CC = TRANSFORM.Nuclear.CoreSubchannels;
  import CS = TRANSFORM.Media.Solids.CustomSolids;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Fuel = CS.Lambda_10_d_7990_cp_500 (T_default=420);
  package Gap = CS.Lambda_0_33_d_1200_cp_500 (T_default=390);
  package Cladding = CS.Lambda_20_d_7990_cp_500 (T_default=360);
  model Channel = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
      crossArea=5e-4,
      perimeter=0.12,
      length=1.5,
      nPins=3);
  model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region;
  CC.Regions_2 core2(
    redeclare package Medium = Medium,
    redeclare package Material_1 = Fuel,
    redeclare package Material_2 = Cladding,
    redeclare model Geometry = Channel (rs_outer={0.004,0.0045}),
    redeclare model HeatTransfer = HeatTransfer,
    nParallel=50,
    Q_nominal=1,
    specifyPower=true,
    p_a_start=2e5,
    T_a_start=320,
    m_flow_a_start=20,
    Teffref_fuel=300,
    Teffref_coolant=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  CC.Regions_3 core3(
    redeclare package Medium = Medium,
    redeclare package Material_1 = Fuel,
    redeclare package Material_2 = Gap,
    redeclare package Material_3 = Cladding,
    redeclare model Geometry = Channel (rs_outer={0.0038,0.004,0.0045}),
    redeclare model HeatTransfer = HeatTransfer,
    nParallel=50,
    Q_nominal=1,
    specifyPower=true,
    p_a_start=2e5,
    T_a_start=320,
    m_flow_a_start=20,
    Teffref_fuel=300,
    Teffref_coolant=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  Modelica.Fluid.Sources.MassFlowSource_T inlet[2](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each m_flow=20,
    each T=320);
  Modelica.Fluid.Sources.Boundary_pT outlet[2](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each p=1.9e5,
    each T=320);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  SI.Temperature T2[2]={core2.fuelModel.region_1.solutionMethod.Ts[1,1],core2.fuelModel.region_2.solutionMethod.Ts[end,1]} "Center of the fuel and surface of the cladding, two layers";
  SI.Temperature T3[3]={core3.fuelModel.region_1.solutionMethod.Ts[1,1],core3.fuelModel.region_2.solutionMethod.Ts[end,1],core3.fuelModel.region_3.solutionMethod.Ts[end,1]}
    "Center of the fuel, outside of the gap and surface of the cladding, three layers";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={T2[1],T2[2],T3[1],T3[2],T3[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet[1].ports[1], core2.port_a);
  connect(inlet[2].ports[1], core3.port_a);
  connect(core2.port_b, outlet[1].ports[1]);
  connect(core3.port_b, outlet[2].ports[1]);
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the default start temperatures <code>T_start_1</code> to <code>T_start_3</code> of <code>CoreSubchannels.Regions_2</code> and <code>Regions_3</code>: each layer of the pin
starts at the <code>T_default</code> of its own material, here 420 K for the fuel, 390 K for the gap and 360 K for the cladding. Then the pins, almost without power, cool
down to the water at 320 K.</p>
<p>x[1], x[2]: center of the fuel and surface of the cladding with two layers. x[3] to x[5]: center of the fuel, outside of the gap and surface of the cladding with three.</p>
<p>Status: validated (reference: the temperatures at the start and the end, by hand). The time between them is regression-locked only.</p>
</html>"));
end StartTemperatures_Regions;
