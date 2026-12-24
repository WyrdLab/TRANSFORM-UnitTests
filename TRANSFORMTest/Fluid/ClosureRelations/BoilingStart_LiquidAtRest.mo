within TRANSFORMTest.Fluid.ClosureRelations;
model BoilingStart_LiquidAtRest "Region models with laminar coefficients: water at rest beside a colder wall, from liquid to the first vapor"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p[3]={1e5,20e5,60e5};
  parameter SI.Length D[3]={0.01,0.016,0.025};
  parameter SI.TemperatureDifference dT[3]={5,9,3} "Wall below saturation";
  Real x=-0.05 + 0.06*time "Thermodynamic quality";
  Medium.ThermodynamicState state[3]={Medium.setState_ph(p[i], (1 - x)*Medium.bubbleEnthalpy(Medium.setSat_p(p[i])) + x*Medium.dewEnthalpy(Medium.setSat_p(p[i]))) for i in 1:3};
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_5Region five(
    redeclare package Medium = Medium,
    states={state[1]},
    vs={0},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={370}) "1 bar" annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D.Alphas_TwoPhase_5Region five_single(
    redeclare package Medium = Medium,
    states={state[2]},
    vs={0},
    dimensions={D[2]},
    crossAreas={0.25*Modelica.Constants.pi*D[2]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={370}) "20 bar" annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region film(
    redeclare package Medium = Medium,
    nHT=1,
    states={state[3]},
    Ts_wall={Medium.saturationTemperature(p[3]) - dT[3]},
    Ts_fluid={Medium.temperature(state[3])},
    vs={0},
    dimensions={D[3]},
    crossAreas={0.25*Modelica.Constants.pi*D[3]^2},
    dlengths={1},
    roughnesses={1e-5}) "60 bar" annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2](T={Medium.saturationTemperature(p[i]) - dT[i] for i in 1:2})
    annotation (Placement(transformation(extent={{20,20},{0,40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={five.alphas[1, 1],five_single.alphas[1],film.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall[1].port, five.heatPorts[1, 1]) annotation (Line(points={{0,30},{-20,30},{-20,40},{-40,40}}, color={191,0,0}));
  connect(wall[2].port, five_single.heatPorts[1]) annotation (Line(points={{0,30},{-20,30},{-20,10},{-40,10}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the three models <code>Alphas_TwoPhase_5Region</code> without flow. The water warms up from a quality of -0.05 to 0.01 beside a wall that is a few
kelvin colder than saturation, so there is neither convection nor boiling and the laminar coefficient of the liquid has to stay.</p>
<p>x[1]: 1 bar, pipe model with several surfaces. x[2]: 20 bar, pipe model with one surface. x[3]: 60 bar, model of <code>HeatAndMassTransfer</code>, which uses the film between wall and fluid.</p>
<p>Status: validated (reference: Nusselt number of laminar flow, 4.36 at constant heat flux for x[1] and x[2] and 3.66 at constant wall temperature for x[3], with the
conductivity of water from CoolProp).</p>
</html>"));
end BoilingStart_LiquidAtRest;
