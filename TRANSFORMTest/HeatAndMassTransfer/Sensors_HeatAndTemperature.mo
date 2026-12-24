within TRANSFORMTest.HeatAndMassTransfer;
model Sensors_HeatAndTemperature "Heat flow through a resistance that turns, seen by sensors"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature side_a(use_port=true, T_ext=320 + 100*time/t_end) "Colder, then warmer than side_b";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature side_b(T=350);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature third(T=370);
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance resistance(R_val=0.05);
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance link(R_val=2) "Heat that reaches side_a without passing the sensor";
  TRANSFORM.HeatAndMassTransfer.Sensors.HeatFlowRate heatFlowRate;
  TRANSFORM.HeatAndMassTransfer.Sensors.RelativeTemperature relativeTemperature "side_a above third";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={heatFlowRate.Q_flow,relativeTemperature.T_rel,side_a.port.Q_flow,side_b.port.Q_flow,max(relativeTemperature.T_rel, 0)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(side_a.port, heatFlowRate.port_a);
  connect(heatFlowRate.port_b, resistance.port_a);
  connect(resistance.port_b, side_b.port);
  connect(side_a.port, link.port_a);
  connect(link.port_b, third.port);
  connect(side_a.port, relativeTemperature.port_a);
  connect(third.port, relativeTemperature.port_b);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the sensors <code>HeatFlowRate</code> and <code>RelativeTemperature</code> of <code>TRANSFORM.HeatAndMassTransfer.Sensors</code>, and with
them for their base classes. One side warms from 320 to 420 K, the other stays at 350 K.</p>
<p>x[1]: heat flow through the sensor, which turns. x[2]: temperature difference to a third body, first negative, then positive. x[3], x[4]: heat flows into the two
sides, which the sensors must not change. x[5]: positive part of the difference. Dymola and OpenModelica give these values also when the signal is declared with a lower limit of zero, as it was before: the test holds the sign,
it does not prove that correction.</p>
<p>Status: validated (reference: temperature difference over resistance, by hand).</p>
</html>"));
end Sensors_HeatAndTemperature;
