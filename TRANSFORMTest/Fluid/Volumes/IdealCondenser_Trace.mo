within TRANSFORMTest.Fluid.Volumes;
model IdealCondenser_Trace "Trace substances in a condenser at a given pressure"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"tritium","iodine"}, C_nominal={1e-3,1e-2});
  parameter SI.MassFlowRate m_in=12 "Steam in";
  parameter SI.MassFlowRate m_out[2]={7,12} "Liquid out";
  parameter Real C_in[2]={0.004,0.01} "Trace substances of the steam";
  parameter Real C_start[2]={0.001,0.03} "Trace substances at the start";
  // By hand: m = m_0 + (m_in - m_out)*t and m*der(C) = m_in*(C_in - C)
  final parameter SI.Mass m_0(fixed=false) "Mass at the start";
  Real C_1[2]=C_in - (C_in - C_start)*(m_0/(m_0 + (m_in - m_out[1])*time))^(m_in/(m_in - m_out[1])) "While the vessel fills";
  Real C_2[2]=C_in - (C_in - C_start)*exp(-m_in*time/m_0) "With the drain that follows the steam";
  inner Modelica.Fluid.System system annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.IdealCondenser condenser[2](
    redeclare each package Medium = Medium,
    each p=2e4,
    each V_total=8,
    each V_liquid_start=1.5,
    each C_start=C_start,
    set_m_flow={false,true},
    each massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare each package Medium = Medium,
    each m_flow=m_in,
    each h=2.6e6,
    each C=C_in,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain(
    redeclare package Medium = Medium,
    m_flow=-m_out[1],
    h=2e5,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain_2(
    redeclare package Medium = Medium,
    p=2e4,
    h=2e5,
    nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={condenser[1].port_b.C_outflow[1],condenser[1].port_b.C_outflow[2],condenser[2].port_b.C_outflow[1],condenser[2].port_b.C_outflow[2]}*1e3,
    x_reference={C_1[1],C_1[2],C_2[1],C_2[2]}*1e3) annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  m_0 = condenser[1].m_total;
equation
  connect(steam.ports[1], condenser.port_a) annotation (Line(points={{-40,40},{-7,40},{-7,7}}, color={0,127,255}));
  connect(drain.ports[1], condenser[1].port_b) annotation (Line(points={{-40,-40},{0,-40},{0,-8}}, color={0,127,255}));
  connect(drain_2.ports[1], condenser[2].port_b) annotation (Line(points={{40,-40},{0,-40},{0,-8}}, color={0,127,255}));
  annotation (experiment(StopTime=300, Interval=2, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the trace substances of <code>TRANSFORM.Fluid.Volumes.IdealCondenser</code>. Steam with two substances enters at 12 kg/s.</p>
<p>x[1], x[2]: content of the drained liquid (g/kg) of a vessel that fills, as only 7 kg/s are drained. x[3], x[4]: the same where the drain follows the
steam.</p>
<p>Status: validated (reference: balance of a well-mixed vessel, by hand).</p>
</html>"));
end IdealCondenser_Trace;
