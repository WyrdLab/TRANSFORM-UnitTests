within TRANSFORMTest.Fluid.FittingsAndResistances;
model StaticHead_ZeroFlow
  "ElevationChange in series with three resistances, and PipeLoss narrow and wide: the flow reverses with the warm water on top"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  constant Real pi=Modelica.Constants.pi;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{70,70},{90,90}})));
  parameter SI.Length height=5 "Rise from the cold to the warm water";
  parameter SI.Pressure p_top=1e6 "Pressure at the top";
  SI.Pressure p_bottom=p_top + 48000 + 8000*cos(pi*time) "From above the head of the cold water to below that of the warm water";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold[5](redeclare each package Medium = Medium, each use_p_in=true, each p_in=p_bottom, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT warm[5](redeclare each package Medium = Medium, each p=p_top, each T=350, each nPorts=1)
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.ElevationChange rise[3](redeclare each package Medium = Medium, each dheight=height, each use_arrivingFluid=true)
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss(redeclare package Medium = Medium, dp_nominal=1e4, m_flow_nominal=2, d_nominal=990)
    annotation (Placement(transformation(extent={{0,70},{20,90}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=4000)
    annotation (Placement(transformation(extent={{0,40},{20,60}})));
  TRANSFORM.Fluid.Valves.ValveIncompressible valve(redeclare package Medium = Medium, dp_nominal=1.5e4, m_flow_nominal=3, rho_nominal=995, opening=1)
    annotation (Placement(transformation(extent={{0,10},{20,30}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss narrow(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (dimension_avg=0.002, dlength=9, dheight=height))
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss wide(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (dimension_avg=0.5, dlength=7, dheight=height),
    K_ab=3,
    K_ba=2) annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={loss.port_a.m_flow,resistance.port_a.m_flow,valve.port_a.m_flow,1e3*narrow.port_a.m_flow,wide.port_a.m_flow})
    annotation (Placement(transformation(extent={{80,-90},{100,-70}})));
equation
  connect(cold[1:3].ports[1], rise.port_a);
  connect(rise[1].port_b, loss.port_a);
  connect(rise[2].port_b, resistance.port_a);
  connect(rise[3].port_b, valve.port_a);
  connect(loss.port_b, warm[1].ports[1]);
  connect(resistance.port_b, warm[2].ports[1]);
  connect(valve.port_b, warm[3].ports[1]);
  connect(cold[4].ports[1], narrow.port_a);
  connect(narrow.port_b, warm[4].ports[1]);
  connect(cold[5].ports[1], wide.port_a);
  connect(wide.port_b, warm[5].ports[1]);
  annotation (experiment(StopTime=2, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of a static head at zero flow. Water of 300 K stands 5 m below water of 350 K and 10 bar. The pressure at the bottom falls from 56 to 40 kPa above that at the top and rises again:
the flow is upward above the head of the cold water (48.9 kPa), zero between the two heads and downward below that of the warm water (47.8 kPa).
An <code>ElevationChange</code> lies in series with a <code>NominalLoss</code>, a <code>SpecifiedResistance</code> and a valve; two <code>PipeLoss</code> have 2 mm and 500 mm bore.</p>
<p>x[1] to x[3]: flows through the three resistances. x[4]: 1000 times the flow in the narrow pipe. x[5]: flow in the wide pipe.</p>
<p>Status: validated (reference: density*gravity*height of the arriving water and the law of each resistance, by hand with IAPWS-IF97 properties; no flow between the two heads).</p>
</html>"));
end StaticHead_ZeroFlow;
