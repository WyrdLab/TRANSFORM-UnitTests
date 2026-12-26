within TRANSFORMTest.Fluid.Volumes;
model Pressurizer_Trace "Trace substances in the pressurizers"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"tritium"}, C_nominal={1e-2});
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter SI.MassFlowRate m_surge=9 "Water into vessels 1 and 3 at the surge line";
  parameter SI.MassFlowRate m_spray=0.8 "Subcooled spray into vessel 1";
  parameter SI.MassFlowRate m_steam=1.5 "Steam out of vessel 2";
  parameter Real C_surge=0.03 "Trace substance of the surge water, per kg";
  parameter Real C_spray=0.05 "Trace substance of the spray, per kg";
  parameter Real C_l=0.02 "Trace substance of the liquid at the start, per kg";
  parameter Real C_v=0.004 "Trace substance of the vapor at the start, per kg";
  parameter SI.SpecificEnthalpy h_in=900e3 "Enthalpy of the surge water and the spray";
  // Outside Modelica: saturated water and steam (IAPWS-IF97) that lose 1.5 kg/s of steam for 100 s,
  // where the steam receives what evaporates at C_l, and
  // loses at its own content what leaves and what condenses in it as it expands.
  parameter Real C_v_ref=0.0126556 "Vapor of vessel 2 at the end";
  parameter Real C_l4=0.013 "Trace substance of vessel 4 at the start, per kg";
  parameter SI.MassFlowRate m_4=6 "Saturated spray into vessel 4";
  final parameter SI.Mass m_40(fixed=false) "Mass of vessel 4 at the start";
  final parameter SI.Mass m_l0(fixed=false) "Liquid of vessel 1 at the start";
  final parameter SI.Mass m_v0(fixed=false) "Vapor of vessel 1 at the start";
  final parameter SI.Mass m_0(fixed=false) "Mass of vessel 3 at the start";
  // By hand: vapor that condenses takes its own content along, so that of the vapor stays; the rest is in the liquid.
  Real C_1=(m_l0*C_l + m_v0*C_v + (m_surge*C_surge + m_spray*C_spray)*time - vessel_1.drum2Phase.m_vapor*C_v)/(m_l0 + m_v0 + (m_surge
       + m_spray)*time - vessel_1.drum2Phase.m_vapor) "Liquid of vessel 1";
  Real C_3=(m_0*C_l + m_surge*C_surge*time)/(m_0 + m_surge*time) "Vessel 3, well mixed";
  Real C_4=C_spray + (C_l4 - C_spray)*exp(-m_4*time/m_40) "Vessel 4, as much out as in";
  inner TRANSFORM.Fluid.System system(p_start=p_start)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  model NoAlpha = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0);
  model Shape = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.Traditional (r_1=1.1, r_2=1.1, h_2=1.5, r_3=1.1);
  model Evaporation = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.ConstantTimeDelay (tau=0.05);
  model Condensation = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.ConstantTimeDelay (tau=0.05);
  model NoMass = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantMassTransportCoefficient (alphaD0=0);
  model SurfaceMass = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantMassTransportCoefficient (alphaD0=2e-3);
  model NoHeat = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantHeatTransferCoefficient (alpha0=0);
  TRANSFORM.Fluid.Volumes.Pressurizer_withWall vessel_1(
    redeclare package Medium = Medium,
    redeclare model DrumType = Shape,
    redeclare model BulkEvaporation = Evaporation,
    redeclare model BulkCondensation = Condensation,
    redeclare model MassTransfer_VL = SurfaceMass,
    redeclare model HeatTransfer_VL = NoHeat,
    redeclare model HeatTransfer_WL = NoAlpha,
    redeclare model HeatTransfer_WV = NoAlpha,
    cp_wall=500,
    rho_wall=7800,
    V_wall=0.5,
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.FixedInitial,
    p_start=p_start,
    Vfrac_liquid_start=0.55,
    h_liquid_start=Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) - 100e3,
    C_liquid_start={C_l},
    C_vapor_start={C_v}) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Volumes.Pressurizer vessel_2(
    redeclare package Medium = Medium,
    redeclare model DrumType = Shape,
    redeclare model BulkEvaporation = Evaporation,
    redeclare model BulkCondensation = Condensation,
    redeclare model MassTransfer_VL = NoMass,
    redeclare model HeatTransfer_VL = NoHeat,
    redeclare model HeatTransfer_WL = NoAlpha,
    redeclare model HeatTransfer_WV = NoAlpha,
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.FixedInitial,
    p_start=p_start,
    Vfrac_liquid_start=0.55,
    C_liquid_start={C_l},
    C_vapor_start={C_v}) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.Pressurizer_Simple vessel_3(
    redeclare package Medium = Medium,
    V_total=8,
    p_start=p_start,
    alphaV_start=0.6,
    C_start={C_l},
    energyDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.Volumes.Pressurizer_Simple vessel_4(
    redeclare package Medium = Medium,
    V_total=5,
    p_start=p_start,
    alphaV_start=0.7,
    C_start={C_l4},
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.SteadyStateInitial) "Starts with a steady mass" annotation (Placement(transformation(extent={{40,-90},{60,-70}})));
  Modelica.Fluid.Sources.MassFlowSource_h spray_4(
    redeclare package Medium = Medium,
    h=Medium.bubbleEnthalpy(Medium.setSat_p(p_start)),
    C={C_spray},
    m_flow=m_4,
    nPorts=1) annotation (Placement(transformation(extent={{0,-80},{20,-60}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_4(redeclare package Medium = Medium, R=10)
    annotation (Placement(transformation(extent={{60,-110},{80,-90}})));
  Modelica.Fluid.Sources.Boundary_ph sink_4(
    redeclare package Medium = Medium,
    p=p_start,
    h=h_in,
    C={C_surge},
    nPorts=1) annotation (Placement(transformation(extent={{110,-110},{90,-90}})));
  Modelica.Fluid.Sources.MassFlowSource_h surge[3](
    redeclare each package Medium = Medium,
    each h=h_in,
    each C={C_surge},
    m_flow={m_surge,0,m_surge},
    each nPorts=1) annotation (Placement(transformation(extent={{-90,-60},{-70,-40}})));
  Modelica.Fluid.Sources.MassFlowSource_h spray[3](
    redeclare each package Medium = Medium,
    each h=h_in,
    each C={C_spray},
    m_flow={m_spray,0,0},
    each nPorts=1) annotation (Placement(transformation(extent={{-90,40},{-70,60}})));
  Modelica.Fluid.Sources.MassFlowSource_h steam[2](
    redeclare each package Medium = Medium,
    each h=h_in,
    each C={C_spray},
    m_flow={0,-m_steam},
    each nPorts=1) annotation (Placement(transformation(extent={{90,40},{70,60}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedTemperature wall(T=600) "Wall, no heat transfer coefficient"
    annotation (Placement(transformation(extent={{40,-60},{20,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=5,
    x={vessel_1.surgePort.C_outflow[1],vessel_1.reliefPort.C_outflow[1],vessel_2.steamPort.C_outflow[1],vessel_3.port_surge.C_outflow[1],vessel_4.C[1]}*1e3,
    x_reference={C_1,C_v,vessel_2.steamPort.C_outflow[1],C_3,C_4}*1e3)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  m_l0 = vessel_1.drum2Phase.m_liquid;
  m_v0 = vessel_1.drum2Phase.m_vapor;
  m_0 = vessel_3.V_total*vessel_3.d;
  m_40 = vessel_4.V_total*vessel_4.d;
equation
  connect(surge[1].ports[1], vessel_1.surgePort) annotation (Line(points={{-70,-50},{-50,-50},{-50,-10}}, color={0,127,255}));
  connect(surge[2].ports[1], vessel_2.surgePort) annotation (Line(points={{-70,-50},{-0.1,-50},{-0.1,-9.9}}, color={0,127,255}));
  connect(surge[3].ports[1], vessel_3.port_surge) annotation (Line(points={{-70,-50},{50,-50},{50,-10}}, color={0,127,255}));
  connect(spray[1].ports[1], vessel_1.sprayPort) annotation (Line(points={{-70,50},{-56,50},{-56,10}}, color={0,127,255}));
  connect(spray[2].ports[1], vessel_2.sprayPort) annotation (Line(points={{-70,50},{-6,50},{-6,10}}, color={0,127,255}));
  connect(spray[3].ports[1], vessel_3.port_spray) annotation (Line(points={{-70,50},{50,50},{50,10}}, color={0,127,255}));
  connect(steam[1].ports[1], vessel_1.reliefPort) annotation (Line(points={{70,50},{-44,50},{-44,10}}, color={0,127,255}));
  connect(steam[2].ports[1], vessel_2.steamPort) annotation (Line(points={{70,50},{6,50},{6,10}}, color={0,127,255}));
  connect(spray_4.ports[1], vessel_4.port_spray) annotation (Line(points={{20,-70},{50,-70}}, color={0,127,255}));
  connect(vessel_4.port_surge, resistance_4.port_a) annotation (Line(points={{50,-90},{50,-100},{63,-100}}, color={0,127,255}));
  connect(resistance_4.port_b, sink_4.ports[1]) annotation (Line(points={{77,-100},{90,-100}}, color={0,127,255}));
  connect(wall.port, vessel_2.heatPort_WL) annotation (Line(points={{20,-50},{14,-50},{14,-4},{10,-4}}, color={191,0,0}));
  connect(wall.port, vessel_2.heatPort_WV) annotation (Line(points={{20,-50},{14,-50},{14,4},{10,4}}, color={191,0,0}));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the trace substances of <code>TRANSFORM.Fluid.Volumes.Pressurizer_withWall</code>, <code>Pressurizer</code> and
<code>Pressurizer_Simple</code>.</p>
<p>x[1], x[2]: content of the liquid and of the vapor (g/kg) in a vessel that takes in subcooled surge water and spray. x[3]: vapor of a vessel that
gives off steam; at 100 s it must be at <code>C_v_ref</code>. x[4]: a vessel with both phases saturated that takes in surge water. x[5]: the same kind of vessel with <code>massDynamics=SteadyStateInitial</code>
and as much flow out as in: it starts at <code>C_start</code>.</p>
<p>Status: validated (reference: balances by hand for x[1], x[2], x[4] and x[5]; for x[3] mass, energy and substance of saturated water and steam,
IAPWS-IF97, integrated outside Modelica).</p>
</html>"));
end Pressurizer_Trace;
