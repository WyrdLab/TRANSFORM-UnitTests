within TRANSFORMTest.Nuclear.ReactorKinetics;
model DecayHeat_ShareChange "Decay heat of a reactor in which plutonium replaces uranium, then after its shutdown"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q=1e8 "Fission power before the shutdown";
  RK.Data.DecayHeat.decayHeat_94_ANS data_end(fissions={0.2,0.2,0.5,0.1}, captures=0.8);
  Real y=max(0, min(1, time/4e6)) "Progress from the shares at the start to those at the end";
  RK.PointKinetics_L1_powerBased kinetics(
    Q_nominal=Q,
    specifyPower=true,
    Q_fission_start=Q,
    Q_fission_input=if time < 5e6 then Q else 0,
    redeclare record Data_DH = RK.Data.DecayHeat.decayHeat_94_ANS (fissions={0.9,0.1,0,0}, captures=0.6),
    defs_dh=y*(data_end.efs - kinetics.data_DH.efs),
    w_f_start=kinetics.data_DH.w_f,
    dw_f=1/((1 - y)/kinetics.w_f_start + y/data_end.w_f) - kinetics.w_f_start,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  RK.PointKinetics_L1_powerBased afterHistory(
    Q_nominal=Q,
    specifyPower=true,
    Q_fission_start=0,
    Q_fission_input=0,
    redeclare record Data_DH = RK.Data.DecayHeat.decayHeat_94_ANS (fissions={2,2,5,1}, captures=0.8),
    use_history=true,
    history=[0,Q; 3e7,Q; 3e7,0],
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={kinetics.Q_decay/Q,afterHistory.Q_decay/Q,kinetics.fissionProducts.w_f/1.602176634e-13})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=6e6, Interval=1e4, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PointKinetics_L1_powerBased</code> with the decay heat of the standard. The shares of the fissions go from 90 % U-235 and 10 % U-238 to 20 % U-235, 20 % U-238, 50 % Pu-239 and 10 % Pu-241
in 4e6 s at constant power; at 5e6 s the fission stops.</p>
<p>A second reactor starts at its shutdown after 3e7 s of operation, given with <code>use_history</code>. Its fuel is that at the end of the first; the shares are given as 2 to 2 to 5 to 1. Some groups of Pu-241 are negative.</p>
<p>x[1]: decay heat of the first reactor, x[2]: of the second, both over the fission power before the shutdown. x[3]: energy of a fission in the first reactor without the decay heat [MeV].</p>
<p>Status: validated (reference: exact solution of the balance of each group, calculated outside Modelica).</p>
</html>"));
end DecayHeat_ShareChange;
