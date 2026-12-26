within TRANSFORMTest.Fluid.FittingsAndResistances;
model Buoyancy_Reversal
  "The buoyancy-driven resistances with the density difference changing sign"
  extends TRANSFORM.Icons.Example;
  // The far-end temperature swings about the near-end temperature, so the density difference,
  // changes sign: there is a flow only while the denser water is on top. Vertical passages, 1 m long, 0.05 m across, K = 1.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  Modelica.Blocks.Sources.Sine T_set(amplitude=25, f=0.5, offset=325) "Temperature at port_b"
    annotation (Placement(transformation(extent={{70,-10},{90,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT near_up(redeclare package Medium = Medium, p=1e5, T=325, nPorts=1)
    annotation (Placement(transformation(extent={{-50,20},{-30,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.Buoyancy_withFriction rising(
    redeclare package Medium = Medium, dimension=0.05, length=1, angle=Modelica.Constants.pi/2, K=1)
    "port_a at the lower end"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT far_up(redeclare package Medium = Medium, use_T_in=true, p=1e5, nPorts=1)
    annotation (Placement(transformation(extent={{30,20},{50,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT near_down(redeclare package Medium = Medium, p=1e5, T=325, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-40},{-30,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.Buoyancy_specifyFriction falling(
    redeclare package Medium = Medium, dimension=0.05, length=1, angle=-Modelica.Constants.pi/2, K=1, f=0.02)
    "port_a at the upper end"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT far_down(redeclare package Medium = Medium, use_T_in=true, p=1e5, nPorts=1)
    annotation (Placement(transformation(extent={{30,-40},{50,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={rising.m_flow, falling.m_flow})
    annotation (Placement(transformation(extent={{70,-80},{90,-60}})));
equation
  connect(near_up.ports[1], rising.port_a);
  connect(rising.port_b, far_up.ports[1]);
  connect(near_down.ports[1], falling.port_a);
  connect(falling.port_b, far_down.ports[1]);
  connect(T_set.y, far_up.T_in);
  connect(T_set.y, far_down.T_in);
  annotation (experiment(StopTime=2, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of <code>Buoyancy_withFriction</code> (port_a at the lower end) and <code>Buoyancy_specifyFriction</code> (port_a at the upper end, a negative angle) with water at 325 K at port_a and 325 K +/- 25 K at port_b. Until t = 1 s port_b holds the lighter fluid, then the denser. A passage flows, from port_a to port_b, only while the denser fluid is on top: the first one after, the second one before t = 1 s. unitTests.x[1] and x[2] are the two flows.</p>
<p>Status: validated (reference: (f*L/D + K)*rho*v^2/2 = g*dz*(d_b - d_a), by hand with IAPWS-IF97 properties of the fluid at port_a and, for the computed friction factor, Swamee-Jain; no flow against the density difference, by the energy balance).</p>
</html>"));
end Buoyancy_Reversal;
