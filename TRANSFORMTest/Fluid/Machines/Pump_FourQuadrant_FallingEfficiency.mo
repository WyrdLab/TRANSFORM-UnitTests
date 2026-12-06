within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_FallingEfficiency
  "Pump_FourQuadrant with a high pressure rise and an efficiency curve with a peak, flow swept past the curve's last point"
  extends TRANSFORM.Icons.Example;
  // One Pump_FourQuadrant at rated speed (use_shaft = false, controlType RPM, the default set
  // point), a feed pump with a high pressure rise (100 bar) in compressible water (IF97), so the
  // density at the discharge pressure is about 0.5 % above the suction's. User curve with
  // efficiency data at 0, 0.5, 1 and 1.5 times the rated flow: head 1.3, 1.2, 1, 0.6 times
  // head_nominal and efficiency 0.3, 0.75, 0.8, 0.6. The efficiency has its peak at the
  // rated flow; at 0.5 times the rated flow the mean of the two secants (0.9 and 0.1) is five
  // times the secant of the segment after it (0.1), so the shape-preserving slopes
  // (Fritsch-Carlson) are limited there and the efficiency stays at or below 0.8 between 0.5 and
  // 1 times the rated flow. A mass flow source draws the flow through the pump, ramped from 0.2
  // to 1.9 times the rated flow: the shut-off band of the efficiency data (below 0.5), the curve,
  // and the join beyond its last point (1.5 to 1.9, last head above 0).
  //   unitTests.x: the head, the shaft power and the reported efficiency eta_is.
  // Not checked: speeds other than rated, shaft-power curves.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p_in, T_start=T);
  parameter SI.Pressure p_in = 5e6 "Suction pressure";
  parameter SI.Temperature T = 300 "Water temperature";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Rated flow";
  parameter SI.PressureDifference dp_nominal = 1e7 "Rated pressure rise";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 3000 "Rated speed";
  final parameter SI.Density d_nominal = Medium.density_phX(p_in + dp_nominal,
    Medium.specificEnthalpy_pTX(p_in, T, Medium.X_default), Medium.X_default)
    "Rated density: suction enthalpy at the rated discharge pressure (the pump's default)";
  final parameter SI.VolumeFlowRate V_flow_nominal = m_flow_nominal/d_nominal
    "Rated volume flow";
  final parameter SI.Height head_nominal = dp_nominal/(d_nominal*Modelica.Constants.g_n)
    "Rated head";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=1);
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal), d_nominal=d_nominal,
    p_a_start=p_in, T_a_start=T, use_shaft=false, controlType="RPM", use_curve=true,
    V_flow_curve=V_flow_nominal*{0, 0.5, 1, 1.5},
    head_curve=head_nominal*{1.3, 1.2, 1, 0.6}, eta_curve={0.3, 0.75, 0.8, 0.6})
    "Efficiency curve with its peak at the rated flow";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sink(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1) "Draws the flow through the pump";
  Modelica.Blocks.Sources.Ramp m_flow_set(height=1.7*m_flow_nominal,
    offset=0.2*m_flow_nominal, duration=10, startTime=0) "Pump flow: 0.2 to 1.9 times rated";
  Modelica.Blocks.Math.Gain neg(k=-1) "Flow into the sink";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pump.head, pump.W,
    pump.eta_is})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], pump.port_a);
  connect(pump.port_b, sink.ports[1]);
  connect(m_flow_set.y, neg.u);
  connect(neg.y, sink.m_flow_in);
  annotation (experiment(StopTime=10, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> with a high pressure
rise in compressible water and an efficiency curve with a peak, at rated speed from the shut-off
band past the curve's last point: head, shaft power and the reported efficiency.</p>
</html>"));
end Pump_FourQuadrant_FallingEfficiency;
