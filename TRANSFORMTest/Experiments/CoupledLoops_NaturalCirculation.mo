within TRANSFORMTest.Experiments;
model CoupledLoops_NaturalCirculation "Two oil loops, one above the other, driven by heat alone and joined by a heat exchanger (CIET, University of California, Berkeley)"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C (
    reference_T=333.15, reference_d=1027, beta_const=0.85/1027, T_default=333.15) "Dowtherm A, linear about 60 degC, with the density of the report: 1078 - 0.85*t";
  parameter SI.Power Qs_heater[:]={1479.9,1653.9,2014.5,2178.5,2395.9,2491.9,2696.2,655.2,1054.3,1394.7,1685.6,1987.8,2282.0,2546.6,2874.0,3031.2,841.0,1158.7,1409.2,1736.1,2026.3,2288.8,2508.7,2685.8,2764.5}
    "Measured: heat given to the oil in the heater";
  parameter SI.Power Qs_exchanger[size(Qs_heater, 1)]={931.8,1088.3,1338.4,1470.6,1699.9,1876.5,2137.0,454.4,766.2,1004.4,1211.2,1409.0,1607.4,1804.6,2004.9,2211.0,582.6,785.9,971.4,1185.2,1369.1,1584.1,1763.7,1970.0,2177.0}
    "Measured: heat that reaches the upper loop";
  parameter SI.Temperature Ts_cooler[size(Qs_heater, 1)]=cat(1, fill(319.15, 7), fill(308.15, 9), fill(313.15, 9)) "Oil temperature behind the cooler, held by its fan";
  parameter SI.Time period=5000 "Time given to each steady state";
  parameter SI.Time ramp=1000 "Time from one steady state to the next";
  parameter Integer nRun=3 "Volumes in each straight run";
  parameter SI.Temperature T_room=294.75 "Temperature of the room";
  parameter Real UA_insulation(unit="W/(m.K)")=2*Modelica.Constants.pi*0.0335/log((0.0167 + 0.0508)/0.0167) "Heat loss of a pipe with 50.8 mm of fiberglass, per length and kelvin";
  parameter SI.MassFlowRate m_flow_start=0.03 "Start value of the flow in both loops";
  final parameter Integer nQ=size(Qs_heater, 1) "Number of steady states";
  final parameter SI.Temperature T_upper_start=Ts_cooler[1] + Qs_exchanger[1]/(1687*m_flow_start) "Start value: warm side of the upper loop";
  final parameter SI.Temperature T_cold_start=T_upper_start + 25 "Start value: cold side of the lower loop";
  final parameter SI.Temperature T_hot_start=T_cold_start + Qs_exchanger[1]/(1687*m_flow_start) "Start value: warm side of the lower loop";
  Real s[nQ - 1]={noEvent(max(0, min(1, (time - k*period)/ramp))) for k in 1:nQ - 1} "Way from each steady state to the next";
  SI.Power Q_heater=Qs_heater[1] + sum((Qs_heater[k + 1] - Qs_heater[k])*s[k] for k in 1:nQ - 1) "Heat given to the oil";
  SI.Power Q_loss=Q_heater - Qs_exchanger[1] - sum((Qs_exchanger[k + 1] - Qs_exchanger[k])*s[k] for k in 1:nQ - 1) "Measured heat loss of the lower loop";
  SI.Temperature T_cooler=Ts_cooler[1] + sum((Ts_cooler[k + 1] - Ts_cooler[k])*s[k] for k in 1:nQ - 1) "Oil temperature behind the cooler";
  SI.MassFlowRate m_flow_upper=coldUpper.port_a.m_flow "Flow in the upper loop";
  SI.MassFlowRate m_flow_lower=coldLower.port_a.m_flow "Flow in the lower loop";
  SI.Temperature T_lower=exchanger.shell.mediums[1].T "Oil of the lower loop at the inlet of the heat exchanger";
  SI.Power Q_exchanger=sum(exchanger.tube.heatPorts.Q_flow) "Heat to the upper loop";

  model Run "Straight runs of insulated pipe, one after the other"
    parameter SI.Length D=0.0278638 "Hydraulic diameter";
    parameter SI.Area A=6.097763e-4 "Flow area";
    parameter SI.Length runs[:,2] "Straight runs: length, height change";
    parameter Integer n "Volumes in each run";
    parameter SI.Height z_a "Height of the inlet";
    parameter SI.Height z_tank "Height where the tank holds 1 bar";
    input SI.Power Q=0 "Heat given to the oil, spread over the length";
    input Real UA(unit="W/(m.K)")=0 "Heat loss per length and kelvin";
    input SI.Temperature T_room=294.75 "Temperature of the room";
    extends TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface(
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      ps_start={1e5 + (1078 - 0.85*(T_a_start - 273.15))*Modelica.Constants.g_n*(z_tank - z_a - sum(runs[1:div(j - 1, n), 2]) - runs[div(j - 1, n) + 1, 2]*(mod(j - 1, n) + 0.5)/n) for j in 1:n*size(runs, 1)},
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
          nV=n*size(runs, 1), dimensions=fill(D, n*size(runs, 1)), crossAreas=fill(A, n*size(runs, 1)), perimeters=fill(4*A/D, n*size(runs, 1)),
          dlengths={runs[div(j - 1, n) + 1, 1]/n for j in 1:n*size(runs, 1)},
          dheights={runs[div(j - 1, n) + 1, 2]/n for j in 1:n*size(runs, 1)}),
      redeclare model InternalHeatGen = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration (
            Q_gens={(Q/sum(runs[:, 1]) - UA*(mediums[j].T - T_room))*runs[div(j - 1, n) + 1, 1]/n for j in 1:n*size(runs, 1)}));
  end Run;

  model Losses "Measured losses of the fittings in one leg: dp = (K + b/Re + c/Re^1.3476)*rho*v^2/2, for the 1 inch pipe"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real K "Constant part";
    parameter Real b "Part that falls with the Reynolds number";
    parameter Real c=0 "Part of the flow meter";
    parameter SI.Length D=0.0278638 "Diameter of the pipe";
    parameter SI.Area A=6.097763e-4 "Flow area of the pipe";
    extends Modelica.Fluid.Interfaces.PartialTwoPortTransport(redeclare package Medium = Medium, dp_start=100, m_flow_start=0.03, m_flow_small=1e-4, show_T=false);
    parameter SI.Temperature T_start=333.15;
  protected
    Medium.ThermodynamicState state=Medium.setState_phX(port_a.p, inStream(port_a.h_outflow), inStream(port_a.Xi_outflow));
    SI.Density d=Medium.density(state);
    SI.DynamicViscosity mu=Medium.dynamicViscosity(state);
  equation
    dp = (K*m_flow*abs(m_flow) + b*mu*A/D*m_flow + c*(mu*A/D)^1.3476*Modelica.Fluid.Utilities.regPow(m_flow, 2 - 1.3476, 2e-3))/(2*d*A^2);
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
  end Losses;

  Run heater(redeclare package Medium = Medium, z_a=0, z_tank=1.92405, D=6.604e-3, A=3.636133e-4, runs=[1.92405,1.92405], n=3*nRun, Q=Q_heater - Q_loss*1.92405/L_lower, T_a_start=T_cold_start, T_b_start=T_hot_start, m_flow_a_start=m_flow_start)
    "Annulus of the heater" annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={80,-50})));
  Run hotLower(redeclare package Medium = Medium, iVs={1}, z_a=1.92405, z_tank=1.92405, exposeState_b=true, runs=[0.479425,0.479425; 1.2827,1.2827; 0.2413,0.18415; 0.37465,0; 0.2159,-0.17145; 0.55245,-0.55245], n=nRun, Q=-Q_loss*3.146425/L_lower, T_a_start=T_hot_start, m_flow_a_start=m_flow_start)
    "From the heater up to the heat exchanger" annotation (Placement(transformation(extent={{50,-10},{30,10}})));
  Run coldLower(redeclare package Medium = Medium, z_a=1.958975, z_tank=1.92405, exposeState_b=true, runs=[0.4191,-0.4191; 1.05215,-1.05215; 0.487725,-0.487725; 0.33655,0; 0.219075,0.1143; 0.272415,-0.1143], n=nRun, Q=-Q_loss*3.974465/L_lower, T_a_start=T_cold_start, m_flow_a_start=m_flow_start)
    "From the heat exchanger down to the heater" annotation (Placement(transformation(extent={{10,-90},{30,-70}})));
  Run hotUpper(redeclare package Medium = Medium, z_a=3.330575, z_tank=6.7992625, exposeState_b=true, runs=[0.473075,0.473075; 0.238125,0.193675; 3.0099,3.0099; 0.55245,0; 1.148475,0; 0.2079625,-0.2079625], n=nRun, UA=UA_insulation, T_room=T_room, T_a_start=T_upper_start, m_flow_a_start=m_flow_start)
    "From the heat exchanger up to the middle of the cooler" annotation (Placement(transformation(extent={{-30,60},{-50,80}})));
  Run cooler(redeclare package Medium = Medium, iVs={1}, z_a=6.7992625, z_tank=6.7992625, runs=[0.2079625,-0.2079625], n=2, UA=5000/0.2079625, T_room=T_cooler, T_a_start=Ts_cooler[1], m_flow_a_start=m_flow_start)
    "Lower half of the cooler: brings the oil to the set temperature" annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=-90, origin={-80,40})));
  Run coldUpper(redeclare package Medium = Medium, z_a=6.5913, z_tank=6.7992625, exposeState_b=true, runs=[0.5334,-0.4572; 2.1336,-2.1336; 0.33655,-0.2667; 1.91135,-1.88595], n=nRun, UA=UA_insulation, T_room=T_room, T_a_start=Ts_cooler[1], m_flow_a_start=m_flow_start)
    "From the cooler down to the heat exchanger" annotation (Placement(transformation(extent={{-70,-40},{-50,-20}})));
  Run tubesIn(redeclare package Medium = Medium, z_a=1.84785, z_tank=6.7992625, nParallel=19, D=0.00635, A=3.16692e-5, runs=[0.111125,0.111125], n=2, T_a_start=Ts_cooler[1], m_flow_a_start=m_flow_start) "Tubes below the shell" annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  Run tubesOut(redeclare package Medium = Medium, z_a=3.146425, z_tank=6.7992625, nParallel=19, D=0.00635, A=3.16692e-5, runs=[0.18415,0.18415], n=2, T_a_start=T_upper_start, m_flow_a_start=m_flow_start) "Tubes above the shell" annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-10,40})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX exchanger(
    redeclare package Medium_shell = Medium, redeclare package Medium_tube = Medium,
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3),
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS304,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.ShellAndTubeHX (
        nV=10, nR=2, nTubes=19, D_o_shell=0.0508, length_shell=1.18745, dheight_shell=-1.18745, dimension_tube=0.00635, length_tube=1.18745, th_wall=0.000795, dheight_tube=1.18745),
    redeclare model HeatTransfer_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    redeclare model HeatTransfer_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    p_a_start_shell=1e5 + 1010*9.81*(1.92405 - 3.146425), p_b_start_shell=1e5 + 1010*9.81*(1.92405 - 1.958975), p_a_start_tube=1e5 + 1010*9.81*(6.7992625 - 1.958975), p_b_start_tube=1e5 + 1010*9.81*(6.7992625 - 3.146425), T_a_start_shell=T_hot_start, T_b_start_shell=T_cold_start, T_a_start_tube=Ts_cooler[1], T_b_start_tube=T_upper_start, m_flow_a_start_shell=m_flow_start, m_flow_a_start_tube=m_flow_start)
    "Heat exchanger between the loops" annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-6,0})));
  Losses lossHotLower(redeclare package Medium = Medium, K=94.1, b=8000 - 64*0.66/0.0278638) annotation (Placement(transformation(extent={{25,-10},{15,0}})));
  Losses lossColdLower(redeclare package Medium = Medium, K=107.4, b=4000 - 64*0.69/0.0278638, c=93006.9) annotation (Placement(transformation(extent={{40,-85},{50,-75}})));
  Losses lossHotUpper(redeclare package Medium = Medium, K=33.45 + 400*r^2, b=4000 + 52000*r*0.0278638/0.0118364 - 64*1.8944/0.0278638) annotation (Placement(transformation(extent={{-60,65},{-70,75}})));
  Losses lossColdUpper(redeclare package Medium = Medium, K=66.1, b=4000 - 64*0.69/0.0278638, c=93006.9) annotation (Placement(transformation(extent={{-48,-35},{-42,-25}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tankUpper(redeclare package Medium = Medium, p=1.0e5, T=333.15, nPorts=1) annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tankLower(redeclare package Medium = Medium, p=1.0e5, T=333.15, nPorts=1) annotation (Placement(transformation(extent={{20,20},{40,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance lineUpper(redeclare package Medium = Medium, R=1e6) "To the upper tank. Joined to a volume, not between two pipes: there the solver stops when the small flow turns round" annotation (Placement(transformation(extent={{-80,80},{-60,100}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance lineLower(redeclare package Medium = Medium, R=1e6) "To the lower tank" annotation (Placement(transformation(extent={{40,20},{60,40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  parameter Real r=6.097763e-4/(12*1.100345693e-4) "Flow area of the pipe over that of the 12 tubes of the cooler, whose velocity its loss formula uses";
  parameter SI.Length L_lower=1.92405 + 3.146425 + 3.974465 "Length of the lower loop without the heat exchanger";
equation
  connect(heater.port_b, hotLower.port_a);
  connect(hotLower.port_b, lossHotLower.port_a);
  connect(lossHotLower.port_b, exchanger.port_a_shell);
  connect(exchanger.port_b_shell, coldLower.port_a);
  connect(coldLower.port_b, lossColdLower.port_a);
  connect(lossColdLower.port_b, heater.port_a);
  connect(tankLower.ports[1], lineLower.port_a);
  connect(lineLower.port_b, hotLower.fluidPorts[1]);
  connect(tubesIn.port_b, exchanger.port_a_tube);
  connect(exchanger.port_b_tube, tubesOut.port_a);
  connect(tubesOut.port_b, hotUpper.port_a);
  connect(hotUpper.port_b, lossHotUpper.port_a);
  connect(lossHotUpper.port_b, cooler.port_a);
  connect(cooler.port_b, coldUpper.port_a);
  connect(coldUpper.port_b, lossColdUpper.port_a);
  connect(lossColdUpper.port_b, tubesIn.port_a);
  connect(tankUpper.ports[1], lineUpper.port_a);
  connect(lineUpper.port_b, cooler.fluidPorts[1]);
  annotation (experiment(StopTime=125000, Interval=250, Tolerance=1e-7));
end CoupledLoops_NaturalCirculation;
