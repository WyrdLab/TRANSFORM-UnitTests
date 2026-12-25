within TRANSFORMTest.Fluid.FittingsAndResistances;
model PipeLoss_Shapes
  "PipeLoss with a slot and a round pipe, laminar and turbulent, and the shape factors of a rectangle, a trapezoid and a flat triangle"
  extends TRANSFORM.Icons.Example;
  import S = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  S.Rectangle rectangle(a0=0.03, b0=0.015) "Sides 2:1";
  S.Trapezoid trapezoid(a1=0.04, a2=0.05, h=0.01, theta1=atan(2), theta2=atan(2)) "Wider than high";
  S.Triangle triangle(h=0.005, beta=Modelica.Units.Conversions.from_deg(88)) "Almost flat";
  S.Annulus annulus(d0=0.01, d1=0.02, use_e_abs=false, e_rel=0.5) "Off center";
  Modelica.Blocks.Sources.Sine m_flow_lam(amplitude=0.01, f=0.5) "Mass flow rate in the laminar slot"
    annotation (Placement(transformation(extent={{-90,30},{-70,50}})));
  Modelica.Blocks.Sources.Sine m_flow_turb(amplitude=0.2, f=0.5) "Mass flow rate in the turbulent slot and the round pipe"
    annotation (Placement(transformation(extent={{-90,-30},{-70,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_lam(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-50,20},{-30,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_turb(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-40},{-30,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss slot_lam(
    redeclare package Medium = Medium,
    redeclare model Geometry = S.Rectangle (a0=0.02, b0=0.002, dlength=1.5, roughness=1e-5))
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss slot_turb(
    redeclare package Medium = Medium,
    redeclare model Geometry = S.Rectangle (a0=0.002, b0=0.02, dlength=1.5, roughness=1e-5))
    "The same slot, its sides given in the other order"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss round(
    redeclare package Medium = Medium,
    redeclare model Geometry = S.Circle (dimension_avg=0.02, dlength=1.5, roughness=1e-5), CFs={3,2})
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium, p=4e6, T=300, nPorts=2)
    annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={rectangle.ks[1],trapezoid.ks[1],triangle.ks[1],slot_lam.dp,slot_lam.v_a,slot_turb.dp,round.dp,annulus.ks[1],
        slot_lam.v_b,rectangle.ks[2],trapezoid.ks[2]})
    annotation (Placement(transformation(extent={{70,-90},{90,-70}})));
equation
  connect(m_flow_lam.y, source_lam.m_flow_in);
  connect(m_flow_turb.y, source_turb.m_flow_in);
  connect(source_lam.ports[1], slot_lam.port_a);
  connect(slot_lam.port_b, sink.ports[1]);
  connect(source_turb.ports[1], slot_turb.port_a);
  connect(slot_turb.port_b, round.port_a);
  connect(round.port_b, sink.ports[2]);
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Validation test for the friction of <code>PipeLoss</code> in a section that is not round, and for the shape factors of
<code>PipeLossResistance</code>. Water at 300 K and 40 bar, the flow a sine through zero, 1.5 m of each pipe.</p>
<p>x[1] to x[3]: laminar factor of a rectangle 30 x 15 mm, of a trapezoid with the sides 40 and 50 mm and 10 mm high, and of a triangle with
88 deg between height and side. x[4], x[5]: pressure drop and velocity of 0.01 kg/s in a slot of 20 x 2 mm, laminar. x[6]: pressure drop of
0.2 kg/s in the same slot, turbulent. x[7]: pressure drop of 0.2 kg/s in a round pipe of 20 mm, with the correction
factor <code>CFs</code> of 2. x[8]: laminar factor of a ring with 10 and 20 mm, the inner tube halfway off center. x[9]: velocity at the other end of the
laminar slot. x[10], x[11]: turbulent factor of the rectangle and the trapezoid.</p>
<p>Status: validated (reference: exact laminar flow in the five sections; Colebrook's friction factor, for the slot times the tabulated
turbulent factor 1.08; x[10], x[11] from the same table by hand).</p>
</html>"));
end PipeLoss_Shapes;
