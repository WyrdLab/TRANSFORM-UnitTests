within TRANSFORMTest.Fluid.Pipes;
model TransportDelay_Reversal "Transport delay in a pipe whose flow turns around four times"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater (extraPropertiesNames={"tracer"});
  parameter SI.Time T=80 "Period of the flow";
  parameter SI.MassFlowRate m_flow_max=8 "Largest mass flow rate; 102 kg move before the first reversal and 204 kg between two, the pipe holds 139 kg";
  TRANSFORM.Fluid.Pipes.TransportDelayPipe pipe(redeclare package Medium = Medium, crossArea=0.02, length=7)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h left(redeclare package Medium = Medium, use_m_flow_in=true, use_h_in=true, use_C_in=true, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph right(redeclare package Medium = Medium, p=1e5, use_h_in=true, use_C_in=true, nPorts=1)
    annotation (Placement(transformation(extent={{50,-10},{30,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe.port_a.h_outflow,pipe.port_b.h_outflow,pipe.port_a.C_outflow[1],pipe.port_b.C_outflow[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  left.m_flow_in = m_flow_max*cos(2*Modelica.Constants.pi*time/T);
  left.h_in = 1e5 + 400*time;
  right.h_in = 2.4e5 - 700*time;
  left.C_in = {2 + time/100};
  right.C_in = {5};
  connect(left.ports[1], pipe.port_a) annotation (Line(points={{-30,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, right.ports[1]) annotation (Line(points={{10,0},{30,0}}, color={0,127,255}));
  annotation (experiment(StopTime=170, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TransportDelayPipe</code>. The flow turns at 20, 60, 100 and 140 s, the first time before the pipe is flushed, so what leaves is in turn
water that was in the pipe at the start, water that has turned around on its way and water that has passed through. The enthalpy at both ends and the trace
substance at the left end change with time.</p>
<p>x[1], x[2]: specific enthalpy that leaves or would leave at each port. x[3], x[4]: the same for the trace substance.</p>
<p>Status: validated (reference: positions of 4000 water particles followed outside Modelica).</p>
</html>"));
end TransportDelay_Reversal;
