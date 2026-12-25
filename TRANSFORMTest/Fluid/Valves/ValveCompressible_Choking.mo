within TRANSFORMTest.Fluid.Valves;
model ValveCompressible_Choking "Air through valves whose flow chokes, falls to zero and turns"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir;
  SI.AbsolutePressure p_out=1e5 + 7e5*time "From 1 to 8 bar";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, p=6e5, T=360, nPorts=3) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, use_p_in=true, T=300, nPorts=3)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.Valves.ValveCompressible valve_Av(redeclare package Medium = Medium, CvData=Modelica.Fluid.Types.CvTypes.Av, Av=1.5e-4, Fxt_full=0.6, p_nominal=6e5,
    dp_nominal=1e5, m_flow_nominal=0.2) "Flow coefficient in m2" annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Valves.ValveCompressible valve_Kv(redeclare package Medium = Medium, CvData=Modelica.Fluid.Types.CvTypes.Kv, Kv=6, checkValve=true, p_nominal=6e5,
    redeclare function xtCharacteristic = TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.linear,
    dp_nominal=1e5, m_flow_nominal=0.2) "Flow coefficient in m3/h, critical ratio in proportion to the opening, no flow backward"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Valves.ValveCompressible valve_point(redeclare package Medium = Medium, p_nominal=5e5, dp_nominal=3e5, m_flow_nominal=0.3, rho_nominal=4, opening_nominal=0.9,
    redeclare function valveCharacteristic = TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.quadratic)
    "Flow coefficient from an operating point with choked flow" annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Modelica.Blocks.Sources.Constant opening[3](k={0.8,0.75,0.5}) annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={valve_Av.m_flow,valve_Kv.m_flow,valve_point.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  outlet.p_in = p_out;
  connect(opening[1].y, valve_Av.opening) annotation (Line(points={{-39,70},{0,70},{0,48}}, color={0,0,127}));
  connect(opening[2].y, valve_Kv.opening) annotation (Line(points={{-39,70},{20,70},{20,14},{0,14},{0,8}}, color={0,0,127}));
  connect(opening[3].y, valve_point.opening) annotation (Line(points={{-39,70},{24,70},{24,-24},{0,-24},{0,-32}}, color={0,0,127}));
  connect(inlet.ports[1], valve_Av.port_a) annotation (Line(points={{-40,0},{-30,0},{-30,40},{-10,40}}, color={0,127,255}));
  connect(inlet.ports[2], valve_Kv.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(inlet.ports[3], valve_point.port_a) annotation (Line(points={{-40,0},{-30,0},{-30,-40},{-10,-40}}, color={0,127,255}));
  connect(valve_Av.port_b, outlet.ports[1]) annotation (Line(points={{10,40},{30,40},{30,0},{40,0}}, color={0,127,255}));
  connect(valve_Kv.port_b, outlet.ports[2]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  connect(valve_point.port_b, outlet.ports[3]) annotation (Line(points={{10,-40},{30,-40},{30,0},{40,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ValveCompressible</code>: air of 6 bar and 360 K upstream, the outlet pressure rises from 1 to 8 bar. The flow is choked at first, falls to zero at 6 bar and is reversed
after that, with air of 300 K.</p>
<p>x[1]: mass flow rate of a valve with <code>Av</code> = 1.5e-4 m2 at an opening of 0.8 and a critical ratio of 0.6. x[2]: valve with <code>Kv</code> = 6 m3/h at an opening of 0.75 whose critical ratio
falls with the opening, and which lets nothing pass backward. x[3]: valve sized from an operating point with choked flow, a quadratic characteristic and an opening of 0.5.</p>
<p>Status: validated (reference: flow of a compressible fluid through a control valve, IEC 60534-2-1, by hand).</p>
</html>"));
end ValveCompressible_Choking;
