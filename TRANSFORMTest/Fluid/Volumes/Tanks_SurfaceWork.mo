within TRANSFORMTest.Fluid.Volumes;
model Tanks_SurfaceWork "Tanks and a volume of changing size, filled and emptied"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.SimpleAir "Ideal gas";
  package Simple = Modelica.Media.Water.ConstantPropertyLiquidWater "Incompressible, singleState = true";
  package Table = TRANSFORM.Media.Interfaces.Fluids.TableBased (
      mediumName="Test liquid",
      enthalpyOfT=false,
      TinK=true,
      T0=300,
      T_min=280,
      T_max=600,
      tableDensity=[300,1000; 400,900; 500,800],
      tableHeatCapacity=[300,1600; 400,1800; 500,2000],
      tableViscosity=[300,2e-3; 400,1e-3; 500,7e-4],
      tableConductivity=[300,0.5; 400,0.4; 500,0.3],
      tableVaporPressure=[300,1e3; 400,5e4; 500,5e5]) "Liquid with singleState = true whose enthalpy depends on the pressure";
  parameter Modelica.Units.SI.Pressure p_table=300e5 "Pressure of the vessels with the table liquid";
  parameter Modelica.Units.SI.Temperature T_table=320 "Temperature of the table liquid, in the vessels and flowing in";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_water(
    redeclare package Medium = Water,
    A=2,
    V0=0.1,
    level_start=1.5,
    p_start=100e5,
    T_start=400,
    Q_gen=4e5,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank_air(
    redeclare package Medium = Air,
    A=2,
    level_start=1.5,
    p_start=5e5,
    T_start=300,
    Q_gen=4e3,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank tank_simple(
    redeclare package Medium = Simple,
    A=2,
    V0=0.1,
    level_start=1.5,
    p_start=100e5,
    T_start=300,
    Q_gen=4e5,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{50,10},{70,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_water(
    redeclare package Medium = Water,
    use_m_flow_in=true,
    h=5.4e5,
    nPorts=1) annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_air(
    redeclare package Medium = Air,
    use_m_flow_in=true,
    h=Air.specificEnthalpy_pTX(5e5, 310, Air.X_default),
    nPorts=1) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_simple(
    redeclare package Medium = Simple,
    use_m_flow_in=true,
    h=Simple.specificEnthalpy_pTX(100e5, 310, Simple.X_default),
    nPorts=1) annotation (Placement(transformation(extent={{50,-50},{70,-30}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank table_two(
    redeclare package Medium = Table,
    A=1,
    level_start=1,
    p_start=p_table,
    T_start=T_table,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-90,-90},{-70,-70}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port table_one(
    redeclare package Medium = Table,
    A=1,
    level_start=1,
    p_start=p_table,
    T_start=T_table,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-50,-90},{-30,-70}})));
  TRANSFORM.Fluid.Volumes.DumpTank table_dump(
    redeclare package Medium = Table,
    A=1,
    level_start=1,
    p_start=p_table,
    T_start=T_table,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,-90},{10,-70}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume table_volume(
    redeclare package Medium = Table,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1 + time/100),
    p_start=p_table,
    T_start=T_table,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{30,-90},{50,-70}})));
  TRANSFORM.Fluid.Volumes.DumpTank table_pressed(
    redeclare package Medium = Table,
    A=1,
    level_start=1,
    p_start=1e5,
    T_start=T_table,
    p_surface=1e5 + 299e5*time/100,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) annotation (Placement(transformation(extent={{70,-90},{90,-70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_table[3](
    redeclare each package Medium = Table,
    each m_flow=9.8,
    each T=T_table,
    each nPorts=1) annotation (Placement(transformation(extent={{-50,-150},{-30,-130}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_table[2](
    redeclare each package Medium = Table,
    each use_p_in=true,
    each T=T_table,
    each nPorts=1) annotation (Placement(transformation(extent={{30,-150},{50,-130}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_table(redeclare package Medium = Table, R=10)
    annotation (Placement(transformation(extent={{10,-114},{30,-94}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={tank_water.state_liquid.T - 400,tank_air.state_liquid.T - 300,tank_simple.T - 300,tank_water.level,tank_air.level,tank_simple.level,
        table_two.state_liquid.T,table_one.state_liquid.T,table_dump.T,table_volume.medium.T,table_pressed.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source_water.m_flow_in = if time < 50 then 30 else -30;
  source_air.m_flow_in = if time < 50 then 0.3 else -0.3;
  source_simple.m_flow_in = if time < 50 then 30 else -30;
  connect(source_water.ports[1], tank_water.port) annotation (Line(points={{-50,-40},{-50,0},{-60,0},{-60,11.6}}, color={0,127,255}));
  connect(source_air.ports[1], tank_air.port_a) annotation (Line(points={{10,-40},{10,0},{-7,0},{-7,14}}, color={0,127,255}));
  connect(source_simple.ports[1], tank_simple.port_b) annotation (Line(points={{70,-40},{70,0},{60,0},{60,11.6}}, color={0,127,255}));
  // The second holds the level of table_pressed at about 1 m
  boundary_table.p_in = {p_table,table_pressed.p_surface + 980*Modelica.Constants.g_n};
  connect(source_table[1].ports[1], table_two.port_a) annotation (Line(points={{-30,-140},{-30,-100},{-87,-100},{-87,-86}}, color={0,127,255}));
  connect(source_table[2].ports[1], table_one.port) annotation (Line(points={{-30,-140},{-30,-100},{-40,-100},{-40,-88.4}}, color={0,127,255}));
  connect(source_table[3].ports[1], table_dump.port_b) annotation (Line(points={{-30,-140},{-30,-100},{0,-100},{0,-88.4}}, color={0,127,255}));
  connect(boundary_table[1].ports[1], resistance_table.port_a) annotation (Line(points={{50,-140},{50,-120},{13,-120},{13,-104}}, color={0,127,255}));
  connect(resistance_table.port_b, table_volume.port_a) annotation (Line(points={{27,-104},{34,-104},{34,-80}}, color={0,127,255}));
  connect(boundary_table[2].ports[1], table_pressed.port_b) annotation (Line(points={{50,-140},{80,-140},{80,-88.4}}, color={0,127,255}));
  annotation (Diagram(coordinateSystem(extent={{-100,-160},{100,100}})), experiment(StopTime=100, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the energy balance of <code>ExpansionTank_1Port</code> (water at 100 bar), <code>ExpansionTank</code> (an ideal gas at
5 bar) and <code>DumpTank</code> (a liquid of constant density with <code>singleState = true</code>): each is filled for 50 s and emptied for 50 s, with
constant heating.</p>
<p>A liquid defined by tables with <code>enthalpyOfT = false</code> and <code>singleState = true</code> at 300 bar fills an <code>ExpansionTank</code>, an <code>ExpansionTank_1Port</code>, a
<code>DumpTank</code> and a <code>SimpleVolume</code> that grows from 1 to 2 m3, at the temperature that they have. In a second <code>DumpTank</code> with <code>massDynamics = SteadyState</code> its surface pressure rises
from 1 to 300 bar.</p>
<p>x[1] to x[3]: temperature rise since the start. x[4] to x[6]: level. x[7] to x[11]: temperature with the table liquid.</p>
<p>Status: validated (reference: at constant pressure the enthalpy changes only with the heat and with the enthalpy of the inflow,
<code>m*dh/dt = Q + m_flow_in*(h_in - h)</code>, solved outside Modelica with water properties of another code. Liquid that enters at the temperature of the vessel does not
change it, and the inner energy of this liquid depends on the temperature alone, so x[7] to x[11] stay at 320 K; the head
at the bottom of the tanks adds 0.003 K).</p>
</html>"));
end Tanks_SurfaceWork;
