within TRANSFORMTest.Fluid.Machines;
model Pump_ClosedCheckValve_Inlet "The water in front of a closed check valve comes from the suction side only"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Pressure p_in=2e5 "Pressure of the supply";
  parameter SI.PressureDifference dp_nominal=1e5 "Design pressure rise";
  SI.Temperature T_in=300 + 20*time "Temperature of the supply";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT supply(redeclare package Medium = Medium, p=p_in, use_T_in=true, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot(redeclare package Medium = Medium, use_p_in=true, T=350, nPorts=2);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance suction[2](redeclare package Medium = Medium, each R=1e3);
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(
    redeclare package Medium = Medium,
    controlType="RPM",
    N_nominal=1500,
    N_input=1200,
    m_flow_nominal=5,
    m_flow_start=6,
    dp_nominal=dp_nominal,
    p_a_start=p_in,
    p_b_start=p_in + dp_nominal,
    T_a_start=300,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve (checkValve=true))
    "Closes at 1.28 times the design pressure rise";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pumpFQ(
    redeclare package Medium = Medium,
    m_flow_nominal=5,
    m_flow_start=6,
    dp_nominal=dp_nominal,
    omega_nominal=1500*Modelica.Constants.pi/30,
    use_shaft=false,
    checkValve=true,
    allowFlowReversal=false,
    p_a_start=p_in,
    p_b_start=p_in + dp_nominal,
    T_a_start=300) "Same duty at full speed, flow only from port_a to port_b";
  TRANSFORM.Fluid.Sensors.Temperature sensor(redeclare package Medium = Medium) "Between the resistance and pump";
  TRANSFORM.Fluid.Sensors.Temperature sensorFQ(redeclare package Medium = Medium) "Between the resistance and pumpFQ";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={sensor.T,sensorFQ.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  supply.T_in = T_in;
  hot.p_in = p_in + dp_nominal*(1 + 2*time);
  connect(supply.ports, suction.port_a);
  connect(suction[1].port_b, pump.port_a);
  connect(suction[2].port_b, pumpFQ.port_a);
  connect(pump.port_b, hot.ports[1]);
  connect(pumpFQ.port_b, hot.ports[2]);
  connect(sensor.port, pump.port_a);
  connect(sensorFQ.port, pumpFQ.port_a);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the flow limits of the ports of <code>BaseClasses.PartialPump_Simple</code>, through <code>Pump_Controlled</code> with
<code>checkValve = true</code> and <code>Pump_FourQuadrant</code> with <code>allowFlowReversal = false</code>. The back pressure rises until the valves close; the
water behind them has 350 K. No water can come back through the pump, so the water in front of it has the temperature of the supply, which rises from
300 to 320 K.</p>
<p>x[1], x[2]: temperature at the inlets of the two pumps.</p>
<p>Status: validated (reference: temperature of the supply).</p>
</html>"));
end Pump_ClosedCheckValve_Inlet;
