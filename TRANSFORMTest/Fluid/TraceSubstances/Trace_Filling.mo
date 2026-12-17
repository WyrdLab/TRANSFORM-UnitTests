within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_Filling
  "Concentration of tanks and volumes that fill with fluid of another concentration"
  extends TRANSFORM.Icons.Example;
  // Nothing leaves these components while they fill, so their mass m changes. Whatever the pressure
  // and temperature do, the trace substance each holds is what it held at the start plus what came in:
  // m*C = m_start*C_start + m_flow*C_in*time.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  package Gas = Modelica.Media.Air.DryAirNasa (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  import Modelica.Fluid.Types.Dynamics;
  constant Real C_in=1e-6 "Concentration of the water entering, per kg";
  parameter Real C_start=0.25e-6 "Concentration at the start, per kg";
  parameter SI.MassFlowRate m_flow=10 "Flow into each tank";
  parameter SI.MassFlowRate m_flow_gas=0.02 "Flow into the volume and the pipe with air";
  // Constants, not parameters: with parameters OpenModelica 1.27 starts the enthalpies at zero.
  constant SI.Temperature T=320 "Temperature of the liquid and the air entering";
  constant SI.Pressure p=1e5;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T liquid1(
    redeclare package Medium = Medium,
    m_flow=m_flow/2,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T liquid4(
    redeclare package Medium = Medium,
    m_flow=m_flow/2,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{0,60},{-20,80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T liquid2(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-100,-5},{-80,15}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T liquid3(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-100,45},{-80,65}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T gas1(
    redeclare package Medium = Gas,
    m_flow=m_flow_gas,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-100,-40},{-80,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T gas2(
    redeclare package Medium = Gas,
    m_flow=m_flow_gas,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-100,-65},{-80,-45}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank(
    redeclare package Medium = Medium,
    A=1,
    p_start=p,
    level_start=1,
    T_start=T,
    C_start={C_start}) annotation (Placement(transformation(extent={{-50,20},{-30,40}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_1Port(
    redeclare package Medium = Medium,
    A=1,
    p_start=p,
    level_start=1,
    T_start=T,
    C_start={C_start}) annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Fluid.Volumes.DumpTank dumpTank(
    redeclare package Medium = Medium,
    A=1,
    p_start=p,
    level_start=1,
    T_start=T,
    C_start={C_start}) annotation (Placement(transformation(extent={{50,20},{70,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Gas,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1),
    energyDynamics=Dynamics.FixedInitial,
    p_start=p,
    T_start=T,
    C_start={C_start}) annotation (Placement(transformation(extent={{-50,-40},{-30,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Gas,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=3, dimension=0.3, length=15),
    energyDynamics=Dynamics.FixedInitial,
    p_a_start=p,
    T_a_start=T,
    m_flow_a_start=m_flow_gas,
    Cs_start=fill({C_start}, 3)) annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  function held "Concentration from what was held at the start and what came in"
    extends Modelica.Icons.Function;
    input SI.Mass m "Mass held now";
    input SI.Mass m_in "Mass that came in since the start";
    input Real y_start "Concentration at the start";
    input Real y_in "Concentration of what came in";
    output Real y "Concentration now";
  algorithm
    y := ((m - m_in)*y_start + m_in*y_in)/m;
  end held;
  SI.Mass m_in=m_flow*time "Liquid into each tank since the start";
  SI.Mass m_in_gas=m_flow_gas*time "Air into the volume and into the pipe since the start";
  Real y_start=C_start/C_in;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={tank.C[1]/C_in - held(tank.m, m_in, y_start, 1),
      tank_1Port.C[1]/C_in - held(tank_1Port.m, m_in, y_start, 1),
      dumpTank.C[1]/C_in - held(dumpTank.m, m_in, y_start, 1),
      volume.C[1]/C_in - held(volume.m, m_in_gas, y_start, 1),
      sum(pipe.mCs[:, 1])/sum(pipe.ms)/C_in - held(sum(pipe.ms), m_in_gas, y_start, 1),
      dumpTank.C[1]/C_in,
      volume.C[1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(liquid1.ports[1], tank.port_a) annotation (Line(points={{-80,30},{-60,30},{-60,24},{-47,24}}, color={0,127,255}));
  connect(liquid4.ports[1], tank.port_b) annotation (Line(points={{-20,70},{-26,70},{-26,24},{-33,24}}, color={0,127,255}));
  connect(liquid2.ports[1], tank_1Port.port) annotation (Line(points={{-80,5},{10,5},{10,21.6}}, color={0,127,255}));
  connect(liquid3.ports[1], dumpTank.port_a) annotation (Line(points={{-80,55},{60,55},{60,38.4}}, color={0,127,255}));
  connect(gas1.ports[1], volume.port_a) annotation (Line(points={{-80,-30},{-46,-30}}, color={0,127,255}));
  connect(gas2.ports[1], pipe.port_a) annotation (Line(points={{-80,-55},{-10,-55},{-10,-30},{0,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: the trace substance held by an <code>ExpansionTank</code>, an <code>ExpansionTank_1Port</code>, a <code>DumpTank</code>, and a <code>SimpleVolume</code> and a closed pipe with air is what they held at the start plus what came in, while their mass grows.</p>
</html>"));
end Trace_Filling;
