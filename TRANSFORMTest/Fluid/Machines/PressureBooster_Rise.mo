within TRANSFORMTest.Fluid.Machines;
model PressureBooster_Rise
  "Pump_PressureBooster sets the pressure rise with use_dp = true and the outlet pressure without"
  extends TRANSFORM.Icons.Example;
  // Each pump feeds a resistance R, so its flow follows by hand from the pressures:
  //   x[1]: rise p_nominal = 0.6 bar, inlet pressure 1 to 2 bar, sink 1 bar: (p_in + 0.6e5 - 1e5)/R = 0.6 to 1.6 kg/s.
  //   x[2]: rise from the input, 0.8 to -0.6 bar, inlet and sink at 1 bar: in_p/R = 0.8 to -0.6 kg/s, so the flow reverses.
  //   x[3]: rise from the input, half of the one of x[2], in a closed loop with a volume: 0.4 to -0.3 kg/s.
  //   x[4]: use_dp = false, outlet pressure from the input, 2.3 to 0.9 bar, inlet 1 to 2 bar, sink 1 bar:
  //         (in_p - 1e5)/R = 1.3 to -0.1 kg/s, whatever the inlet pressure.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter Real R(unit="1/(m.s)") = 1e5 "Resistance";
  parameter SI.Temperature T = 300 "Temperature";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source(redeclare package Medium = Medium,
    use_p_in=true, T=T, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT level(redeclare package Medium = Medium,
    p=1e5, T=T, nPorts=4) "Sink of all pumps and inlet of rise_input";
  Modelica.Blocks.Sources.Ramp p_in(offset=1e5, height=1e5, startTime=2, duration=4) "Inlet pressure";
  Modelica.Blocks.Sources.Ramp rise(offset=0.8e5, height=-1.4e5, startTime=1, duration=8) "Pressure rise";
  Modelica.Blocks.Math.Gain halfRise(k=0.5) "Pressure rise in the closed loop";
  Modelica.Blocks.Math.Add outlet "Outlet pressure of outlet_input";
  Modelica.Blocks.Sources.Constant offset(k=1.5e5);
  TRANSFORM.Fluid.Machines.Pump_PressureBooster rise_parameter(redeclare package Medium = Medium,
    use_dp=true, p_nominal=0.6e5);
  TRANSFORM.Fluid.Machines.Pump_PressureBooster rise_input(redeclare package Medium = Medium,
    use_dp=true, use_input=true);
  TRANSFORM.Fluid.Machines.Pump_PressureBooster rise_loop(redeclare package Medium = Medium,
    use_dp=true, use_input=true);
  TRANSFORM.Fluid.Machines.Pump_PressureBooster outlet_input(redeclare package Medium = Medium,
    use_input=true);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance[4](
    redeclare package Medium = Medium, each R=R);
  TRANSFORM.Fluid.Volumes.MixingVolume volume(redeclare package Medium = Medium, p_start=3e5,
    T_start=T, nPorts_a=1, nPorts_b=1,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x=resistance.m_flow)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_in.y, source.p_in);
  connect(rise.y, rise_input.in_p);
  connect(rise.y, halfRise.u);
  connect(halfRise.y, rise_loop.in_p);
  connect(offset.y, outlet.u1);
  connect(rise.y, outlet.u2);
  connect(outlet.y, outlet_input.in_p);
  connect(source.ports[1], rise_parameter.port_a);
  connect(source.ports[2], outlet_input.port_a);
  connect(level.ports[1], rise_input.port_a);
  connect(volume.port_b[1], rise_loop.port_a);
  connect(rise_parameter.port_b, resistance[1].port_a);
  connect(rise_input.port_b, resistance[2].port_a);
  connect(rise_loop.port_b, resistance[3].port_a);
  connect(outlet_input.port_b, resistance[4].port_a);
  connect(resistance[1].port_b, level.ports[2]);
  connect(resistance[2].port_b, level.ports[3]);
  connect(resistance[3].port_b, volume.port_a[1]);
  connect(resistance[4].port_b, level.ports[4]);
  annotation (experiment(StopTime=10, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>Pump_PressureBooster</code> with a set pressure rise, from a parameter, from an input and in a closed loop, and with a set outlet pressure.</p>
</html>"));
end PressureBooster_Rise;
