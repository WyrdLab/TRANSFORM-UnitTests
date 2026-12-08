within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_CheckValve
  "Pump_FourQuadrant with checkValve: the valve closes and reopens as the outlet pressure rises past the shut-off head and as the speed falls to standby"
  extends TRANSFORM.Icons.Example;
  // Two Pump_FourQuadrant with checkValve = true, without a shaft (use_shaft = false, controlType
  // RPM), no fluid volume, constant-density water, a user curve with efficiency data from zero flow
  // (head 2, 1, 0 and efficiency 0.8 at 0, 1 and 1.5 times the rated flow, joined to the reference
  // set Radial): the head at zero flow is 2*alpha^2 times rated. Each pump delivers through a linear
  // resistance R = 0.5*dp_nominal/m_flow_nominal into a tank 0.5*dp_nominal above its suction
  // tank, so both start at the rated point.
  //   pA (rated speed): the discharge tank pressure rises over 10 s to 2.5*dp_nominal above the
  //     suction tank, past the shut-off head (2*dp_nominal), stays there 5 s and falls back. The
  //     valve closes at 2*dp_nominal, holds zero flow while the valve takes the difference
  //     (s_cv = 2 - dp/dp_nominal, down to -0.5), and reopens on the way back.
  //   pB (fixed tank): the speed ramps over 10 s from rated to standby (0.1 % of rated), stays
  //     there 5 s and ramps back. The shut-off head falls below the tank's 0.5*dp_nominal at half
  //     the rated speed: there the valve closes (without it the tank would drive the flow back
  //     through the slowed pump) and it reopens there on the way back.
  //   unitTests.x: the flow, the pressure rise, s_cv and the shaft power of pA; the flow and
  //   s_cv of pB.
  // Not checked: checkValve with a shaft or a fluid volume, nParallel above 1.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 5e5 "Pressure of the suction tanks";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 3e5 "Rated pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Rated speed";
  parameter Real N_standby = 1e-3 "Standby speed of pB, over rated";
  final parameter SI.Density d_nominal = Medium.density_pTX(p_in, T, Medium.X_default)
    "Density";
  final parameter SI.VolumeFlowRate V_flow_nominal = m_flow_nominal/d_nominal "Rated volume flow";
  final parameter TRANSFORM.Units.HydraulicResistance R = 0.5*dp_nominal/m_flow_nominal
    "Resistance: with the tank 0.5*dp_nominal above the suction, the rated flow needs the rated rise";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pA(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="RPM", checkValve=true, use_curve=true,
    V_flow_curve=V_flow_nominal*{0, 1, 1.5}, head_curve=dp_nominal/(d_nominal*
    Modelica.Constants.g_n)*{2, 1, 0}, eta_curve=fill(0.8, 3))
    "Rated speed, discharge pressure ramped past the shut-off head and back";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pB(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), p_a_start=p_in, T_a_start=T,
    use_shaft=false, controlType="RPM", N_input=N_set.y, checkValve=true, use_curve=true,
    V_flow_curve=V_flow_nominal*{0, 1, 1.5}, head_curve=dp_nominal/(d_nominal*
    Modelica.Constants.g_n)*{2, 1, 0}, eta_curve=fill(0.8, 3))
    "Speed ramped to standby and back against a fixed tank";
  Modelica.Blocks.Sources.TimeTable p_set(table=[0, 0.5; 2, 0.5; 12, 2.5; 17, 2.5; 27, 0.5; 30,
    0.5]) "Discharge tank of pA above its suction tank, over dp_nominal";
  Modelica.Blocks.Sources.TimeTable N_set(table=[0, N_nominal; 2, N_nominal; 12, N_standby*
    N_nominal; 17, N_standby*N_nominal; 27, N_nominal; 30, N_nominal]) "Speed of pB, rpm";
  Modelica.Blocks.Math.Add pA_out(k1=dp_nominal, k2=1) "Pressure of pA's discharge tank";
  Modelica.Blocks.Sources.Constant p_in_set(k=p_in) "Suction pressure";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletA(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Suction tank of pA";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outletA(redeclare package Medium = Medium,
    use_p_in=true, T=T, nPorts=1) "Discharge tank of pA, pressure ramped";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletB(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1) "Suction tank of pB";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outletB(redeclare package Medium = Medium,
    p=p_in + 0.5*dp_nominal, T=T, nPorts=1) "Discharge tank of pB";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resA(redeclare package Medium =
        Medium, R=R) "Downstream of pA";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resB(redeclare package Medium =
        Medium, R=R) "Downstream of pB";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={pA.m_flow, pA.dp, pA.s_cv, pA.W,
    pB.m_flow, pB.s_cv})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inletA.ports[1], pA.port_a);
  connect(pA.port_b, resA.port_a);
  connect(resA.port_b, outletA.ports[1]);
  connect(p_set.y, pA_out.u1);
  connect(p_in_set.y, pA_out.u2);
  connect(pA_out.y, outletA.p_in);
  connect(inletB.ports[1], pB.port_a);
  connect(pB.port_b, resB.port_a);
  connect(resB.port_b, outletB.ports[1]);
  annotation (experiment(StopTime=30, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with
<code>checkValve</code>: the valve closes and reopens as the outlet pressure passes the shut-off head
at rated speed, and as the speed falls to standby and returns against a fixed outlet pressure.</p>
</html>"));
end Pump_FourQuadrant_CheckValve;
