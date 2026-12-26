within TRANSFORMTest.Fluid.Valves;
model CheckValve_SmallResistance
  "Check valves with the default resistance that start closed and open, and start open and close"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Pressure p=3e5;
  SI.PressureDifference dp=8e4*cos(2*Modelica.Constants.pi*time) "Swing of the pressures behind and before the valves";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT before[2](redeclare each package Medium = Medium, each p=p, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.Valves.CheckValve valve[2](redeclare each package Medium = Medium)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance pipe[2](redeclare each package Medium = Medium, R={4e4,5e4})
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT behind[2](redeclare each package Medium = Medium, each use_p_in=true, p_in={p + dp,p - dp}, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  SI.Mass m[2](each start=0, each fixed=true) "Water that passed";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={valve[1].m_flow,m[1],m[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(m) = valve.m_flow;
  connect(before[:].ports[1], valve.port_a);
  connect(valve.port_b, pipe.port_a);
  connect(pipe.port_b, behind[:].ports[1]);
  annotation (experiment(StopTime=1.5, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>CheckValve</code> with its default resistance, close to zero, before a linear resistance of 40 and 50 kPa/(kg/s). The pressure difference swings by 80 kPa; the first valve starts closed and the second one open.</p>
<p>x[1]: flow through the first valve. x[2], x[3]: water that has passed the valves.</p>
<p>Status: validated (reference: pressure difference over resistance while it is positive, none while it is negative, and its integral, by hand).</p>
</html>"));
end CheckValve_SmallResistance;
