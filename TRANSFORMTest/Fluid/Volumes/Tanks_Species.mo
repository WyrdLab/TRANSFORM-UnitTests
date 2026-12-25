within TRANSFORMTest.Fluid.Volumes;
model Tanks_Species "Three tanks of humid air filled with air of another composition"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.IdealGases.MixtureGases.AirSteam "Steam and air, two independent mass fractions";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank(
    redeclare package Medium = Medium,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.004,0.996},
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_1Port(
    redeclare package Medium = Medium,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.004,0.996},
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank dumpTank(
    redeclare package Medium = Medium,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.004,0.996},
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{50,10},{70,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank steadyMass(
    redeclare package Medium = Medium,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.004,0.996},
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Steady mass and species" annotation (Placement(transformation(extent={{-70,50},{-50,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[4](
    redeclare each package Medium = Medium,
    each m_flow=0.1,
    each T=300,
    each X={0.012,0.988},
    each nPorts=1) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1) annotation (Placement(transformation(extent={{-50,-90},{-30,-70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=2e5 + 20,
    T=300,
    X={0.012,0.988},
    nPorts=1) annotation (Placement(transformation(extent={{20,-90},{0,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={1000*tank.Xi[1],1000*tank_1Port.Xi[1],1000*dumpTank.Xi[1],tank.level,tank_1Port.level,dumpTank.level,1000*steadyMass.Xi[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], tank.port_a) annotation (Line(points={{10,-40},{10,-20},{-67,-20},{-67,14}}, color={0,127,255}));
  connect(source[2].ports[1], tank_1Port.port) annotation (Line(points={{10,-40},{10,-20},{0,-20},{0,11.6}}, color={0,127,255}));
  connect(source[3].ports[1], dumpTank.port_a) annotation (Line(points={{10,-40},{30,-40},{30,40},{60,40},{60,28.4}}, color={0,127,255}));
  connect(source[4].ports[1], steadyMass.port_a) annotation (Line(points={{10,-40},{30,-40},{30,80},{-60,80},{-60,68.4}}, color={0,127,255}));
  connect(steadyMass.port_b, resistance.port_a) annotation (Line(points={{-60,51.6},{-60,40},{-90,40},{-90,-80},{-47,-80}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{-33,-80},{0,-80}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the species balance of <code>ExpansionTank</code>, <code>ExpansionTank_1Port</code> and <code>DumpTank</code>: tanks of humid air with
4 g/kg of water, filled at the same temperature with air that has 12 g/kg.</p>
<p>x[1] to x[3]: water in the three tanks (g/kg). x[4] to x[6]: levels. x[7]: water in a <code>DumpTank</code> with
<code>massDynamics=SteadyState</code> and an outlet, whose species balance is steady as well: the composition of the inflow.</p>
<p>Status: validated (reference: mixing of the start mass and the inflow, and the ideal gas law of the mixture, by hand).</p>
</html>"));
end Tanks_Species;
