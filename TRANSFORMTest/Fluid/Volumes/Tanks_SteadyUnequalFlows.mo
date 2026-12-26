within TRANSFORMTest.Fluid.Volumes;
model Tanks_SteadyUnequalFlows "Steady tanks with two ports whose flows are not equal"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Water = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Trace"});
  package Air = Modelica.Media.Air.MoistAir (extraPropertiesNames={"Trace"}) "Air with steam, one independent mass fraction";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  // Closed loop
  constant SI.AngularFrequency w=2*Modelica.Constants.pi/2000 "Two swings in the run";
  TRANSFORM.Fluid.Volumes.ExpansionTank loopTank(
    redeclare package Medium = Water,
    A=3,
    level_start=2.5,
    p_start=1.2e5,
    T_start=320,
    massDynamics=Dynamics.SteadyState) "Starts without the trace substance" annotation (Placement(transformation(extent={{0,30},{20,50}})));
  TRANSFORM.Fluid.Machines.Pump_SimpleMassFlow pump(redeclare package Medium = Water, m_flow_nominal=5)
    annotation (Placement(transformation(extent={{-60,60},{-80,80}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1.5),
    energyDynamics=Dynamics.FixedInitial,
    p_start=1.4e5,
    T_start=320,
    C_start={5},
    Q_gen=5*4180*(volume.medium.T - 320) + 1.5*985*4180*30*w*cos(w*time)) "Warmed and cooled by about 30 K"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Water, R=2000)
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  // Given flows
  parameter SI.MassFlowRate m_flow_in[3]={1,3,0.2};
  parameter SI.MassFlowRate m_flow_out[3]={2,1,0.5};
  TRANSFORM.Fluid.Volumes.ExpansionTank tank[3](
    redeclare each package Medium = Air,
    each A=2,
    each V0=0.5,
    each level_start=1,
    each p_start=2e5,
    each T_start=300,
    each X_start={0.006,0.994},
    each C_start={10},
    mC_gen={{0.6},{0.6},{0}},
    each massDynamics=Dynamics.SteadyState) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inflow[3](
    redeclare each package Medium = Air,
    m_flow=m_flow_in,
    each T=300,
    each X={0.009,0.991},
    each C={4},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outflow[3](
    redeclare each package Medium = Air,
    m_flow=-m_flow_out,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-70},{40,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={volume.C[1],volume.mC[1],tank[1].C[1],tank[2].C[1],1000*tank[3].port_b.Xi_outflow[1],
        Air.temperature_phX(2e5, tank[3].port_b.h_outflow, tank[3].port_b.Xi_outflow)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(volume.port_b, resistance.port_a) annotation (Line(points={{-64,30},{-37,30}}, color={0,127,255}));
  connect(resistance.port_b, loopTank.port_a) annotation (Line(points={{-23,30},{3,30},{3,34}}, color={0,127,255}));
  connect(loopTank.port_b, pump.port_a) annotation (Line(points={{17,34},{30,34},{30,70},{-60,70}}, color={0,127,255}));
  connect(pump.port_b, volume.port_a) annotation (Line(points={{-80,70},{-90,70},{-90,30},{-76,30}}, color={0,127,255}));
  connect(inflow.ports[1], tank.port_a) annotation (Line(points={{-40,-60},{-7,-60},{-7,-56}}, color={0,127,255}));
  connect(tank.port_b, outflow.ports[1]) annotation (Line(points={{7,-56},{7,-60},{40,-60}}, color={0,127,255}));
  annotation (experiment(StopTime=4000, Interval=20, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of <code>ExpansionTank</code> with <code>massDynamics=SteadyState</code> when unequal flows enter and leave. The mass that such a tank takes up or adds has the content of the tank.</p>
<p>x[1], x[2]: concentration and amount of a trace substance in the volume of a closed loop of water that is warmed and cooled twice, with a period of 2000 s. The concentration stays uniform, and the amount comes back after each swing.
x[3]: concentration in a tank with 1 kg/s in and 2 kg/s out, a concentration of 4 in the inflow and a source of 0.6 per second. x[4]: the same with 3 kg/s in and 1 kg/s out.
x[5], x[6]: water (g/kg) and temperature of humid air that leaves a tank with 0.2 kg/s in and 0.5 kg/s out. The tank starts with less water than flows in, at the same temperature.</p>
<p>Status: validated (reference: density of water at the start by IAPWS-IF97, and a balance of the substances and the temperature of the inflow, by hand).</p>
</html>"));
end Tanks_SteadyUnequalFlows;
