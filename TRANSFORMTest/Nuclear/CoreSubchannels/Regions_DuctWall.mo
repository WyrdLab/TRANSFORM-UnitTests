within TRANSFORMTest.Nuclear.CoreSubchannels;
model Regions_DuctWall "Core channels that lose heat through their duct, or take it up from a duct that is heated"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package CoreGeometry = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=5000);
  import Modelica.Fluid.Types.Dynamics;
  parameter Real SF[4]={0.1,0.4,0.3,0.2} "Axial shape of the power";
  SI.Power Q=2e5*(0.5 + 0.5*time) "Power of each core";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[3](redeclare each package Medium = Medium, m_flow={5,6,7}, T={350,340,330}, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[3](redeclare each package Medium = Medium, each p=5e5, each T=350, each nPorts=1);
  TRANSFORM.Nuclear.CoreSubchannels.Regions_1 bare(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare model Geometry = CoreGeometry.Assembly (assemblyType="Hexagonal", width_FtoF_inner=0.04, nPins=7, length=1.2, rs_outer={0.005}),
    redeclare model HeatTransfer = HeatTransfer,
    nParallel=10,
    use_DuctPort=true,
    specifyPower=true,
    Q_nominal=2e5,
    Q_fission_input=Q,
    SF_start_power=SF,
    p_a_start=5e5,
    T_a_start=350,
    Teffref_fuel=500,
    Teffref_coolant=350,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState) "Hexagonal ducts with a cold wall outside";
  TRANSFORM.Nuclear.CoreSubchannels.Regions_2 clad(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare package Material_2 = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = CoreGeometry.SquareSubChannel (channelType="Edge", length=0.8, pitch=0.014, gap_PW=0.008, rs_outer={0.0045,0.005}),
    redeclare model HeatTransfer = HeatTransfer,
    nParallel=100,
    use_DuctPort=true,
    specifyPower=true,
    Q_nominal=2e5,
    Q_fission_input=Q,
    SF_start_power=SF,
    p_a_start=5e5,
    T_a_start=340,
    Teffref_fuel=500,
    Teffref_coolant=350,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState) "Edge channels beside a wall that is heated with the shape of the power";
  TRANSFORM.Nuclear.CoreSubchannels.Regions_3 gap(
    redeclare package Medium = Medium,
    redeclare package Material_1 = TRANSFORM.Media.Solids.UO2,
    redeclare package Material_2 = TRANSFORM.Media.Solids.Helium,
    redeclare package Material_3 = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = CoreGeometry.TriangularSubChannel (channelType="Corner", length=1.5, pitch=0.014, gap_PW=0.008, rs_outer={0.0044,0.0045,0.005}),
    redeclare model HeatTransfer = HeatTransfer,
    nParallel=100,
    use_DuctPort=true,
    specifyPower=true,
    Q_nominal=2e5,
    Q_fission_input=Q,
    SF_start_power=SF,
    p_a_start=5e5,
    T_a_start=330,
    Teffref_fuel=500,
    Teffref_coolant=350,
    energyDynamics=Dynamics.SteadyState,
    energyDynamics_fuel=Dynamics.SteadyState) "Corner channels with a cold wall";
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance R_bare[4](each R_val=1e-3);
  BC.Temperature cold_bare[4](each T=300);
  BC.HeatFlow heated[4](each use_port=true);
  BC.Temperature cold_gap[4](each T=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={bare.coolantSubchannel.mediums[4].T,bare.heatPorts_duct[2].T,clad.coolantSubchannel.mediums[4].T,clad.heatPorts_duct[2].T,
        gap.coolantSubchannel.mediums[4].T,-sum(gap.heatPorts_duct.Q_flow)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  heated.Q_flow_ext = 0.02*clad.shapeFactor.y;
  connect(source[1].ports[1], bare.port_a);
  connect(bare.port_b, sink[1].ports[1]);
  connect(source[2].ports[1], clad.port_a);
  connect(clad.port_b, sink[2].ports[1]);
  connect(source[3].ports[1], gap.port_a);
  connect(gap.port_b, sink[3].ports[1]);
  connect(bare.heatPorts_duct, R_bare.port_a);
  connect(R_bare.port_b, cold_bare.port);
  connect(heated.port, clad.heatPorts_duct);
  connect(cold_gap.port, gap.heatPorts_duct);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>use_DuctPort</code> of <code>Regions_1</code>, <code>Regions_2</code> and <code>Regions_3</code>: three cores whose power rises from 100 to 200 kW, without storage of heat.</p>
<p>x[1], x[2]: ten hexagonal ducts with a cold wall behind a resistance: temperature of the coolant in the last volume and of the inside of the duct in the second one. x[3], x[4]: the same for edge channels beside a wall that takes
2 % of the power, with its axial shape. x[5], x[6]: corner channels with a wall of 300 K: temperature of the coolant in the last volume and heat flow into the wall.</p>
<p>Status: validated (reference: heat balance of each volume by hand).</p>
</html>"));
end Regions_DuctWall;
