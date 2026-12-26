within TRANSFORMTest.Fluid.Volumes;
model Pressurizer_NoFlowReversal
  "Pressurizers with allowFlowReversal = false give off steam and water"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter SI.MassFlowRate m_flows[2]={1.5,6} "Steam out of vessel 1, water out of vessel 2";
  parameter SI.SpecificEnthalpy h_behind=500e3 "Enthalpy in the lines behind the ports, which must not matter";
  // Outside Modelica: one volume of saturated water and steam (IAPWS-IF97) that loses m_flows with the
  // enthalpy of its steam (1) or of its water (2).
  parameter SI.Pressure p_ref[2]={6.10122971e6,6.81542154e6} "Pressure at the end";
  inner TRANSFORM.Fluid.System system(p_start=p_start)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Pressurizer pressurizer[2](
    redeclare each package Medium = Medium,
    redeclare each model DrumType =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.Traditional (r_1=1.1, r_2=1.1, h_2=1.5, r_3=1.1),
    redeclare each model BulkEvaporation =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.ConstantTimeDelay (tau=0.5),
    redeclare each model BulkCondensation =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.ConstantTimeDelay (tau=0.5),
    redeclare each model MassTransfer_VL =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantMassTransportCoefficient (alphaD0=0),
    redeclare each model HeatTransfer_VL =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantHeatTransferCoefficient (alpha0=0),
    redeclare each model HeatTransfer_WL =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0),
    redeclare each model HeatTransfer_WV =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0),
    each allowFlowReversal=false,
    each energyDynamics=Dynamics.FixedInitial,
    each massDynamics=Dynamics.FixedInitial,
    each p_start=p_start,
    each Vfrac_liquid_start=0.55)
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  Modelica.Fluid.Sources.MassFlowSource_h steam[2](
    redeclare each package Medium = Medium,
    each h=h_behind,
    m_flow={-m_flows[1],0},
    each nPorts=1) annotation (Placement(transformation(extent={{60,40},{40,60}})));
  Modelica.Fluid.Sources.MassFlowSource_h surge[2](
    redeclare each package Medium = Medium,
    each h=h_behind,
    m_flow={0,-m_flows[2]},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Modelica.Fluid.Sources.MassFlowSource_h spray[2](
    redeclare each package Medium = Medium,
    each h=h_behind,
    each m_flow=0,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedTemperature wall[4](each T=600)
    "Wall, no heat transfer coefficient"
    annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow heater[4](each Q_flow=0)
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4, x={pressurizer[1].p,pressurizer[2].p,pressurizer[1].level,pressurizer[2].level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:2 loop
    connect(spray[i].ports[1], pressurizer[i].sprayPort) annotation (Line(points={{-40,50},{-12,50},{-12,20}}, color={0,127,255}));
    connect(surge[i].ports[1], pressurizer[i].surgePort) annotation (Line(points={{-40,-50},{-0.2,-50},{-0.2,-19.8}}, color={0,127,255}));
    connect(steam[i].ports[1], pressurizer[i].steamPort) annotation (Line(points={{40,50},{12,50},{12,20}}, color={0,127,255}));
    connect(wall[i].port, pressurizer[i].heatPort_WL) annotation (Line(points={{40,-50},{34,-50},{34,-8},{20,-8}}, color={191,0,0}));
    connect(wall[i + 2].port, pressurizer[i].heatPort_WV) annotation (Line(points={{40,-50},{34,-50},{34,8},{20,8}}, color={191,0,0}));
    connect(heater[i].port, pressurizer[i].liquidHeater) annotation (Line(points={{-40,-10},{-30,-10},{-30,-8},{-20,-8}}, color={191,0,0}));
    connect(heater[i + 2].port, pressurizer[i].vaporHeater) annotation (Line(points={{-40,-10},{-30,-10},{-30,8},{-20,8}}, color={191,0,0}));
  end for;
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of <code>TRANSFORM.Fluid.Volumes.Pressurizer</code> with <code>allowFlowReversal=false</code>: steam leaves with the enthalpy of
the vapor and water at the surge line with that of the liquid, whatever is behind the ports.</p>
<p>x[1], x[2]: pressure of the vessel that gives off steam and of the one that gives off water; at 100 s they must be at <code>p_ref</code>. x[3], x[4]:
their levels.</p>
<p>Status: validated (reference: mass and energy of saturated water and steam in one volume, IAPWS-IF97, integrated outside Modelica).</p>
</html>"));
end Pressurizer_NoFlowReversal;
