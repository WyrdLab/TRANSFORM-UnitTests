within TRANSFORMTest.Fluid.Volumes;
model Pressurizer_Spray
  "Spray into a closed, insulated pressurizer: energy balance and pressure against a vessel in equilibrium"
  extends TRANSFORM.Icons.Example;
  // Each pressurizer gets 1 kg/s of spray for 50 s: subcooled (1 and 4), two-phase (2) and superheated
  // (3). Vessels 1 to 3 start saturated, vessel 4 with superheated vapor, where the enthalpy of the
  // vapor that condenses is not that of saturated vapor. No wall heat, no heaters and no exchange at the surface. The fluid must
  // gain the energy the spray brings, and no more. With fast bulk evaporation and condensation the
  // falling pressure of vessel 1 keeps both its regions saturated, so it must end at the pressure of
  // Modelica.Fluid.Vessels.ClosedVolume with the same volume, start and spray. In the other
  // vessels the regions are not saturated, so the reference does not apply to them.
  package Medium = Modelica.Media.Water.StandardWater;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter SI.SpecificEnthalpy h_spray[4]={0.8e6,2.0e6,3.0e6,0.8e6} "Enthalpy of the spray";
  parameter SI.SpecificEnthalpy h_vapor_start[4]=cat(1, fill(Medium.dewEnthalpy(sat), 3), {3.2e6})
    "Start enthalpy of the vapor region";
  inner TRANSFORM.Fluid.System system(p_start=p_start)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Pressurizer pressurizer[4](
    redeclare each package Medium = Medium,
    redeclare each model DrumType =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.Traditional (r_1=1, r_2=1, h_2=1, r_3=1),
    redeclare each model BulkEvaporation =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.ConstantTimeDelay (tau=1),
    redeclare each model BulkCondensation =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.ConstantTimeDelay (tau=1),
    redeclare each model MassTransfer_VL =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantMassTransportCoefficient (alphaD0=0),
    redeclare each model HeatTransfer_VL =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantHeatTransferCoefficient (alpha0=0),
    redeclare each model HeatTransfer_WL =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0),
    redeclare each model HeatTransfer_WV =
        TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0),
    each energyDynamics=Dynamics.FixedInitial,
    each massDynamics=Dynamics.FixedInitial,
    each p_start=p_start,
    h_vapor_start=h_vapor_start,
    each Vfrac_liquid_start=0.6)
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  Modelica.Fluid.Vessels.ClosedVolume vessel(
    redeclare package Medium = Medium,
    V=V,
    use_portsData=false,
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.FixedInitial,
    p_start=p_start,
    use_T_start=false,
    h_start=h_start,
    nPorts=1) "Reference: liquid and vapor in equilibrium"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Modelica.Fluid.Sources.MassFlowSource_h spray[4](
    redeclare each package Medium = Medium,
    h=h_spray,
    each use_m_flow_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  Modelica.Fluid.Sources.MassFlowSource_h sprayRef(
    redeclare package Medium = Medium,
    h=h_spray[1],
    use_m_flow_in=true,
    nPorts=1) annotation (Placement(transformation(extent={{30,40},{50,60}})));
  Modelica.Fluid.Sources.MassFlowSource_h closed[8](
    redeclare each package Medium = Medium,
    each h=1.6e6,
    each m_flow=0,
    each nPorts=1) "Surge and steam ports, no flow"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedTemperature wall[8](each T=600)
    "Wall, no heat transfer coefficient"
    annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow heater[8](each Q_flow=0)
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  Modelica.Blocks.Sources.Trapezoid sprayFlow(
    rising=1,
    width=49,
    falling=1,
    period=1000,
    nperiod=1,
    startTime=10) "Spray flow, 50 kg in all"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  SI.Energy E_spray[4](each start=0, each fixed=true) "Enthalpy brought by the spray";
  SI.Energy U[4]=pressurizer.U_liquid + pressurizer.U_vapor "Energy of the fluid";
  Real dE[4](each unit="1")={(U[i] - U_start[i] - E_spray[i])/(50*h_spray[i]) for i in 1:4}
    "Energy gained beyond what the spray brought, over what it brings in all";
  SI.PressureDifference dp=pressurizer[1].p - vessel.medium.p "Pressure against the reference";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={pressurizer[1].level,
      pressurizer[1].p,pressurizer[2].p,pressurizer[3].p,dp,sqrt(dE*dE)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  final parameter SI.Volume V=pressurizer[1].drumType.V_total_parameter;
  final parameter Medium.SaturationProperties sat=Medium.setSat_p(p_start);
  final parameter SI.Mass m_l=0.6*V*Medium.bubbleDensity(sat);
  final parameter SI.Mass m_v=0.4*V*Medium.dewDensity(sat);
  final parameter SI.SpecificEnthalpy h_start=(m_l*Medium.bubbleEnthalpy(sat) + m_v*
      Medium.dewEnthalpy(sat))/(m_l + m_v) "Both phases together";
  parameter SI.Energy U_start[4](each fixed=false) "Energy of the fluid at the start";
initial equation
  U_start = U;
equation
  der(E_spray) = {sprayFlow.y*h_spray[i] for i in 1:4};
  for i in 1:4 loop
    connect(sprayFlow.y, spray[i].m_flow_in) annotation (Line(points={{-79,50},{-70,50},{-70,58},{-60,58}}, color={0,0,127}));
    connect(spray[i].ports[1], pressurizer[i].sprayPort) annotation (Line(points={{-40,50},{-12,50},{-12,20}}, color={0,127,255}));
    connect(closed[i].ports[1], pressurizer[i].surgePort) annotation (Line(points={{-40,-50},{-0.2,-50},{-0.2,-19.8}}, color={0,127,255}));
    connect(closed[i + 4].ports[1], pressurizer[i].steamPort) annotation (Line(points={{-40,-50},{30,-50},{30,30},{12,30},{12,20}}, color={0,127,255}));
    connect(wall[i].port, pressurizer[i].heatPort_WL) annotation (Line(points={{40,-50},{34,-50},{34,-8},{20,-8}}, color={191,0,0}));
    connect(wall[i + 4].port, pressurizer[i].heatPort_WV) annotation (Line(points={{40,-50},{34,-50},{34,8},{20,8}}, color={191,0,0}));
    connect(heater[i].port, pressurizer[i].liquidHeater) annotation (Line(points={{-40,-10},{-30,-10},{-30,-8},{-20,-8}}, color={191,0,0}));
    connect(heater[i + 4].port, pressurizer[i].vaporHeater) annotation (Line(points={{-40,-10},{-30,-10},{-30,8},{-20,8}}, color={191,0,0}));
  end for;
  connect(sprayFlow.y, sprayRef.m_flow_in) annotation (Line(points={{-79,50},{-70,50},{-70,70},{20,70},{20,58},{30,58}}, color={0,0,127}));
  connect(sprayRef.ports[1], vessel.ports[1]) annotation (Line(points={{50,50},{56,50},{56,-14},{70,-14},{70,-10}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=0.2, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: spray into a closed, insulated <code>TRANSFORM.Fluid.Volumes.Pressurizer</code>
adds the energy it brings and nothing more, and subcooled spray lowers the pressure to that of
<code>Modelica.Fluid.Vessels.ClosedVolume</code> with the same content.</p>
</html>"));
end Pressurizer_Spray;
