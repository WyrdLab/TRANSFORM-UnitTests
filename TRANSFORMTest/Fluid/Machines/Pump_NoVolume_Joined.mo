within TRANSFORMTest.Fluid.Machines;
model Pump_NoVolume_Joined "Pumps that hold no fluid, joined to a volume and to a pipe, with a changing speed"
  extends TRANSFORM.Icons.Example;
  // Without fluid the balances are steady, whatever is set: pump_shaft asks for dynamic ones. With dynamic balances
  // OpenModelica does not start these circuits, and with the volume of 0 from a parameter Dymola does not either.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Volume V=0 "Fluid volume of pump_shaft";
  constant SI.Temperature T=320 "Temperature entering";
  constant SI.SpecificEnthalpy h_in=Medium.specificEnthalpy_pT(1e5, T) "Specific enthalpy entering";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Ramp N(
    height=-300,
    duration=10,
    offset=1500,
    startTime=10) "Speed [rpm]"
    annotation (Placement(transformation(extent={{-70,50},{-50,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source(
    redeclare package Medium = Medium,
    p=1e5,
    T=T,
    nPorts=2) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.Machines.Pump pump(
    redeclare package Medium = Medium,
    p_a_start=1e5,
    p_b_start=2e5,
    T_start=T,
    m_flow_start=1,
    N_nominal=1500,
    dp_nominal=1e5,
    m_flow_nominal=1,
    d_nominal=990,
    controlType="RPM",
    use_port=true) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=2e5,
    T_start=T) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_volume(redeclare package Medium = Medium, R=1e5)
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Modelica.Blocks.Sources.RealExpression omega(y=Modelica.Units.Conversions.from_rpm(N.y))
    annotation (Placement(transformation(extent={{-90,-34},{-70,-14}})));
  Modelica.Mechanics.Rotational.Sources.Speed speed(exact=true)
    annotation (Placement(transformation(extent={{-60,-34},{-40,-14}})));
  TRANSFORM.Fluid.Machines.Pump_wShaft pump_shaft(
    redeclare package Medium = Medium,
    V=V,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    traceDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial,
    p_a_start=1e5,
    p_b_start=2e5,
    T_start=T,
    m_flow_start=1,
    N_nominal=1500,
    dp_nominal=1e5,
    m_flow_nominal=1,
    d_nominal=990) annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=3, dimension=0.05, length=10),
    p_a_start=2e5,
    p_b_start=1.9e5,
    T_a_start=T,
    m_flow_a_start=1) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_pipe(redeclare package Medium = Medium, R=1e5)
    annotation (Placement(transformation(extent={{20,-60},{40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=1e5,
    T=T,
    nPorts=2) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={(pump.medium.h - h_in)*pump.m_flow/pump.W - 1,
        (pump_shaft.medium.h - h_in)*pump_shaft.m_flow/pump_shaft.W - 1,pump.m_flow,pump_shaft.m_flow,volume.medium.p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(N.y, pump.inputSignal) annotation (Line(points={{-49,60},{-30,60},{-30,37}}, color={0,0,127}));
  connect(source.ports[1], pump.port_a) annotation (Line(points={{-60,0},{-50,0},{-50,30},{-40,30}}, color={0,127,255}));
  connect(pump.port_b, volume.port_a) annotation (Line(points={{-20,30},{-6,30}}, color={0,127,255}));
  connect(volume.port_b, resistance_volume.port_a) annotation (Line(points={{6,30},{23,30}}, color={0,127,255}));
  connect(resistance_volume.port_b, outlet.ports[1]) annotation (Line(points={{37,30},{50,30},{50,0},{60,0}}, color={0,127,255}));
  connect(omega.y, speed.w_ref) annotation (Line(points={{-69,-24},{-62,-24}}, color={0,0,127}));
  connect(speed.flange, pump_shaft.shaft) annotation (Line(points={{-40,-24},{-30,-24},{-30,-42}}, color={0,0,0}));
  connect(source.ports[2], pump_shaft.port_a)
    annotation (Line(points={{-60,0},{-50,0},{-50,-8},{-94,-8},{-94,-50},{-40,-50}}, color={0,127,255}));
  connect(pump_shaft.port_b, pipe.port_a) annotation (Line(points={{-20,-50},{-10,-50}}, color={0,127,255}));
  connect(pipe.port_b, resistance_pipe.port_a) annotation (Line(points={{10,-50},{23,-50}}, color={0,127,255}));
  connect(resistance_pipe.port_b, outlet.ports[2]) annotation (Line(points={{37,-50},{50,-50},{50,0},{60,0}}, color={0,127,255}));
  annotation (experiment(StopTime=40, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of pumps that hold no fluid (<code>V = 0</code>) in plain water: a <code>Pump</code> into a volume, and a
<code>Pump_wShaft</code> into a pipe. The speed falls from 1500 to 1200 rpm between 10 and 20 s.</p>
<p>x[1], x[2]: rise of the specific enthalpy in each pump times its flow, over its shaft power, less 1; a pump that stores
nothing gives all its power to the water that leaves. x[3], x[4]: flow through the pumps, kg/s. x[5]: pressure in the
volume, Pa.</p>
<p>Status: validated (reference: the steady energy balance of each pump).</p>
</html>"));
end Pump_NoVolume_Joined;
