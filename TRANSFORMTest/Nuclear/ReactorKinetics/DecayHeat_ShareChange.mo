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
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={kinetics.Q_decay/Q,kinetics.Q_total/Q})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=6e6, Interval=1e4, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PointKinetics_L1_powerBased</code> with the decay heat of the standard. The shares of the fissions go from 90 % U-235 and 10 % U-238 to 20 % U-235, 20 % U-238, 50 % Pu-239 and 10 % Pu-241
in 4e6 s at constant power; at 5e6 s the fission stops.</p>
<p>x[1]: decay heat, x[2]: fission power with decay heat, both over the fission power before the shutdown.</p>
<p>Status: validated (reference: exact solution of the balance of each group, calculated outside Modelica).</p>
</html>"));
end DecayHeat_ShareChange;
