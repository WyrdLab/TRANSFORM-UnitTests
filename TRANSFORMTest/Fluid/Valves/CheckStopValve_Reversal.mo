within TRANSFORMTest.Fluid.Valves;
model CheckStopValve_Reversal
  "CheckValve and StopValve with the flow reversing: in series with a square-law loss, and feeding a junction"
  extends TRANSFORM.Icons.Example;
  // The pressure at port_b is a sine through the pressure at port_a, so the flow reverses each
  // half period. With checkValve = false and stopValve = false the valves must let it reverse,
  // and say so (allowFlowReversal = true); with checkValve = true the reversed flow is blocked.
  // In the junction paths, two sources at 300 K and 320 K meet the open valve's port_a; while the
  // flow is reversed the only fluid entering that junction comes back through the valve at 350 K.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.PressureDifference dp_nominal=1e4 "Nominal pressure drop of every series loss";
  parameter SI.MassFlowRate m_flow_nominal=1 "Nominal mass flow rate of every series loss";
  parameter TRANSFORM.Units.HydraulicResistance R=1e4 "Resistance of the open check valves";
  inner TRANSFORM.Fluid.SystemTF systemTF;
  Modelica.Blocks.Sources.Sine p_b(f=1, amplitude=1e5, offset=2e5) "Pressure at the far end of every path";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source(
    redeclare package Medium = Medium, p=2e5, T=298.15, nPorts=3);
  TRANSFORM.Fluid.Valves.CheckValve open(redeclare package Medium = Medium, checkValve=false, R=R)
    "Check function off: a linear resistance both ways";
  TRANSFORM.Fluid.Valves.CheckValve check(redeclare package Medium = Medium, checkValve=true, R=R)
    "Check function on: no reverse flow";
  TRANSFORM.Fluid.Valves.StopValve stop(redeclare package Medium = Medium, stopValve=false)
    "Open: no resistance";
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss_open(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss_check(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss_stop(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium, use_p_in=true, T=298.15, nPorts=3);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold(
    redeclare package Medium = Medium, p=2e5, T=300, nPorts=2) "Cold side of both junctions";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT warm(
    redeclare package Medium = Medium, p=2e5, T=320, nPorts=2) "Warm side of both junctions";
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss cold_stop(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss warm_stop(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss cold_open(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss warm_open(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.Valves.StopValve stop_junction(redeclare package Medium = Medium, stopValve=false);
  TRANSFORM.Fluid.Valves.CheckValve open_junction(redeclare package Medium = Medium, checkValve=false, R=R);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss_stop_junction(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss_open_junction(
    redeclare package Medium = Medium, from_dp=false, dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot(
    redeclare package Medium = Medium, use_p_in=true, T=350, nPorts=2) "Far end of the junction paths";
  TRANSFORM.Fluid.Sensors.Temperature T_stop_junction(redeclare package Medium = Medium)
    "Temperature where the stop valve's port_a meets the two sources";
  TRANSFORM.Fluid.Sensors.Temperature T_open_junction(redeclare package Medium = Medium)
    "Temperature where the open check valve's port_a meets the two sources";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={open.port_a.m_flow,
        check.port_a.m_flow, stop.port_a.m_flow, T_stop_junction.T, T_open_junction.T});
equation
  assert(open.allowFlowReversal and stop.allowFlowReversal and open_junction.allowFlowReversal
     and stop_junction.allowFlowReversal,
    "A valve that lets the flow reverse declares allowFlowReversal = false");
  connect(source.ports[1], open.port_a);
  connect(open.port_b, loss_open.port_a);
  connect(loss_open.port_b, sink.ports[1]);
  connect(source.ports[2], check.port_a);
  connect(check.port_b, loss_check.port_a);
  connect(loss_check.port_b, sink.ports[2]);
  connect(source.ports[3], stop.port_a);
  connect(stop.port_b, loss_stop.port_a);
  connect(loss_stop.port_b, sink.ports[3]);
  connect(p_b.y, sink.p_in);
  connect(cold.ports[1], cold_stop.port_a);
  connect(warm.ports[1], warm_stop.port_a);
  connect(cold_stop.port_b, stop_junction.port_a);
  connect(warm_stop.port_b, stop_junction.port_a);
  connect(T_stop_junction.port, stop_junction.port_a);
  connect(stop_junction.port_b, loss_stop_junction.port_a);
  connect(loss_stop_junction.port_b, hot.ports[1]);
  connect(cold.ports[2], cold_open.port_a);
  connect(warm.ports[2], warm_open.port_a);
  connect(cold_open.port_b, open_junction.port_a);
  connect(warm_open.port_b, open_junction.port_a);
  connect(T_open_junction.port, open_junction.port_a);
  connect(open_junction.port_b, loss_open_junction.port_a);
  connect(loss_open_junction.port_b, hot.ports[2]);
  connect(p_b.y, hot.p_in);
  annotation (experiment(StopTime=1, Interval=0.0025, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of <code>CheckValve</code> and <code>StopValve</code> with the flow reversing. Each valve sits in series with a <code>NominalLoss</code>, so the flow is found by iteration. At t = 0.25 s the far end is 1 bar above the source and the flow is reversed; at t = 0.75 s it is 1 bar below. unitTests.x[1] is the flow through the open check valve, x[2] through the check valve with its check function on, x[3] through the open stop valve. x[4] and x[5] are the temperatures where two sources (300 K and 320 K) meet the port_a of an open stop valve and an open check valve whose far end is at 350 K. The run stops at once if an open valve declares <code>allowFlowReversal = false</code>.</p>
<p>Status: validated (reference: the flow at a pressure difference of 1 bar, by hand: R*m_flow + dp_nominal*m_flow*|m_flow|/m_flow_nominal^2 = dp for the check valve, giving 2.70156 kg/s, and dp_nominal*(m_flow/m_flow_nominal)^2 = dp for the stop valve, giving 3.16228 kg/s; at a junction, the mixing rule of the fluid ports: while the flow is reversed the only fluid entering it is the 350 K fluid from the valve, and with the flow forward the two equal flows at 300 K and 320 K mix to 310 K).</p>
</html>"));
end CheckStopValve_Reversal;
