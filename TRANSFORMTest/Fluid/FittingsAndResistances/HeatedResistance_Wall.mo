within TRANSFORMTest.Fluid.FittingsAndResistances;
model HeatedResistance_Wall "Heated resistances behind a large conductance: the fluid does not pass the temperature of the wall"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater;
  package Steam = Modelica.Media.Water.StandardWater;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=1 - time/t_ref "Goes from 1 through 0 to -1";
  model HeatedResistance "Linear resistance built on the base class with heat input"
    extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistance_wHeat(use_HeatPort=true);
    parameter SI.Pressure dp_nominal "Pressure drop at m_flow_nominal";
    parameter SI.MassFlowRate m_flow_nominal "Nominal flow";
  equation
    dp = dp_nominal*m_flow/m_flow_nominal;
  end HeatedResistance;
  HeatedResistance liquid(redeclare package Medium = Water, dp_nominal=2000, m_flow_nominal=0.2) "Water that stays liquid"
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  HeatedResistance boiling(redeclare package Medium = Steam, dp_nominal=1e5, m_flow_nominal=0.1) "Water that boils"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_T[2](T={320,500}) "Walls"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance wall_R[2](R_val={1/(3*0.2*4184),1/1000})
    "Three times the heat capacity flow of the liquid; 1000 W/K for the boiling water"
    annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_liquid(redeclare package Medium = Water, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_liquid(redeclare package Medium = Water, p=1.5e5, T=330, nPorts=1)
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_boiling(redeclare package Medium = Steam, use_m_flow_in=true, T=440, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_boiling(redeclare package Medium = Steam, p=1e6, T=430, nPorts=1)
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  SI.Temperature T_liquid=Water.temperature_phX(1.5e5, if s >= 0 then liquid.port_b.h_outflow else liquid.port_a.h_outflow, Water.X_default)
    "Temperature of the water that leaves the first resistance";
  SI.SpecificEnthalpy h_boiling=if s >= 0 then boiling.port_b.h_outflow else boiling.port_a.h_outflow
    "Specific enthalpy of the fluid that leaves the second resistance";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={T_liquid,liquid.heatPort.T,boiling.heatPort.T,h_boiling})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source_liquid.m_flow_in = 0.2*s;
  source_boiling.m_flow_in = 0.1*s;
  connect(source_liquid.ports[1], liquid.port_a) annotation (Line(points={{-40,40},{-7,40}}, color={0,127,255}));
  connect(liquid.port_b, sink_liquid.ports[1]) annotation (Line(points={{7,40},{40,40}}, color={0,127,255}));
  connect(source_boiling.ports[1], boiling.port_a) annotation (Line(points={{-40,-40},{-7,-40}}, color={0,127,255}));
  connect(boiling.port_b, sink_boiling.ports[1]) annotation (Line(points={{7,-40},{40,-40}}, color={0,127,255}));
  connect(wall_T.port, wall_R.port_a) annotation (Line(points={{-40,0},{-27,0}}, color={191,0,0}));
  connect(wall_R[1].port_b, liquid.heatPort) annotation (Line(points={{-13,0},{0,0},{0,20},{20,20},{20,54},{0,54},{0,46}}, color={191,0,0}));
  connect(wall_R[2].port_b, boiling.heatPort) annotation (Line(points={{-13,0},{0,0},{0,-34}}, color={191,0,0}));
  annotation (experiment(StopTime=2, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat port of <code>BaseClasses.PartialResistance_wHeat</code>, with a linear pressure loss added. Both flows fall to zero at 1 s and reverse.</p>
<p>x[1]: temperature of the water that leaves the first resistance. A wall of 320 K heats 0.2 kg/s that arrive with 300 K through three times the heat capacity flow, and cools the water
that arrives with 330 K in reversed flow. x[2]: temperature of its heat port, the same.</p>
<p>x[3]: temperature of the heat port of the second resistance, where a wall of 500 K boils 0.1 kg/s of water: the boiling point at the pressure of the outlet, 10 bar in forward flow and 9 bar at the end of the reversed flow;
at a small flow the steam is superheated and comes close to the wall. x[4]: specific enthalpy of the fluid that leaves it.</p>
<p>Status: validated (reference: x[1] and x[2] heat balance by hand, x[3] and x[4] heat balance solved with the properties of water from CoolProp).</p>
</html>"));
end HeatedResistance_Wall;
