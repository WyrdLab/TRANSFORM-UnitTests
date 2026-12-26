within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model VariableArea_EmptyZone "VariableArea with zones that are empty for a while: their heat still reaches the wall"
  extends TRANSFORM.Icons.Example;
  parameter SI.Area A_fixed[3]={0.5,0.3,0.2} "Areas of the wall";
  parameter SI.Temperature T_wall[3]={300,320,350} "Temperatures behind the wall";
  // The level is at the bottom until 10 s and at the top from 90 s
  SI.Area A_1=max(0, min(1, (time - 10)/80)) "Area of the first zone";
  SI.Area A_mid=max(0, 0.1 - 0.002*time) "Area of the middle zone, empty from 50 s";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Interfaces.VariableArea level(
    nVar=2, nFixed=3, surfaceAreas_Var={A_1,1 - A_1}, surfaceAreas_Fixed=A_fixed);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Interfaces.VariableArea layer(
    nVar=3, nFixed=3, surfaceAreas_Var={0.7,A_mid,0.3 - A_mid}, surfaceAreas_Fixed=A_fixed) "Three zones, border on the second wall area";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat[2](Q_flow={400,150});
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat3[3](Q_flow={200,90,60});
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection wall[3](surfaceArea=A_fixed, each alpha=25);
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection wall3[3](surfaceArea=A_fixed, each alpha=25);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold[3](T=T_wall);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold3[3](T=T_wall);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={wall[1].port_a.Q_flow,wall[3].port_a.Q_flow,sum(wall.port_a.Q_flow),level.heatPorts_Var[1].T,
        layer.heatPorts_Var[2].T,wall3[2].port_a.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(heat.port, level.heatPorts_Var);
  connect(level.heatPorts_Fixed, wall.port_a);
  connect(wall.port_b, cold.port);
  connect(heat3.port, layer.heatPorts_Var);
  connect(layer.heatPorts_Fixed, wall3.port_a);
  connect(wall3.port_b, cold3.port);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for empty zones in <code>ClassicalMethod.Interfaces.VariableArea</code>. An empty zone has the temperature of the wall at its border, and its heat goes there.</p>
<p>Two zones that get 400 and 150 W lie on three wall areas; the first is empty until 10 s and the second from 90 s. x[1], x[2]: heat into the first and the last wall area. x[3]: heat into the
whole wall. x[4]: temperature of the first zone. Three zones that get 200, 90 and 60 W, the middle one empty from 50 s. x[5]: temperature of the middle zone. x[6]: heat into the second wall area.</p>
<p>Status: validated (reference: overlap of the zones and the wall areas, by hand outside Modelica).</p>
</html>"));
end VariableArea_EmptyZone;
