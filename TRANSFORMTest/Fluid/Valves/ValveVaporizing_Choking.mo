within TRANSFORMTest.Fluid.Valves;
model ValveVaporizing_Choking
  "Hot water through a valve whose outlet pressure falls until the flow chokes"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  Modelica.Blocks.Sources.Ramp p_out(
    height=-13e5,
    duration=1,
    offset=15e5) "Outlet pressure"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(
    redeclare package Medium = Medium,
    p=20e5,
    T=450,
    nPorts=2)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=450,
    nPorts=2)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.Valves.ValveVaporizing valve(
    redeclare package Medium = Medium,
    Av=1.2e-4,
    dp_nominal=5e5,
    m_flow_nominal=2.5) "Flow coefficient given, selection left at its default"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.Valves.ValveVaporizing valve_Kv(
    redeclare package Medium = Medium,
    CvData=Modelica.Fluid.Types.CvTypes.Kv,
    Kv=5,
    Fl_nominal=0.8,
    dp_nominal=5e5,
    m_flow_nominal=2.5) "Flow coefficient Kv and a lower pressure recovery factor"
    annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  Modelica.Blocks.Sources.Constant opening(k=0.75)
    annotation (Placement(transformation(extent={{-40,50},{-20,70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={valve.m_flow,valve_Kv.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_out.y, outlet.p_in);
  connect(opening.y, valve.opening);
  connect(opening.y, valve_Kv.opening);
  connect(inlet.ports[1], valve.port_a);
  connect(valve.port_b, outlet.ports[1]);
  connect(inlet.ports[2], valve_Kv.port_a);
  connect(valve_Kv.port_b, outlet.ports[2]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ValveVaporizing</code>: water at 20 bar and 450 K, valves open to 75 %, the outlet pressure falls from 15 to 2 bar.</p>
<p>x[1]: mass flow rate of a valve with <code>Av</code> = 1.2e-4 m2 and the default choice of the flow coefficient. x[2]: mass flow rate of
a valve with <code>Kv</code> = 5 m3/h and a pressure recovery factor of 0.8. Both flows stay constant once the valve chokes.</p>
<p>Status: validated (reference: IEC 60534 choked pressure drop with IAPWS properties, by hand).</p>
</html>"));
end ValveVaporizing_Choking;
