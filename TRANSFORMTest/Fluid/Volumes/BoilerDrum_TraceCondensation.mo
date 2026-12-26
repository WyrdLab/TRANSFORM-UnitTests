within TRANSFORMTest.Fluid.Volumes;
model BoilerDrum_TraceCondensation
  "Surface condensation in a closed boiler drum moves trace substance from the vapor to the liquid and creates none"
  extends TRANSFORM.Icons.Example;
  // All ports closed and no bulk evaporation (the liquid starts 100 kJ/kg below saturation), so mass
  // goes from vapor to liquid by condensation only, mostly at the surface. The vapor carries trace
  // substance at 1 per kg, the liquid at 0.5. Condensing vapor takes its own concentration along: the
  // vapor's concentration stays at its start and the drum's trace substance stays constant, while
  // the liquid's concentration rises.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Trace"}, C_nominal={1});
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter Real C_vapor_start=1 "Start trace substance of the vapor, per kg";
  parameter Real C_liquid_start=0.5 "Start trace substance of the liquid, per kg";
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=4,
        r_inner=1,
        th_wall=0.05),
    energyDynamics=Dynamics.FixedInitial,
    p_vapor_start=p_start,
    use_T_start=false,
    h_liquid_start=Medium.bubbleEnthalpy(sat) - 100e3,
    h_vapor_start=Medium.dewEnthalpy(sat),
    C_liquid_start={C_liquid_start},
    C_vapor_start={C_vapor_start},
    Twall_start=Medium.saturationTemperature(p_start),
    d_wall=8000,
    cp_wall=500,
    alphaM_VL=0.05) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  // A riser flow that swings around zero, far too small to change anything, while 2 kg/s of water with a trace
  // substance of 0.1 per kg replace the liquid: a drum that makes an event at every swing does not get to the end.
  TRANSFORM.Fluid.Volumes.BoilerDrum drum_swing(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=4,
        r_inner=1,
        th_wall=0.05),
    energyDynamics=Dynamics.FixedInitial,
    p_vapor_start=p_start,
    use_T_start=false,
    h_liquid_start=Medium.bubbleEnthalpy(sat) - 100e3,
    h_vapor_start=Medium.dewEnthalpy(sat) + 50e3,
    C_liquid_start={C_liquid_start},
    C_vapor_start={C_vapor_start},
    Twall_start=Medium.saturationTemperature(p_start),
    d_wall=8000,
    cp_wall=500,
    alpha_WL=0,
    alpha_WV=0) annotation (Placement(transformation(extent={{-20,-80},{20,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h riser(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    h=2e6,
    C={2},
    nPorts=1) annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  Modelica.Blocks.Sources.Sine swing(amplitude=1e-6, f=12345.67) "Riser flow"
    annotation (Placement(transformation(extent={{-100,-82},{-80,-62}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h feedwater(
    redeclare package Medium = Medium,
    m_flow=2,
    h=Medium.bubbleEnthalpy(sat) - 100e3,
    C={0.1},
    nPorts=1) annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h downcomer(
    redeclare package Medium = Medium,
    m_flow=-2,
    h=Medium.bubbleEnthalpy(sat) - 100e3,
    nPorts=1) annotation (Placement(transformation(extent={{60,-90},{40,-70}})));
  Real mC=drum.mC_vapor[1] + drum.mC_liquid[1] "Trace substance in the drum";
  Real dmC(unit="1")=(mC - mC_start)/mC_start "Trace substance created, over what the drum held at the start";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={drum.C_vapor[1] - C_vapor_start,
      dmC,drum.C_liquid[1],drum.m_flow_cSurface,drum_swing.C_liquid[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  final parameter Medium.SaturationProperties sat=Medium.setSat_p(p_start);
  parameter Real mC_start(fixed=false) "Trace substance in the drum at the start";
initial equation
  mC_start = mC;
equation
  connect(swing.y, riser.m_flow_in) annotation (Line(points={{-79,-72},{-60,-72}}, color={0,0,127}));
  connect(riser.ports[1], drum_swing.riserPort) annotation (Line(points={{-40,-80},{-14,-80},{-14,-76}}, color={0,127,255}));
  connect(feedwater.ports[1], drum_swing.feedwaterPort) annotation (Line(points={{40,-50},{30,-50},{30,-44},{14,-44}}, color={0,127,255}));
  connect(downcomer.ports[1], drum_swing.downcomerPort) annotation (Line(points={{40,-80},{14,-80},{14,-76}}, color={0,127,255}));
  annotation (
    experiment(
      StopTime=200,
      Interval=1,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: surface condensation in a closed <code>TRANSFORM.Fluid.Volumes.BoilerDrum</code>
moves trace substance from the vapor to the liquid with the condensing mass, so the vapor keeps its
concentration and the drum's trace substance stays constant.</p>
<p>x[5]: concentration of the liquid of a second drum, in which 2 kg/s of water with 0.1 per kg replace the liquid while a riser flow of
1e-6 kg/s changes its sign 24691 times per second.</p>
<p>Status: validated (reference: x[1] and x[2] are zero; x[5] is the solution of the balance of a mixed volume,
<code>0.1 + 0.4*exp(-2*t/m)</code> with the mass <code>m</code> of the liquid from IAPWS-IF97, outside Modelica), regression-locked for x[3] and x[4].</p>
</html>"));
end BoilerDrum_TraceCondensation;
