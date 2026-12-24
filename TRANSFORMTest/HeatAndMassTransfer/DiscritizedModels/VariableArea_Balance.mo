within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model VariableArea_Balance "VariableArea between unequal numbers of areas: the heat follows the overlap and none is lost"
  extends TRANSFORM.Icons.Example;
  model Case "Hot zones over a wall at fixed temperatures behind a resistance"
    parameter Integer nVar "Number of zones";
    parameter Integer nFixed "Number of wall areas";
    input SI.Area A_var[nVar] "Areas of the zones";
    parameter SI.Area A_fixed[nFixed] "Areas of the wall";
    parameter SI.Temperature T_var[nVar] "Temperatures of the zones";
    parameter SI.Temperature T_fixed[nFixed] "Temperatures behind the wall";
    TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Interfaces.VariableArea area(
      nVar=nVar, nFixed=nFixed, surfaceAreas_Var=A_var, surfaceAreas_Fixed=A_fixed);
    TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection zone[nVar](surfaceArea=A_var, each alpha=200);
    TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection wall[nFixed](surfaceArea=A_fixed, each alpha=1000);
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature hot[nVar](T=T_var);
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold[nFixed](T=T_fixed);
    SI.HeatFlowRate Q_var[nVar]=zone.port_a.Q_flow "Heat out of the zones";
    SI.HeatFlowRate Q_fixed[nFixed]=wall.port_a.Q_flow "Heat into the wall";
  equation
    connect(hot.port, zone.port_a);
    connect(zone.port_b, area.heatPorts_Var);
    connect(area.heatPorts_Fixed, wall.port_a);
    connect(wall.port_b, cold.port);
  end Case;
  // Two zones, a level that rises, over four wall areas
  Case level(nVar=2, nFixed=4, A_var={0.3 + 0.4*time,0.7 - 0.4*time}, A_fixed={0.25,0.25,0.25,0.25}, T_var={500,400}, T_fixed={300,310,320,330});
  // Four zones over two wall areas
  Case zones(nVar=4, nFixed=2, A_var={0.1 + 0.05*time,0.2,0.3 - 0.05*time,0.4}, A_fixed={0.5,0.5}, T_var={500,450,400,350}, T_fixed={300,320});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={level.Q_fixed[1],level.Q_fixed[2],level.Q_fixed[3],level.Q_fixed[4],sum(level.Q_var),
        zones.Q_fixed[1],zones.Q_fixed[2],sum(zones.Q_var)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ClassicalMethod.Interfaces.VariableArea</code>, which connects zones of changing area, such as liquid and vapor at a
wall, to wall areas that stay. Zones and wall together have 1 m2.</p>
<p>x[1] to x[4]: heat into each of four wall areas under two zones, the border between the zones moving from 0.3 to 0.7 m2. x[5]: heat out of
the two zones. x[6], x[7]: heat into each of two wall areas under four zones. x[8]: heat out of the four zones.</p>
<p>Status: validated (reference: mean wall temperature and shared heat by overlap, solved outside Modelica).</p>
</html>"));
end VariableArea_Balance;
