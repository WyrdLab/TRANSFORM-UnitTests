within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model PropertyTemperature_R134a "R134a beside a wall that passes the boiling point: the medium gives no state within 1 K of it"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.R134a.R134a_ph;
  package Surfaces = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  function T_call = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature;
  function Nu_shell = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BellDelaware_BaffledShell;
  package Shell = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
  parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell(D_i=0.597, D_l=0.59, H=0.1345, nBaffles=8, S=0.25, S_E_a=0.315, d_o=0.025, d_B=0.026,
    s1=0.032, s2=0.0277, n_T=258, n_W=82, DB=0.56, e1=0.029, nes=16, n_MR=11, n_MRE=15.5, n_RW=4.5, d_N_a=0.21, d_N_b=0.17);
  parameter SI.Pressure p=8e5;
  parameter SI.Temperature T_sat=Medium.saturationTemperature(p);
  parameter SI.Area A=0.25*Modelica.Constants.pi*0.01^2;
  parameter Medium.SaturationProperties sat=Medium.setSat_p(p);
  parameter Medium.ThermodynamicState vapor=Medium.setState_pT(p, 340);
  parameter Medium.ThermodynamicState mixture=Medium.setState_ph(p, 0.6*Medium.bubbleEnthalpy(sat) + 0.4*Medium.dewEnthalpy(sat));
  SI.TemperatureDifference dT=-3 + 6*time "Wall above saturation";
  SI.Temperature T_wall=T_sat + dT;
  Surfaces.Nus_SinglePhase_2Region_modelBased gas(
    redeclare package Medium = Medium, states={vapor}, vs={200/Medium.density(vapor)}, dimensions={0.01}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas=[0.01], Ts_start={340}, redeclare model Nus_region2 = Surfaces.BaseClasses.SinglePhase.Nu_SiederTate)
    "Vapor at 340 K, viscosity at the wall temperature" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  Surfaces.Alphas_TwoPhase_4Region wet(
    redeclare package Medium = Medium, states={mixture}, vs={300/Medium.density(mixture)}, dimensions={0.01}, crossAreas={A}, dlengths={1}, roughnesses={1e-5},
    surfaceAreas=[0.01], Ts_start={T_sat}, alphas_NucleateBoiling=[5000], alphas_Condensation=[8000]) "Quality of 0.4, given coefficients"
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  Surfaces.BaffledShell_BellDelaware tubes(
    redeclare package Medium = Medium, states={vapor}, vs={5}, dimensions={0.025}, crossAreas={0.15}, dlengths={1}, roughnesses={0}, surfaceAreas=[10],
    Ts_start={340}, shell=shell) "Vapor at 340 K in a baffled shell" annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region film(
    redeclare package Medium = Medium, states={mixture}, Ts_wall={T_wall}, Ts_fluid={T_sat}, vs={300/Medium.density(mixture)}, dimensions={0.01},
    crossAreas={A}, dlengths={1}, roughnesses={1e-5}) "Quality of 0.4, properties at the film temperature"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.BaffledShell_BellDelaware shellFlow(
    redeclare package Medium = Medium, shell=shell, nFM=1, momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, from_dp=false, dps_start={1e4}, m_flows_start={10},
    states={vapor,Medium.setState_pT(p_out, 340)}, vs={0,0}, Ts_wall={T_wall,T_wall}, dimensions={0.025,0.025}, crossAreas={0.15,0.15}, perimeters={20,20}, dlengths={1}, roughnesses={0,0},
    dheights={0}, ps_held=zeros(0), ds_held=zeros(0), hs_held=zeros(0)) "Flow of vapor at 340 K through a baffled shell" annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  SI.Pressure p_out(start=p) "Pressure behind the shell";
  parameter SI.PressureDifference dp_side[2]={Shell.dp_of_m_flow(shell, Medium.density(vapor), Medium.dynamicViscosity(vapor), Medium.dynamicViscosity(
    Medium.setState_pT(p, T_sat + side)), 10) for side in {-1.001,1.001}} "Loss with the viscosity on the two sides of the boiling point";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[3](each use_port=true) annotation (Placement(transformation(extent={{0,10},{-20,30}})));
  Modelica.Blocks.Sources.RealExpression T_ext[3](each y=T_wall) annotation (Placement(transformation(extent={{40,10},{20,30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={T_call(p, T_wall, true) - T_wall,gas.alphas[1, 1],wet.alphas[1, 1],tubes.Nus[1, 1]/Nu_shell(
        shell, tubes.Res_shell[1], tubes.Prs[1], tubes.Prs[1]),Medium.temperature(film.states_film[1]) - T_sat,shellFlow.dps_f[1]/(if dT < 0 then
        dp_side[1] else dp_side[2])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  shellFlow.m_flows[1] = 10;
  connect(T_ext.y, wall.T_ext) annotation (Line(points={{19,20},{-6,20}}, color={0,0,127}));
  connect(wall[1].port, gas.heatPorts[1, 1]) annotation (Line(points={{-20,20},{-30,20},{-30,50},{-40,50}}, color={191,0,0}));
  connect(wall[2].port, wet.heatPorts[1, 1]) annotation (Line(points={{-20,20},{-40,20}}, color={191,0,0}));
  connect(wall[3].port, tubes.heatPorts[1, 1]) annotation (Line(points={{-20,20},{-30,20},{-30,-10},{-40,-10}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for R134a at 8 bar beside a wall that warms up from 3 K below saturation to 3 K above it. The medium stops the run for a pressure and a temperature within 1 K of saturation; the temperature for its
properties is then 1.001 K from it.</p>
<p>x[1]: shift of the temperature by <code>propertyTemperature</code>. x[2]: vapor at 340 K in a pipe, correlation of Sieder and Tate with the viscosity at the wall. x[3]: mixture of a quality of 0.4 in a pipe, given
coefficients of boiling and of condensation. x[4]: vapor at 340 K in a baffled shell, effect of the Prandtl number at the wall. x[5]: film temperature above saturation of the mixture in the model for a wall alone. x[6]: friction loss of vapor in the baffled shell over that with
the viscosity 1.001 K from saturation, 1 while the wall is within 1 K of it.</p>
<p>Status: validated (reference: the shift by definition; the published equations with the properties of CoolProp; the given coefficients).</p>
</html>"));
end PropertyTemperature_R134a;
