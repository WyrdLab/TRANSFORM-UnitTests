within TRANSFORMTest.Fluid.ClosureRelations;
model Dryout_ColdWall "Region models at a wall colder than saturation while the pressure falls: condensation without a value after dryout"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  package HS = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  parameter Real x=0.8 "Thermodynamic quality";
  parameter SI.Length D=0.01 "Diameter";
  parameter SI.Area A=0.25*Modelica.Constants.pi*D^2 "Flow area";
  // On this way StandardWater finds no density 2 K above saturation (169.81 bar), where the coefficient after dryout is taken for a cold wall
  SI.AbsolutePressure p[2]={171e5 - 3e5*time,215e5 + 2e5*time} "Pressures";
  Medium.SaturationProperties sat[2]={Medium.setSat_p(p[i]) for i in 1:2};
  Medium.ThermodynamicState state[2]={Medium.setState_ph(p[i], (1 - x)*Medium.bubbleEnthalpy(sat[i]) + x*Medium.dewEnthalpy(sat[i])) for i in 1:2};
  SI.Temperature T[2]={Medium.temperature(state[i]) for i in 1:2};
  SI.Velocity v[2]={1000/Medium.density(state[i]) for i in 1:2};
  HM.Alphas_TwoPhase_3Region pipe3(redeclare package Medium = Medium, states={state[1]}, vs={v[1]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas=[0.01], Ts_start={620});
  HM.Alphas_TwoPhase_4Region pipe4(redeclare package Medium = Medium, states={state[1]}, vs={v[1]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas=[0.01], Ts_start={620});
  HM.Alphas_TwoPhase_5Region pipe5(redeclare package Medium = Medium, states={state[1]}, vs={v[1]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas=[0.01], Ts_start={620});
  HS.Alphas_TwoPhase_3Region single3(redeclare package Medium = Medium, states={state[1]}, vs={v[1]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas={0.01}, Ts_start={620});
  HS.Alphas_TwoPhase_5Region single5(redeclare package Medium = Medium, states={state[1]}, vs={v[1]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas={0.01}, Ts_start={620});
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region wall5(redeclare package Medium = Medium, nHT=1, states={state[1]}, Ts_wall={T[1] - 20}, Ts_fluid={T[1]},
    vs={v[1]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5});
  HM.Alphas_TwoPhase_3Region critical(redeclare package Medium = Medium, states={state[2]}, vs={v[2]}, dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas=[0.01], Ts_start={640});
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2](each use_port=true);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={pipe3.alphas[1, 1],pipe4.alphas[1, 1],pipe5.alphas[1, 1],single3.alphas[1],single5.alphas[1],wall5.alphas[1],critical.alphas[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall.T_ext = {T[1] - 20,T[2] - 6};
  connect(wall[1].port, pipe3.heatPorts[1, 1]);
  connect(wall[1].port, pipe4.heatPorts[1, 1]);
  connect(wall[1].port, pipe5.heatPorts[1, 1]);
  connect(wall[1].port, single3.heatPorts[1]);
  connect(wall[1].port, single5.heatPorts[1]);
  connect(wall[2].port, critical.heatPorts[1, 1]);
  annotation (experiment(StopTime=1, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Steam with a quality of 0.8 in a tube of 10 mm, 1000 kg/(m2.s). A wall 2 K or more below saturation condenses steam whether the pipe is dried out or not, so the models need no property of steam above saturation for it.</p>
<ul>
<li>x[1] to x[6]: the six models with a wall 20 K below saturation, while the pressure falls from 171 to 168 bar.</li>
<li>x[7]: wall 6 K below saturation from 215 to 217 bar, where condensation fades out towards the critical pressure and the coefficient after dryout counts again.</li>
</ul>
<p>Status: x[1] to x[6] validated (reference: Shah's correlation written out outside Modelica with the properties of CoolProp); x[7] regression-locked only.</p>
</html>"));
end Dryout_ColdWall;
