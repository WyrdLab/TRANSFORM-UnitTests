within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_RatedPoint
  "Pump_FourQuadrant at its rated point, a speed step 100 -> 60 %, and each controlType set point"
  extends TRANSFORM.Icons.Example;
  // Five Pump_FourQuadrant without a shaft (use_shaft = false), rated point only (reference set
  // Radial), constant-density water, so that the density is d_nominal exactly. Each sits between
  // two boundaries at p_in with a quadratic loss dp = K*m_flow*|m_flow| (no static head), sized so
  // that the rated flow needs the rated pressure rise. The loss curve passes through the origin,
  // so at any speed the pump runs at the point similar to the rated one: flow ~ speed,
  // head ~ speed^2, shaft power ~ speed^3 (affinity laws).
  //   pR (controlType RPM, set point from inputSignal): rated speed, then 60 % from t_step.
  //   pM (m_flow, from inputSignal): rated flow, then 60 % from t_step; the speed is solved.
  //   pB (pressure_b, p_input bound to a step): rated discharge pressure, then the one that gives
  //     60 % flow (rise 0.36*dp_nominal) from t_step; the speed is solved.
  //   pA (pressure_a, held): the loss sits upstream of the pump, between a suction tank and the
  //     discharge boundary both dp_nominal above p_in; the suction pressure is held at p_in, so
  //     the loss and the pump each take dp_nominal at the rated flow.
  //   pD (dp, held): pressure rise held at dp_nominal.
  // Before t_step every pump is at its rated point (flow m_flow_nominal, head head_nominal, speed
  // omega_nominal); after it pR, pM and pB are at 60 % speed and flow, 36 % head and 21.6 % shaft
  // power.
  //   unitTests.x: pR's flow, head and shaft power; the speeds solved by pM and pB.
  // Not checked: use_port with k_inputSignal other than 1, set points the map cannot meet.
  model QuadraticLoss "Loss dp = K*m_flow*|m_flow|, no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real K(unit="1/(kg.m)") "Loss coefficient";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow = port_a.m_flow;
  equation
    port_a.m_flow + port_b.m_flow = 0;
    port_a.p - port_b.p = K*m_flow*abs(m_flow);
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end QuadraticLoss;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 2e5 "Pressure of the boundaries";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 3e5 "Rated pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Rated speed";
  parameter Real r = 0.6 "Speed after the step, over rated";
  parameter SI.Time t_step = 5 "Time of the set-point steps";
  final parameter Real K(unit="1/(kg.m)") = dp_nominal/m_flow_nominal^2
    "Loss coefficient: the rated flow needs the rated rise";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pR(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="RPM", use_port=true) "Speed set point";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pM(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="m_flow", use_port=true) "Flow set point";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pB(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="pressure_b", p_input=pB_set.y)
    "Discharge-pressure set point";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pA(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="pressure_a", p_input=p_in) "Suction-pressure set point";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pD(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="dp", dp_input=dp_nominal) "Pressure-rise set point";
  Modelica.Blocks.Sources.Step N_set(height=(r - 1)*N_nominal, offset=N_nominal,
    startTime=t_step) "Speed of pR, rpm";
  Modelica.Blocks.Sources.Step m_flow_set(height=(r - 1)*m_flow_nominal, offset=m_flow_nominal,
    startTime=t_step) "Flow of pM";
  Modelica.Blocks.Sources.Step pB_set(height=(r^2 - 1)*dp_nominal, offset=p_in + dp_nominal,
    startTime=t_step) "Discharge pressure of pB";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletA(redeclare package Medium = Medium,
    p=p_in + dp_nominal, T=T, nPorts=1) "Suction tank of pA, upstream of lossA";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outletA(redeclare package Medium = Medium,
    p=p_in + dp_nominal, T=T, nPorts=1) "Discharge of pA";
  QuadraticLoss lossR(redeclare package Medium = Medium, K=K);
  QuadraticLoss lossM(redeclare package Medium = Medium, K=K);
  QuadraticLoss lossB(redeclare package Medium = Medium, K=K);
  QuadraticLoss lossA(redeclare package Medium = Medium, K=K) "Upstream of pA";
  QuadraticLoss lossD(redeclare package Medium = Medium, K=K);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={pR.m_flow, pR.head, pR.W,
    pM.omega, pB.omega})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pR.port_a);
  connect(pR.port_b, lossR.port_a);
  connect(lossR.port_b, outlet.ports[1]);
  connect(inlet.ports[2], pM.port_a);
  connect(pM.port_b, lossM.port_a);
  connect(lossM.port_b, outlet.ports[2]);
  connect(inlet.ports[3], pB.port_a);
  connect(pB.port_b, lossB.port_a);
  connect(lossB.port_b, outlet.ports[3]);
  connect(inletA.ports[1], lossA.port_a);
  connect(lossA.port_b, pA.port_a);
  connect(pA.port_b, outletA.ports[1]);
  connect(inlet.ports[4], pD.port_a);
  connect(pD.port_b, lossD.port_a);
  connect(lossD.port_b, outlet.ports[4]);
  connect(N_set.y, pR.inputSignal);
  connect(m_flow_set.y, pM.inputSignal);
  annotation (experiment(StopTime=10, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> at its rated point,
after a speed step to 60 % (affinity laws), and with each <code>controlType</code> set point.</p>
</html>"));
end Pump_FourQuadrant_RatedPoint;
