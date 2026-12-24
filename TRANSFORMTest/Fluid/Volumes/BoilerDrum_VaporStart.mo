within TRANSFORMTest.Fluid.Volumes;
model BoilerDrum_VaporStart "A boiler drum with the default start values holds vapor above the liquid"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_start=50e5;
  parameter Medium.SaturationProperties sat=Medium.setSat_p(p_start);
  parameter SI.MassFlowRate m_flow=20 "Flow through the risers";
  parameter Real x=0.25 "Steam quality at the end of the risers";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=3, r_inner=1.2),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_vapor_start=p_start,
    level_start=1,
    alpha_WL=0,
    alpha_WV=0,
    d_wall=8000,
    cp_wall=500) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h risers(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    h=Medium.bubbleEnthalpy(sat) + x*(Medium.dewEnthalpy(sat) - Medium.bubbleEnthalpy(sat)),
    nPorts=1) annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h downcomers(
    redeclare package Medium = Medium,
    m_flow=-m_flow*(1 - x),
    h=Medium.bubbleEnthalpy(sat),
    nPorts=1) annotation (Placement(transformation(extent={{70,-50},{50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam(
    redeclare package Medium = Medium,
    m_flow=-m_flow*x,
    h=Medium.dewEnthalpy(sat),
    nPorts=1) annotation (Placement(transformation(extent={{70,30},{50,50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={drum.m_vapor,drum.m_liquid,drum.medium_vapor.p/1e5,drum.x_abs_riser})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(risers.ports[1], drum.riserPort) annotation (Line(points={{-50,-40},{-14,-40},{-14,-16}}, color={0,127,255}));
  connect(downcomers.ports[1], drum.downcomerPort) annotation (Line(points={{50,-40},{14,-40},{14,-16}}, color={0,127,255}));
  connect(steam.ports[1], drum.steamPort) annotation (Line(points={{50,40},{14,40},{14,15.2}}, color={0,127,255}));
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default start enthalpies of <code>TRANSFORM.Fluid.Volumes.BoilerDrum</code>: a drum at 50 bar, one third full. Water and
steam enter from the risers and leave through the downcomers and the steam port at the same rates, so the drum stays near its start.</p>
<p>x[1]: mass of the vapor. x[2]: mass of the liquid. x[3]: pressure (bar). x[4]: steam quality of the flow from the risers.</p>
<p>Status: validated (reference: volumes of the two regions times the densities of saturated vapor and liquid from another code).</p>
</html>"));
end BoilerDrum_VaporStart;
