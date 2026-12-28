within TRANSFORMTest.Fluid.ClosureRelations;
model CriticalHeatFlux_EachSurface "Three regions with the critical heat flux table: each surface decides with its own heat flux"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  function mixture "State at a pressure and a thermodynamic quality"
    input SI.Pressure p;
    input Real x;
    output Medium.ThermodynamicState state;
  protected
    Medium.SaturationProperties sat=Medium.setSat_p(p);
  algorithm
    state := Medium.setState_ph(p, (1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat));
  end mixture;
  // 70 bar, 2000 kg/(m2.s), 8 mm: the critical heat flux is 0.267 MW/m2 at a quality of 0.7 and 0.197 MW/m2 at 0.8
  parameter Medium.ThermodynamicState state[2]={mixture(70e5, 0.7),mixture(70e5, 0.8)};
  parameter SI.Temperature T_sat=Medium.saturationTemperature(70e5);
  parameter Real G(unit="kg/(m2.s)")=2000 "Mass flux";
  parameter SI.Length D=0.008;
  HM.Alphas_TwoPhase_3Region_CHFtransition two(
    redeclare package Medium = Medium,
    nHT=2,
    nSurfaces=2,
    states=state,
    vs={G/Medium.density(state[1]),G/Medium.density(state[2])},
    dimensions=fill(D, 2),
    crossAreas=fill(0.25*Modelica.Constants.pi*D^2, 2),
    dlengths={1,1},
    roughnesses=fill(1e-5, 2),
    surfaceAreas=[0.01,0.02; 0.002,0.01],
    Ts_start={560,560}) "A wall that boils beside one above the critical heat flux" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  HM.Alphas_TwoPhase_3Region_CHFtransition one(
    redeclare package Medium = Medium,
    states={state[2]},
    vs={G/Medium.density(state[2])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560}) "One surface above the critical heat flux" annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  // Start of boiling at 1 bar
  Real x=-0.045 + 0.05*time "Thermodynamic quality";
  // A second surface without area, as StraightPipe gives it by default
  HM.Alphas_TwoPhase_3Region_CHFtransition no_area(
    redeclare package Medium = Medium,
    nSurfaces=2,
    states={state[1]},
    vs={G/Medium.density(state[1])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0],
    Ts_start={560}) "A wall that boils beside a surface without area" annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  Medium.ThermodynamicState state_low=mixture(1e5, x);
  HM.Alphas_TwoPhase_3Region_CHFtransition start(
    redeclare package Medium = Medium,
    states={state_low},
    vs={300/Medium.density(state_low)},
    dimensions={0.01},
    crossAreas={0.25*Modelica.Constants.pi*0.01^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={370}) "1 bar, 300 kg/(m2.s)" annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  Medium.ThermodynamicState state_dry=mixture(70e5, 1.05 + 0.25*time) "Steam 17 to 110 K above saturation";
  HM.Alphas_TwoPhase_3Region_CHFtransition dry(
    redeclare package Medium = Medium,
    states={state_dry},
    vs={G/Medium.density(state_dry)},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={600}) "Superheated steam beside a wall 40 K above saturation" annotation (Placement(transformation(extent={{20,-20},{40,0}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_dry(T=T_sat + 40) annotation (Placement(transformation(extent={{80,-20},{60,0}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2,2](T={{T_sat + 1.2,T_sat + 100},{T_sat + 100,T_sat + 1.2}})
    annotation (Placement(transformation(extent={{20,40},{0,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_one(T=T_sat + 100) annotation (Placement(transformation(extent={{20,0},{0,20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_start(T=Medium.saturationTemperature(1e5) + 5)
    annotation (Placement(transformation(extent={{20,-40},{0,-20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_no_area[2](each T=T_sat + 1.2)
    annotation (Placement(transformation(extent={{20,-80},{0,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={two.alphas[1, 1],two.alphas[1, 2],two.alphas[2, 1],two.alphas[2, 2],one.alphas[1, 1],start.alphas[1, 1],no_area.alphas[1, 1],dry.alphas[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall.port, two.heatPorts) annotation (Line(points={{0,50},{-40,50}}, color={191,0,0}));
  connect(wall_one.port, one.heatPorts[1, 1]) annotation (Line(points={{0,10},{-40,10}}, color={191,0,0}));
  connect(wall_start.port, start.heatPorts[1, 1]) annotation (Line(points={{0,-30},{-40,-30}}, color={191,0,0}));
  connect(wall_no_area.port, no_area.heatPorts[1, :]) annotation (Line(points={{0,-70},{-40,-70}}, color={191,0,0}));
  connect(wall_dry.port, dry.heatPorts[1, 1]) annotation (Line(points={{60,-10},{40,-10}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Alphas_TwoPhase_3Region_CHFtransition</code>, which changes to the vapor coefficient where the heat flux exceeds the critical heat flux of the
2006 look-up table.</p>
<p>x[1] to x[4]: water at 70 bar and 2000 kg/(m2.s) with a quality of 0.7 and of 0.8. Each segment has a wall 1.2 K above saturation, which boils, and one 100 K above it, whose heat flux
is above the critical one, in changed order and with different areas. x[5]: one hot surface alone. x[6]: 1 bar and 300 kg/(m2.s), wall 5 K above saturation, while the quality
rises from -0.045 to 0.005: from liquid to boiling, which is complete at 0. x[7]: a wall that boils beside a surface without area. x[8]: superheated steam with a quality of
1.05 to 1.3 beside a wall 40 K above saturation, which heats the steam first and cools it later: the vapor coefficient in both cases.</p>
<p>Status: validated (reference: the correlations of Chen and of Dittus and Boelter and the change at qualities of -0.04 to 0 written out outside Modelica with the steam properties of CoolProp; the
critical heat flux from the table of Groeneveld et al., 2007).</p>
</html>"));
end CriticalHeatFlux_EachSurface;
