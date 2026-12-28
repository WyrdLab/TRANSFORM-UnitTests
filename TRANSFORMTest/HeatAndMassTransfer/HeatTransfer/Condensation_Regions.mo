within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Condensation_Regions "Region models at a wall colder than saturation: a refrigerant, no flow, the change to liquid and superheated vapor"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package R134a = Modelica.Media.R134a.R134a_ph;
  package Pipe = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  package Surfaces = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.Length D=0.01 "Inner diameter";
  parameter SI.Area A=0.25*Modelica.Constants.pi*D^2;
  parameter SI.Pressure p=70e5 "Water";
  parameter Water.SaturationProperties sat=Water.setSat_p(p);
  parameter SI.Pressure p_R=8e5 "R134a";
  parameter R134a.SaturationProperties sat_R=R134a.setSat_p(p_R);
  Real x_R=0.05 + 0.9*time "Quality of R134a";
  Real x_rest=0.1 + 1.2*time "Quality of water without flow";
  Real x_liquid=-0.05 + 0.06*time "Quality of liquid close to saturation";
  Real x_vapor=1.05 + 0.4*time "Quality of superheated vapor";
  R134a.ThermodynamicState state_R=R134a.setState_ph(p_R, (1 - x_R)*R134a.bubbleEnthalpy(sat_R) + x_R*R134a.dewEnthalpy(sat_R));
  Water.ThermodynamicState rest=Water.setState_ph(p, (1 - x_rest)*Water.bubbleEnthalpy(sat) + x_rest*Water.dewEnthalpy(sat));
  Water.ThermodynamicState liquid=Water.setState_ph(p, (1 - x_liquid)*Water.bubbleEnthalpy(sat) + x_liquid*Water.dewEnthalpy(sat));
  Water.ThermodynamicState vapor=Water.setState_ph(p, (1 - x_vapor)*Water.bubbleEnthalpy(sat) + x_vapor*Water.dewEnthalpy(sat));
  Surfaces.Alphas_TwoPhase_3Region refrigerant(
    redeclare package Medium = R134a, states={state_R}, vs={300/R134a.density(state_R)}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas=[0.01], Ts_start={sat_R.Tsat}) "R134a at 8 bar and 300 kg/(m2.s), default coefficients"
    annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  Surfaces.Alphas_TwoPhase_5Region rest_surfaces(
    redeclare package Medium = Water, states={rest}, vs={0}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas=[0.01], Ts_start={sat.Tsat}) "Water without flow"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Pipe.Alphas_TwoPhase_5Region rest_pipe(
    redeclare package Medium = Water, states={rest}, vs={0}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas={0.01}, Ts_start={sat.Tsat}) "Water without flow, model with one surface"
    annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region rest_wall(
    redeclare package Medium = Water, states={rest}, Ts_wall={sat.Tsat - 30}, Ts_fluid={Water.temperature(rest)}, vs={0}, dimensions={D},
    crossAreas={A}, dlengths={1}, roughnesses={1e-5}) "Water without flow, model for a wall alone"
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  Surfaces.Alphas_TwoPhase_3Region change(
    redeclare package Medium = Water, states={liquid}, vs={500/Water.density(liquid)}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas=[0.01], Ts_start={sat.Tsat}, alpha_SinglePhaseLiquid=[1000], alphas_Condensation=[6000]) "From liquid to condensation, given coefficients"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Surfaces.Alphas_TwoPhase_5Region superheated(
    redeclare package Medium = Water, states={vapor}, vs={400/Water.density(vapor)}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas=[0.01], Ts_start={sat.Tsat}, alphas_Condensation=[3000]) "Superheated vapor at 400 kg/(m2.s), given coefficient of condensation"
    annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_R(T=sat_R.Tsat - 10) annotation (Placement(transformation(extent={{0,60},{-20,80}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_surfaces(T=sat.Tsat - 30) annotation (Placement(transformation(extent={{0,30},{-20,50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_pipe(T=sat.Tsat - 30) annotation (Placement(transformation(extent={{0,0},{-20,20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_change(T=sat.Tsat - 80) annotation (Placement(transformation(extent={{0,-60},{-20,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_superheated(T=sat.Tsat - 15) annotation (Placement(transformation(extent={{0,-90},{-20,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={refrigerant.alphas[1, 1],rest_surfaces.alphas[1, 1],rest_pipe.alphas[1],rest_wall.alphas[1],change.alphas[1, 1],superheated.alphas[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall_R.port, refrigerant.heatPorts[1, 1]) annotation (Line(points={{-20,70},{-40,70}}, color={191,0,0}));
  connect(wall_surfaces.port, rest_surfaces.heatPorts[1, 1]) annotation (Line(points={{-20,40},{-40,40}}, color={191,0,0}));
  connect(wall_pipe.port, rest_pipe.heatPorts[1]) annotation (Line(points={{-20,10},{-40,10}}, color={191,0,0}));
  connect(wall_change.port, change.heatPorts[1, 1]) annotation (Line(points={{-20,-50},{-40,-50}}, color={191,0,0}));
  connect(wall_superheated.port, superheated.heatPorts[1, 1]) annotation (Line(points={{-20,-80},{-40,-80}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the region models at a wall colder than saturation, for cases that the tests of a single model leave out.</p>
<p>x[1]: R134a at 8 bar with default coefficients, wall 10 K below saturation, quality 0.05 to 0.95. x[2] to x[4]: water at 70 bar without flow, wall 30 K below saturation, quality 0.1 to 1.3, in the three models with 5 regions:
the laminar coefficient of saturated liquid (in the model for a wall alone that of the colder film below a quality of 0.8), and beyond a quality of 1 the part of the superheated vapor. x[5]: change from the given coefficient of the liquid to that of condensation, wall 80 K below saturation, quality -0.05 to 0.01.
x[6]: superheated vapor of a quality of 1.05 to 1.45 with a given coefficient of condensation, wall 15 K below saturation.</p>
<p>Status: validated (reference: Shah's correlation of 1979, laminar flow in a tube, the correlation of Dittus and Boelter and the heat balance of the wall, written out outside Modelica with the properties of CoolProp).</p>
</html>"));
end Condensation_Regions;
