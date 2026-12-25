within TRANSFORMTest.Nuclear;
model ReversedStart_CoreChannels
  "The three core channel models, started with coolant that flows from port_b to port_a"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[3](
    redeclare each package Medium = Medium,
    each p=2e5,
    each T=600,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet[3](
    redeclare each package Medium = Medium,
    each m_flow=0.4,
    each T=600,
    each nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Nuclear.CoreSubchannels.Regions_1 channel_1(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare model Geometry =
        TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
        nV=2,
        nRs=fill(2, 1),
        crossArea=3e-4,
        perimeter=0.1,
        length=1,
        rs_outer={0.004}),
    Q_nominal=1000,
    Teffref_fuel=600,
    Teffref_coolant=600,
    p_a_start=2e5,
    T_a_start=600,
    T_b_start=600,
    T_start_1=600,
    m_flow_a_start=-0.4,
    exposeState_a=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Nuclear.CoreSubchannels.Regions_2 channel_2(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare package Material_2 = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry =
        TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
        nV=2,
        nRs=fill(2, 2),
        crossArea=3e-4,
        perimeter=0.1,
        length=1,
        rs_outer={0.004,0.0045}),
    Q_nominal=1000,
    Teffref_fuel=600,
    Teffref_coolant=600,
    p_a_start=2e5,
    T_a_start=600,
    T_b_start=600,
    T_start_1=600,
    T_start_2=600,
    m_flow_a_start=-0.4,
    exposeState_a=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Nuclear.CoreSubchannels.Regions_3 channel_3(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare package Material_2 = TRANSFORM.Media.Solids.SS316,
    redeclare package Material_3 = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry =
        TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
        nV=2,
        nRs=fill(2, 3),
        crossArea=3e-4,
        perimeter=0.1,
        length=1,
        rs_outer={0.004,0.0041,0.0046}),
    Q_nominal=1000,
    Teffref_fuel=600,
    Teffref_coolant=600,
    p_a_start=2e5,
    T_a_start=600,
    T_b_start=600,
    T_start_1=600,
    T_start_2=600,
    T_start_3=600,
    m_flow_a_start=-0.4,
    exposeState_a=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  SI.PressureDifference dps[3]={channel_1.coolantSubchannel.mediums[2].p - channel_1.coolantSubchannel.mediums[1].p,
      channel_2.coolantSubchannel.mediums[2].p - channel_2.coolantSubchannel.mediums[1].p,
      channel_3.coolantSubchannel.mediums[2].p - channel_3.coolantSubchannel.mediums[1].p}
    "Coolant pressure at the port_b end above that at the port_a end";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x=dps)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(outlet[1].ports[1], channel_1.port_a);
  connect(inlet[1].ports[1], channel_1.port_b);
  connect(outlet[2].ports[1], channel_2.port_a);
  connect(inlet[2].ports[1], channel_2.port_b);
  connect(outlet[3].ports[1], channel_3.port_a);
  connect(inlet[3].ports[1], channel_3.port_b);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default start pressures of <code>CoreSubchannels.Regions_1</code>, <code>Regions_2</code> and <code>Regions_3</code> with
a negative start flow: they rise toward <code>port_b</code>, where the coolant enters. Sodium, 0.4 kg/s.</p>
<p>x[1] to x[3]: coolant pressure in the last volume above that in the first one.</p>
<p>Status: validated at the start (reference: 1 kPa more at <code>port_b</code> than at <code>port_a</code>); the rest of the run is
regression-locked only.</p>
</html>"));
end ReversedStart_CoreChannels;
