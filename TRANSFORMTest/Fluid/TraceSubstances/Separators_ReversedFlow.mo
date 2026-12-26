within TRANSFORMTest.Fluid.TraceSubstances;
model Separators_ReversedFlow "Separators of trace substances whose fluid or carrier flows backwards"
  extends TRANSFORM.Icons.Example;
  package He = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"a","b"});
  TRANSFORM.Fluid.TraceComponents.SimpleSeparator simple(redeclare package Medium = He, eta={0.5,0.3})
    annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator fluid(
    redeclare package Medium = He,
    redeclare package Medium_carrier = He,
    use_port_sepFluid=false,
    iSep={1,2},
    eta={0.5,0.25}) "Fluid reversed" annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator carrier(
    redeclare package Medium = He,
    redeclare package Medium_carrier = He,
    use_port_sepFluid=false,
    iSep={1,2},
    eta={0.5,0.25}) "Carrier reversed" annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T back[3](
    redeclare each package Medium = He,
    m_flow={1,0.5,0.2},
    T={350,340,310},
    C={{4,2},{4,2},{3,5}},
    each nPorts=1) "Enter at the design outlets" annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T joining[3](
    redeclare each package Medium = He,
    each m_flow=0.1,
    T={300,300,370},
    each C={1,0},
    each nPorts=1) "Join behind the separators" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T forward[2](
    redeclare each package Medium = He,
    m_flow={0.2,0.4},
    each T=310,
    each C={3,5},
    each nPorts=1) "Carrier of the second separator, fluid of the third" annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort T[3](redeclare each package Medium = He) annotation (Placement(transformation(extent={{-40,80},{-60,100}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[5](
    redeclare each package Medium = He,
    each p=1e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={T[1].T,T[2].T,T[3].T,inStream(sink[2].ports[1].C_outflow[1]),fluid.port_b_carrier.C_outflow[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(back[1].ports[1], simple.port_b);
  connect(back[2].ports[1], fluid.port_b);
  connect(back[3].ports[1], carrier.port_b_carrier);
  connect(simple.port_a, T[1].port_a);
  connect(fluid.port_a, T[2].port_a);
  connect(carrier.port_a_carrier, T[3].port_a);
  for i in 1:3 loop
    connect(joining[i].ports[1], T[i].port_a);
    connect(T[i].port_b, sink[i].ports[1]);
  end for;
  connect(forward[1].ports[1], fluid.port_a_carrier);
  connect(fluid.port_b_carrier, sink[4].ports[1]);
  connect(forward[2].ports[1], carrier.port_a);
  connect(carrier.port_b, sink[5].ports[1]);
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of <code>SimpleSeparator</code> and <code>TraceSeparator</code> with a reversed flow, which they pass on without separating anything. Helium leaves each separator at its design inlet and is joined there by 0.1 kg/s.</p>
<p>x[1]: temperature behind the joint, 1 kg/s of 350 K through a <code>SimpleSeparator</code>. x[2]: 0.5 kg/s of 340 K through the fluid side of a <code>TraceSeparator</code>.
x[3]: 0.2 kg/s of 310 K through the carrier side of another one. x[4]: concentration of the first substance behind the joint of x[2].
x[5]: concentration of the first substance in the carrier that leaves the separator of x[2], as it enters.</p>
<p>Status: validated (reference: mixing of the two flows, by hand).</p>
</html>"));
end Separators_ReversedFlow;
