within TRANSFORMTest.Nuclear.ReactorKinetics;
model PointKinetics_Inhour
  "Point kinetics with six groups of precursors after a step of reactivity: power against the exact solution"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Power Q0=3e9 "Fission power before the step";
  parameter Real rho_up=0.0025 "Step up";
  parameter Real rho_down=-0.005 "Step down";
  parameter Integer nV=4 "# of volumes of the atom-based models";
  parameter Real nP=7 "# of parallel channels";
  parameter Real SF[nV]={0.1,0.3,0.4,0.2} "Share of the power in each volume";
  parameter SI.Volume V[nV]={0.01,0.02,0.005,0.01} "Fuel volume in one channel";
  RK.PointKinetics_L1_powerBased up(
    Q_nominal=Q0,
    rho_input=rho_up,
    energyDynamics=Dynamics.FixedInitial);
  RK.PointKinetics_L1_powerBased down(
    Q_nominal=Q0,
    rho_input=rho_down,
    energyDynamics=Dynamics.FixedInitial);
  RK.PointKinetics_L1_atomBased_external upAtoms(
    nV=nV,
    Vs=V*nP,
    SF_Q_fission=SF,
    mCs=n_up*nP,
    rho_input=rho_up,
    Q_nominal=Q0,
    energyDynamics=Dynamics.FixedInitial);
  RK.PointKinetics_L1_atomBased_external downAtoms(
    nV=nV,
    Vs=V*nP,
    SF_Q_fission=SF,
    mCs=n_down*nP,
    rho_input=rho_down,
    Q_nominal=Q0,
    energyDynamics=Dynamics.FixedInitial);
  parameter Real n0[nV,6]={{upAtoms.data.alphas[j]*upAtoms.data.Beta*upAtoms.nu_bar_start/upAtoms.w_f_start*Q0*SF[i]/upAtoms.data.lambdas[j]/nP
      for j in 1:6} for i in 1:nV} "Precursors in one channel before the step";
  Real n_up[nV,6](start=n0, each fixed=true, each nominal=1e18) "Precursors in one channel, step up";
  Real n_down[nV,6](start=n0, each fixed=true, each nominal=1e18) "Precursors in one channel, step down";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={up.Q_fission,down.Q_fission,upAtoms.Q_fission,downAtoms.Q_fission}/Q0)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(n_up) = upAtoms.mC_gens/nP;
  der(n_down) = downAtoms.mC_gens/nP;
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PointKinetics_L1_powerBased</code> and <code>PointKinetics_L1_atomBased_external</code> with the six precursor
groups of the TRACE default and a prompt generation time of 1e-5 s: at time 0 the reactivity steps from 0 to +0.0025 and to -0.005. In the
atom-based models the precursors are balanced here, in four volumes of seven parallel channels.</p>
<p>Fission power over that before the step. x[1], x[2]: step up and down, power-based. x[3], x[4]: the same, atom-based.</p>
<p>Status: validated (reference: the seven roots of the inhour equation with their amplitudes, calculated outside the library).</p>
</html>"));
end PointKinetics_Inhour;
