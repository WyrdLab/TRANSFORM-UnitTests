within TRANSFORMTest.Experiments;
model MoltenSalt_PumpStartStop "Delayed neutrons drift out of the core when the fuel pump of the Molten Salt Reactor Experiment starts and stops"
  extends TRANSFORM.Icons.Example;
  record Precursors "Delayed neutrons of the report, Table 2: decay constants and effective fractions"
    extends TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.PartialPrecursorGroup_betas(
      extraPropertiesNames={"group1","group2","group3","group4","group5","group6"},
      lambdas={0.0124,0.0305,0.1114,0.3013,1.140,3.010},
      betas={2.23e-4,14.57e-4,13.07e-4,26.28e-4,7.66e-4,2.80e-4},
      Beta=66.61e-4);
  end Precursors;
  model Circuit "Fuel circuit at a constant temperature, with the reactor held critical by its control rod"
    package Medium = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi (
      extraPropertiesNames={"group1","group2","group3","group4","group5","group6"}, C_nominal=fill(1e6, 6));
    import Modelica.Fluid.Types.Dynamics;
    parameter SI.VolumeFlowRate V_flow=0.0757 "Flow at full pump speed, 1200 gallons per minute";
    parameter SI.Time taus[:] "Time that the salt stays in each part of the core at full flow";
    parameter Real shares[size(taus, 1)] "Share of the fissions in each part of the core";
    parameter SI.Time tau_loop "Time in the rest of the circuit";
    parameter Boolean use_worth=false "= true to let a neutron count as much as the flux where it is born, false to count all the same";
    parameter Integer nPart=5 "Volumes in each part of the core";
    parameter Integer nLoop=12 "Volumes in the rest of the circuit";
    parameter Real speed_min=1e-3 "Flow left when the pump stands still, over full flow; at exactly zero the solver does not get on";
    parameter SI.Area A=0.1 "Cross section; only the volume counts";
    parameter SI.Length D_h=0.0158 "Hydraulic diameter of the fuel channels. With a wide pipe there is next to no friction, and the flow at rest is undetermined";
    parameter SI.Temperature T=922 "Temperature of the salt";
    final parameter Integer nCore=nPart*size(taus, 1);
    parameter Real Cs_start[nCore,6]={{kinetics.betas_start[j]/kinetics.lambdas_start[j]*kinetics.nu_bar_start*kinetics.Q_nominal/kinetics.w_f_start*shares[div(i - 1, nPart) + 1]
        /(V_flow*taus[div(i - 1, nPart) + 1]*Medium.density_pTX(1.5e5, T, Medium.X_default)) for j in 1:6} for i in 1:nCore} "Precursors per kg of salt at rest: as many decay as are made";
    input Real speed "Flow over full flow";
    Real loss=kinetics.Beta - sum(kinetics.lambdas[j]*sum(kinetics.weights_importance .* core.mCs[:, j]) for j in 1:6)*kinetics.w_f_start/(kinetics.nu_bar_start*kinetics.Q_nominal)
      "Reactivity that the rod has to add to hold the power";
    Real Q_ratio=kinetics.Q_fission/kinetics.Q_nominal "Power over its start value; 1 while the rod holds the reactor critical";
    TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_atomBased_external kinetics(
      nV=nCore, Q_nominal=10, Lambda_start=2.6e-4,
      redeclare record Data = Precursors,
      SF_Q_fission={shares[div(i - 1, nPart) + 1]/nPart for i in 1:nCore},
      SF_importance={if use_worth then shares[div(i - 1, nPart) + 1]/taus[div(i - 1, nPart) + 1] else 1 for i in 1:nCore},
      energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
      Vs=core.Vs, mCs=core.mCs, rho_input=loss) "Point kinetics with the precursors of the core volumes";
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface core(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
          nV=nCore, dimensions=fill(D_h, nCore), crossAreas=fill(A, nCore), perimeters=fill(1.1, nCore),
          dlengths={V_flow*taus[div(i - 1, nPart) + 1]/nPart/A for i in 1:nCore}),
      redeclare model InternalTraceGen = TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.GenericTraceGeneration (mC_gens=kinetics.mC_gens),
      useLumpedPressure=true, T_a_start=T, m_flow_a_start=0,
      traceDynamics=Dynamics.FixedInitial, Cs_start=Cs_start) "Parts of the core, one after the other" annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface piping(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
          nV=nLoop, dimensions=fill(D_h, nLoop), crossAreas=fill(A, nLoop), perimeters=fill(1.1, nLoop),
          dlengths=fill(V_flow*tau_loop/nLoop/A, nLoop)),
      redeclare model InternalTraceGen = TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.GenericTraceGeneration (
            mC_gens={{-kinetics.lambdas[j]*piping.mCs[i, j] for j in 1:6} for i in 1:nLoop}),
      useLumpedPressure=true, T_a_start=T, m_flow_a_start=0,
      traceDynamics=Dynamics.FixedInitial) "Rest of the circuit" annotation (Placement(transformation(extent={{0,-10},{20,10}})));
    TRANSFORM.Fluid.Machines.Pump_SimpleMassFlow pump(redeclare package Medium = Medium, use_input=true) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT pressure(redeclare package Medium = Medium, p=1.5e5, T=T, nPorts=1) annotation (Placement(transformation(extent={{0,30},{20,50}})));
  equation
    pump.in_m_flow = max(speed, speed_min)*V_flow*Medium.density_pTX(1.5e5, T, Medium.X_default);
    connect(core.port_b, piping.port_a);
    connect(piping.port_b, pump.port_a);
    connect(pump.port_b, core.port_a);
    connect(pressure.ports[1], pump.port_a);
  end Circuit;
  parameter SI.Time t_on=10 "Start of the pump";
  parameter SI.Time t_off=510 "Stop of the pump";
  Modelica.Blocks.Sources.CombiTimeTable speed(
    table=[0,0; t_on,0; t_on + 0.2,0.2; t_on + 0.4,0.44; t_on + 0.6,0.63; t_on + 0.8,0.82; t_on + 1,1; t_off,1; t_off + 1,0.57; t_off + 2,0.355; t_off + 3,0.26; t_off + 4,0.2; t_off + 5,0.16;
        t_off + 6,0.13; t_off + 7,0.1; t_off + 8,0.085; t_off + 9,0.065; t_off + 10,0.05; t_off + 11,0.03; t_off + 12,0; t_off + 200,0]) "Measured speed of the fuel pump";
  Circuit channels(taus={8.46}, shares={1}, tau_loop=16.73, nPart=12, nLoop=20, speed=speed.y[1]) "Core: only the graphite with its fuel channels";
  Circuit vessel(taus={4.58,8.46,4.24}, shares={0.03,0.91,0.06}, tau_loop=7.91, speed=speed.y[1]) "Core: lower plenum, channels, upper plenum";
  Circuit vesselWorth(use_worth=true, taus={4.58,8.46,4.24}, shares={0.03,0.91,0.06}, tau_loop=7.91, speed=speed.y[1]) "The same core; a neutron counts as much as the flux where it is born";
  discrete Real loss_before[2](each start=1, each fixed=true) "Reactivity just before the pump stops: channels, vessel";
  Real share_channels=if time > t_off - 1 then channels.loss/loss_before[1] else 0 "After the stop: reactivity over its value before, core = channels";
  Real share_vessel=if time > t_off - 1 then vessel.loss/loss_before[2] else 0 "After the stop: reactivity over its value before, core = channels and plenums";
equation
  when time > t_off - 1 then
    loss_before = {channels.loss,vessel.loss};
  end when;
  annotation (experiment(StopTime=580, Interval=0.5, Tolerance=1e-6));
end MoltenSalt_PumpStartStop;
