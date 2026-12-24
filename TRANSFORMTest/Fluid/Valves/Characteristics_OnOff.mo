within TRANSFORMTest.Fluid.Valves;
model Characteristics_OnOff "Characteristics of the opening, and an on-off valve with and without leakage"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Time t_end=10 "Time to open the valves";
  TRANSFORM.Fluid.Valves.ValveIncompressible equalPercentage(
    redeclare package Medium = Medium,
    redeclare function valveCharacteristic = TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.equalPercentage (rangeability=30, delta=0.1),
    CvData=Modelica.Fluid.Types.CvTypes.Av,
    Av=2e-4,
    dp_nominal=2e5,
    m_flow_nominal=3) annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  TRANSFORM.Fluid.Valves.ValveIncompressible quadratic(
    redeclare package Medium = Medium,
    redeclare function valveCharacteristic = TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.quadratic,
    CvData=Modelica.Fluid.Types.CvTypes.Av,
    Av=3e-4,
    dp_nominal=2e5,
    m_flow_nominal=4) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Valves.ValveIncompressible one(
    redeclare package Medium = Medium,
    redeclare function valveCharacteristic = TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.one,
    CvData=Modelica.Fluid.Types.CvTypes.Av,
    Av=1e-4,
    dp_nominal=2e5,
    m_flow_nominal=1.5) annotation (Placement(transformation(extent={{-10,0},{10,20}})));
  TRANSFORM.Fluid.Valves.ValveDiscrete tight(
    redeclare package Medium = Medium,
    dp_nominal=5e4,
    m_flow_nominal=2) "No leakage" annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.Valves.ValveDiscrete leaking(
    redeclare package Medium = Medium,
    dp_nominal=5e4,
    m_flow_nominal=2,
    opening_min=0.05) "Leakage of 5 %" annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  Modelica.Blocks.Sources.Ramp position(height=1, duration=t_end) "Opening of the first three valves"
    annotation (Placement(transformation(extent={{-40,80},{-20,100}})));
  Modelica.Blocks.Sources.BooleanTable open(table={3,7}, startValue=false) "Open from 3 to 7 s"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Modelica.Blocks.Sources.Ramp p_far(
    height=2e5,
    duration=t_end,
    offset=4e5) "Outlet pressure of the on-off valves: above that at the inlet after 5 s" annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source(
    redeclare package Medium = Medium,
    p=5e5,
    T=300,
    nPorts=5) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=300,
    nPorts=3) annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT far(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=300,
    nPorts=2) annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={equalPercentage.m_flow,quadratic.m_flow,one.m_flow,tight.m_flow,leaking.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(position.y, equalPercentage.opening);
  connect(position.y, quadratic.opening);
  connect(position.y, one.opening);
  connect(p_far.y, far.p_in);
  connect(open.y, tight.open);
  connect(open.y, leaking.open);
  connect(source.ports[1], equalPercentage.port_a);
  connect(source.ports[2], quadratic.port_a);
  connect(source.ports[3], one.port_a);
  connect(source.ports[4], tight.port_a);
  connect(source.ports[5], leaking.port_a);
  connect(equalPercentage.port_b, sink.ports[1]);
  connect(quadratic.port_b, sink.ports[2]);
  connect(one.port_b, sink.ports[3]);
  connect(tight.port_b, far.ports[1]);
  connect(leaking.port_b, far.ports[2]);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the valve characteristics <code>equalPercentage</code>, <code>quadratic</code> and <code>one</code>, and of <code>ValveDiscrete</code>, with water at 5 bar.</p>
<p>x[1] to x[3]: flow to 1 bar through three valves that open from 0 to 1 in 10 s, with the characteristics equal percentage (rangeability 30, linear below
an opening of 0.1), quadratic and one. x[4], x[5]: flow through two on-off valves, without leakage and with 5 %, open from 3 to 7 s only,
while the outlet pressure rises from 4 to 6 bar, so that the flow reverses at 5 s.</p>
<p>Status: validated (reference: flow coefficient times the characteristic, and conductance times pressure drop, by hand).</p>
</html>"));
end Characteristics_OnOff;
