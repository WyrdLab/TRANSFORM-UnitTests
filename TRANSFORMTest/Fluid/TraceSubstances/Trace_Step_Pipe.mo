within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_Step_Pipe
  "A step of a small concentration through a pipe against the exact answer"
  extends TRANSFORM.Icons.Example;
  // Water at constant temperature and flow. Every volume is perfectly mixed, so its concentration after
  // the step is known exactly: at the outlet of the pipe, that of five equal volumes in a row. Apart from
  // Trace_Step, so that a pipe alone sets the solver's accuracy. The concentration starts at C_start; the dynamics settings keep their defaults
  // (free initial conditions), so this also checks that C_start reaches the run.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  constant Real C_in=1e-6 "Concentration of the water entering, per kg";
  parameter Real C_start=0.25e-6 "Concentration in the pipe at the start, per kg";
  parameter SI.MassFlowRate m_flow=1 "Flow through the pipe";
  // Constants, not parameters: with parameters OpenModelica 1.27 starts the enthalpies at zero.
  constant SI.Temperature T=320 "Temperature of the water";
  constant SI.Pressure p=1e5 "Pressure at the outlets";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=5, dimension=0.05, length=10),
    p_a_start=p,
    T_a_start=T,
    m_flow_a_start=m_flow,
    Cs_start=fill({C_start}, 5)) annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1e3)
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  Real u=m_flow*time/pipe.ms[5] "Time over the residence time of one pipe volume";
  Real y=1 + (C_start/C_in - 1)*exp(-u)*(1 + u + u^2/2 + u^3/6 + u^4/24)
    "Exact concentration at the outlet of the pipe, over C_in";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pipe.Cs[5, 1]/C_in - y,pipe.Cs[5, 1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-20,0}}, color={0,127,255}));
  connect(pipe.port_b, resistance.port_a) annotation (Line(points={{0,0},{23,0}}, color={0,127,255}));
  connect(resistance.port_b, outlet.ports[1]) annotation (Line(points={{37,0},{70,0}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: a step of a concentration of 1e-6 per kg through a <code>GenericPipe_MultiTransferSurface</code> follows the exact answer from the start concentration.</p>
</html>"));
end Trace_Step_Pipe;
