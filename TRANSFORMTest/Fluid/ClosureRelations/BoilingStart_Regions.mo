within TRANSFORMTest.Fluid.ClosureRelations;
model BoilingStart_Regions "Region models of a boiling pipe: from liquid below saturation to boiling"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  package HS = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  Real s=-0.05 + 0.1*time "Thermodynamic quality below 0, void fraction above 0";
  function mixture "Specific enthalpy at a pressure and a quality (negative) or void fraction (positive)"
    input SI.Pressure p;
    input Real s;
    output SI.SpecificEnthalpy h;
  protected
    Medium.SaturationProperties sat=Medium.setSat_p(p);
    Real x "Quality";
  algorithm
    x := if s < 0 then s else s*Medium.dewDensity(sat)/(s*Medium.dewDensity(sat) + (1 - s)*Medium.bubbleDensity(sat));
    h := (1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat);
  end mixture;
  parameter SI.Pressure p[5]={10e5,70e5,1e5,2e5,155e5};
  parameter Real G[5](each unit="kg/(m2.s)")={-400,1200,30,300,50} "Mass flux";
  parameter SI.Length D[5]={0.02,0.012,0.01,0.008,0.009};
  SI.SpecificEnthalpy h[5]={mixture(p[i], s) for i in 1:5};
  Medium.ThermodynamicState state[5]={Medium.setState_ph(p[i], h[i]) for i in 1:5};
  HM.Alphas_TwoPhase_3Region three(
    redeclare package Medium = Medium,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    nSurfaces=2,
    surfaceAreas=[0.01,0.01],
    Ts_start={370}) "10 bar, reversed flow, one wall 6 K hotter, one 20 K hotter" annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  HM.Alphas_TwoPhase_4Region four(
    redeclare package Medium = Medium,
    states={state[2]},
    vs={G[2]/Medium.density(state[2])},
    dimensions={D[2]},
    crossAreas={0.25*Modelica.Constants.pi*D[2]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={370}) "70 bar, wall 8 K hotter" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  HM.Alphas_TwoPhase_5Region five(
    redeclare package Medium = Medium,
    states={state[3]},
    vs={G[3]/Medium.density(state[3])},
    dimensions={D[3]},
    crossAreas={0.25*Modelica.Constants.pi*D[3]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={370}) "1 bar, laminar liquid, wall 12 K hotter" annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  HM.Alphas_TwoPhase_5Region five_turbulent(
    redeclare package Medium = Medium,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={370}) "10 bar, turbulent liquid, wall 3 K hotter" annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  HS.Alphas_TwoPhase_3Region three_single(
    redeclare package Medium = Medium,
    states={state[4]},
    vs={G[4]/Medium.density(state[4])},
    dimensions={D[4]},
    crossAreas={0.25*Modelica.Constants.pi*D[4]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={370}) "2 bar, wall 10 K hotter" annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  HS.Alphas_TwoPhase_5Region five_single(
    redeclare package Medium = Medium,
    states={state[5]},
    vs={G[5]/Medium.density(state[5])},
    dimensions={D[5]},
    crossAreas={0.25*Modelica.Constants.pi*D[5]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={370}) "155 bar, wall 4 K hotter" annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  parameter SI.TemperatureDifference dT[7]={6,20,8,12,10,4,3} "Wall above saturation";
  parameter Integer i_p[7]={1,1,2,3,4,5,1} "Pressure of each wall";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[7](T={Medium.saturationTemperature(p[i_p[i]]) + dT[i] for i in 1:7})
    annotation (Placement(transformation(extent={{20,-10},{0,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={three.alphas[1, 1],three.alphas[1, 2],four.alphas[1, 1],five.alphas[1, 1],three_single.alphas[1],five_single.alphas[1],five_turbulent.alphas[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall[1:2].port, three.heatPorts[1, :]) annotation (Line(points={{0,0},{-20,0},{-20,80},{-40,80}}, color={191,0,0}));
  connect(wall[3].port, four.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,50},{-40,50}}, color={191,0,0}));
  connect(wall[4].port, five.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,20},{-40,20}}, color={191,0,0}));
  connect(wall[5].port, three_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-10},{-40,-10}}, color={191,0,0}));
  connect(wall[6].port, five_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-40},{-40,-40}}, color={191,0,0}));
  connect(wall[7].port, five_turbulent.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,-70},{-40,-70}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start of boiling in the region models <code>Alphas_TwoPhase_3Region</code>, <code>_4Region</code> and <code>_5Region</code> with their default
coefficients. The quality of the water rises from -0.05 to 0, then its void fraction from 0 to 0.05. The walls are a few kelvin above saturation. The change from the
liquid to the boiling coefficient takes place at qualities of -0.04 to 0; colder liquid has the liquid coefficient.</p>
<p>x[1], x[2]: 10 bar, reversed flow, two walls of different temperature. x[3]: 70 bar. x[4]: 1 bar, laminar liquid. x[5], x[6]: the models with one surface at 2 and 155 bar. x[7]: 10 bar, five regions with turbulent liquid.</p>
<p>Status: validated (reference: the correlations of Chen and of Dittus and Boelter, the laminar value 4.36 and their join written out outside Modelica with the steam
properties of CoolProp).</p>
</html>"));
end BoilingStart_Regions;
