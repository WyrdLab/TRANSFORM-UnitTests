within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_PumpingSystem
  "Pumping system for drinking water (TRANSFORM.Fluid.Examples.MSLFluid.PumpingSystem) with Pump_FourQuadrant and its check valve"
  import Machines = TRANSFORM.Fluid.Machines;
  import Utilities = TRANSFORM.Utilities;
  extends TRANSFORM.Icons.Example;
  replaceable package Medium =
      Modelica.Media.Water.StandardWaterOnePhase
    constrainedby Modelica.Media.Interfaces.PartialMedium;
  //replaceable package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater
  //  constrainedby Modelica.Media.Interfaces.PartialMedium;
  TRANSFORM.Fluid.BoundaryConditions.FixedBoundary source(
    nPorts=1,
    use_T=true,
    T=Modelica.Units.Conversions.from_degC(20),
    p=system.p_ambient,
    redeclare package Medium = Medium) annotation (Placement(
        transformation(extent={{-100,-80},{-80,-60}})));
  Modelica.Fluid.Pipes.StaticPipe pipe(
    allowFlowReversal=true,
    length=100,
    height_ab=50,
    diameter=0.3,
    redeclare package Medium = Medium)
    annotation (Placement(transformation(
        origin={-30,-51},
        extent={{-9,-10},{11,10}},
        rotation=90)));
  // TRANSFORM.Fluid.Examples.MSLFluid.PumpingSystem with Pump_FourQuadrant in place of Pump: the
  // same head-curve points, constant efficiency 0.8, speed input (N_input = PT1.y, rpm), energy
  // dynamics and start values, and checkValve = true as in the original. The rated point is the
  // curve's middle point (0.25 m3/s, 60 m at 1200 rpm): Pump_FourQuadrant's map is anchored there,
  // whereas Pump's m_flow_nominal and dp_nominal are only nominal values. The fluid volume is
  // Modelica.Fluid.Examples.PumpingSystem's 50 l: a pump turning against its closed check valve
  // takes shaft power (Pump's constant efficiency gives none at zero flow), and all of it heats the
  // fluid the pump holds. An on-off controller starts and stops the pump to keep the reservoir
  // level; at standby speed (0.001 rpm) the check valve holds the 50 m column, and the valve closes
  // and reopens at every stop and start.
  //   unitTests.x: the pump's discharge pressure, flow and shaft power, and the reservoir level.
  // Not checked: the series check valve TRANSFORM.Fluid.Valves.CheckValve in place of checkValve.
  Machines.Pump_FourQuadrant pumps(
    omega_nominal=Modelica.Units.Conversions.from_rpm(1200),
    m_flow_nominal=0.25*pumps.d_nominal,
    dp_nominal=60*pumps.d_nominal*Modelica.Constants.g_n,
    d_nominal=Medium.density_pTX(600000, system.T_start, Medium.X_default),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    redeclare package Medium = Medium,
    T_a_start=system.T_start,
    use_shaft=false,
    checkValve=true,
    controlType="RPM",
    use_curve=true,
    V_flow_curve={0,0.25,0.5},
    head_curve={100,60,0},
    eta_curve={0.8,0.8,0.8},
    V(displayUnit="l") = 0.05,
    N_input=PT1.y,
    m_flow_start=0,
    p_a_start=1e5,
    p_b_start=600000)
    annotation (Placement(transformation(extent={{-68,-80},{-48,-60}})));
  Modelica.Fluid.Vessels.OpenTank reservoir(
    T_start=Modelica.Units.Conversions.from_degC(20),
    use_portsData=true,
    crossArea=50,
    level_start=2.2,
    height=3,
    nPorts=3,
    portsData={Modelica.Fluid.Vessels.BaseClasses.VesselPortsData(
        diameter=0.3),
        Modelica.Fluid.Vessels.BaseClasses.VesselPortsData(diameter=0.3),
        Modelica.Fluid.Vessels.BaseClasses.VesselPortsData(diameter=0.01)},
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{-20,-16},{0,4}})));

  TRANSFORM.Fluid.Valves.ValveLinear userValve(
    allowFlowReversal=false,
    dp_nominal=200000,
    m_flow_nominal=400,
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{58,-38},{74,-22}})));
  TRANSFORM.Fluid.BoundaryConditions.FixedBoundary sink(
    p=system.p_ambient,
    T=system.T_ambient,
    nPorts=2,
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{100,-40},{80,-20}})));
  Modelica.Blocks.Sources.Step valveOpening(startTime=200, offset=1e-6)
    annotation (Placement(transformation(extent={{56,0},{76,20}})));
  Modelica.Blocks.Sources.Constant RelativePressureSetPoint(k=2e4)
    annotation (Placement(transformation(extent={{-100,60},{-80,80}})));
  Modelica.Blocks.Logical.OnOffController controller(bandwidth=4000,
      pre_y_start=false)
                        annotation (Placement(transformation(extent={{-40,60},{
            -20,80}})));
  Modelica.Blocks.Logical.TriggeredTrapezoid PumpRPMGenerator(
    rising=3,
    falling=3,
    amplitude=1200,
    offset=0.001) annotation (Placement(transformation(extent={{0,60},{20,80}})));
  TRANSFORM.Fluid.Sensors.RelativePressure reservoirPressure(redeclare package Medium =
               Medium)
    annotation (Placement(transformation(extent={{10,-12},{30,-32}})));
  Modelica.Blocks.Continuous.FirstOrder PT1(
    T=2,
    initType=Modelica.Blocks.Types.Init.InitialState,
    y_start=0)
    annotation (Placement(transformation(extent={{40,60},{60,80}})));
  inner Modelica.Fluid.System system(energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
                                   annotation (Placement(transformation(extent=
            {{60,-96},{80,-76}})));
  Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    printResult=false,
    x={pumps.port_b.p, pumps.m_flow, pumps.W, reservoir.level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(userValve.port_b, sink.ports[1])     annotation (Line(points={{74,-30},
          {77,-30},{77,-28},{80,-28}},
                    color={0,127,255}));
  connect(source.ports[1], pumps.port_a) annotation (Line(points={{-80,-70},{
          -74,-70},{-68,-70}},               color={0,127,255}));
  connect(valveOpening.y, userValve.opening) annotation (Line(points={{77,10},{
          98,10},{98,-12},{66,-12},{66,-23.6}}, color={0,0,127}));
  connect(RelativePressureSetPoint.y, controller.reference)
                                                    annotation (Line(points={{
          -79,70},{-60,70},{-60,76},{-42,76}}, color={0,0,127}));
  connect(controller.y, PumpRPMGenerator.u)
    annotation (Line(points={{-19,70},{-2,70}}, color={255,0,255}));
  connect(reservoirPressure.p_rel, controller.u) annotation (Line(points={{20,
          -25.6},{20,50},{-52,50},{-52,64},{-42,64}},
                                                    color={0,0,127}));
  connect(reservoirPressure.port_b, sink.ports[2])    annotation (Line(
      points={{30,-22},{44,-22},{44,-48},{80,-48},{80,-32}},
      color={0,127,255},
      pattern=LinePattern.Dot));
  connect(PumpRPMGenerator.y, PT1.u)
    annotation (Line(points={{21,70},{38,70}}, color={0,0,127}));
  connect(pipe.port_a, pumps.port_b)         annotation (Line(points={{-30,-60},
          {-30,-70},{-48,-70}},                color={0,127,255}));
  connect(reservoir.ports[1], pipe.port_b) annotation (Line(
      points={{-12.6667,-16},{-12.6667,-30},{-30,-30},{-30,-40}},
      color={0,127,255}));
  connect(reservoir.ports[3], reservoirPressure.port_a) annotation (Line(
      points={{-7.33333,-16},{-7,-16},{-7,-22},{10,-22}},
      color={0,127,255},
      pattern=LinePattern.Dot));
  connect(reservoir.ports[2], userValve.port_a) annotation (Line(
      points={{-10,-16},{-10,-30},{58,-30}},
      color={0,127,255}));
  annotation (
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with
<code>checkValve</code> in <code>TRANSFORM.Fluid.Examples.MSLFluid.PumpingSystem</code>, in place of
<code>Pump</code>: the check valve holds the column while the pump is on standby. The pump is rated
at its curve's middle point (0.25 m3/s, 60 m), and its fluid volume is that of
<code>Modelica.Fluid.Examples.PumpingSystem</code> (50 l).</p>
<p>
Water is pumped from a source by a pump (fitted with check valves), through a pipe whose outlet is 50 m higher than the source, into a reservoir. The users are represented by an equivalent valve, connected to the reservoir.
</p>
<p>
The water controller is a simple on-off controller, regulating on the gauge pressure measured at the base of the tower; the output of the controller is the rotational speed of the pump, which is represented by the output of a first-order system. A small but nonzero rotational speed is used to represent the standby state of the pumps, in order to avoid singularities in the flow characteristic.
</p>
<p>
Simulate for 2000 s. When the valve is opened at time t=200, the pump starts turning on and off to keep the reservoir level around 2 meters, which roughly corresponds to a gauge pressure of 200 mbar.
</p>
<p>
If using Dymola, turn off \"Equidistant time grid\" to avoid numerical errors.
</p>

<img src=\"modelica://Modelica/Resources/Images/Fluid/Examples/PumpingSystem.png\" border=\"1\"
     alt=\"PumpingSystem.png\">
</html>", revisions="<html>
<ul>
<li><i>Jan 2009</i>
    by R&uuml;diger Franke:<br>
       Reduce diameters of pipe and reservoir ports; use separate port for measurement of reservoirPressure, avoiding disturbances due to pressure losses.</li>
<li><i>1 Oct 2007</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Parameters updated.</li>
<li><i>2 Nov 2005</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Created.</li>
</ul>
</html>"),
    experiment(
      StopTime=2000,
      Interval=0.4,
      Tolerance=1e-006));
end Pump_FourQuadrant_PumpingSystem;
