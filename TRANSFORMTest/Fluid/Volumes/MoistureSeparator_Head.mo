within TRANSFORMTest.Fluid.Volumes;
model MoistureSeparator_Head "Static head between the ports of a tall moisture separator"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_start=60e5 "Start pressure";
  parameter SI.SpecificEnthalpy h_start=1.35e6 "Start enthalpy, water with some steam";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.MoistureSeparator separator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=3, dheight=6),
    p_start=p_start,
    use_T_start=false,
    h_start=h_start,
    eta_sep=0.4,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h inlet(
    redeclare package Medium = Medium,
    m_flow=20,
    h=1.8e6,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h outlet(
    redeclare package Medium = Medium,
    m_flow=-12,
    h=2e6,
    nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain(
    redeclare package Medium = Medium,
    p=1e5,
    h=1e6,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={(separator.port_a.p - separator.port_b.p)/1e3,(separator.medium.p - separator.port_b.p)/1e3,separator.medium.p/1e5},
    x_reference={separator.m/3*9.80665*6/1e3,separator.m/3*9.80665*3/1e3,separator.medium.p/1e5}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], separator.port_a) annotation (Line(points={{-40,0},{-6,0}}, color={0,127,255}));
  connect(outlet.ports[1], separator.port_b) annotation (Line(points={{40,0},{6,0}}, color={0,127,255}));
  connect(drain.ports[1], separator.port_Liquid) annotation (Line(points={{-40,-50},{-4,-50},{-4,-4}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the pressures at the ports of <code>TRANSFORM.Fluid.Volumes.MoistureSeparator</code>, 6 m high, which takes in wet steam and
fills with it.</p>
<p>x[1]: pressure of <code>port_a</code>, at the bottom, over that of <code>port_b</code>, at the top (kPa). x[2]: pressure at mid-height over that of
<code>port_b</code> (kPa). x[3]: pressure at mid-height (bar).</p>
<p>Status: validated for x[1] and x[2] (reference: static head of the mass in the volume, by hand), regression-locked for x[3].</p>
</html>"));
end MoistureSeparator_Head;
