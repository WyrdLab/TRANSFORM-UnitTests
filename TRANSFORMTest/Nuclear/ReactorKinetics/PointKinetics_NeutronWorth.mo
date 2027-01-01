within TRANSFORMTest.Nuclear.ReactorKinetics;
model PointKinetics_NeutronWorth
  "Precursors that flow through three volumes whose neutrons are worth different amounts: power after the flow starts"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q0=1e3 "Fission power at the start";
  parameter SI.Time t_flow=5 "Start of the flow";
  parameter Real SF[3]={0.2,0.5,0.3} "Share of the power in each volume";
  parameter SI.Time taus[3]={2,3,1.5} "Time in each volume";
  parameter SI.Time tau_loop=10 "Time outside the core";
  parameter Real r_Xe[3]={0.02,0.005,0.01} "Neutrons that xenon-135 absorbs in each volume over those from fission there";
  parameter Real rho_list=0.042266 "Reactivity from outside that makes up for the xenon-135 of the model with a list of isotopes at the start";
  parameter Real n_i0[3,4]={{0,0,3e21,2e25},{0,0,2e20,3e25},{0,0,1e21,4e25}} "Te-135, I-135, Xe-135 and U-235, which stay in place";
  RK.PointKinetics_L1_atomBased_external kinetics(
    nV=3,
    Q_nominal=Q0,
    Lambda_start=2e-4,
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    Vs=fill(1, 3),
    SF_Q_fission=SF,
    SF_importance={0.4,1.6,0.7},
    rho_input=0.4*0.2*0.02/1.09 + 1.6*0.5*0.005/1.09 + 0.7*0.3*0.01/1.09,
    redeclare record Data_FP = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    mCs_FP={{0,0,2.4*r_Xe[i]/2.6e-22} for i in 1:3},
    mCs=n) "The rod makes up for the xenon";
  RK.PointKinetics_L1_atomBased_external kineticsSource(
    nV=3,
    Q_nominal=Q0,
    Lambda_start=2e-4,
    energyDynamics=TRANSFORM.Types.Dynamics.SteadyState,
    Vs=fill(1, 3),
    SF_Q_fission=SF,
    SF_importance={2,8,3.5},
    N_external=1e11,
    rho_input=-0.01,
    mCs=n) "Steady balance of a core below critical, with the precursors of the first model and a neutron source";
  RK.SparseMatrix.PointKinetics_L1_atomBased_external_sparseMatrix kineticsList(
    nV=3,
    Q_nominal=Q0,
    Lambda_start=2e-4,
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    rho_input=rho_list,
    SF_Q_fission=SF,
    SF_importance={3,8,2},
    mCs_all={cat(1, n_l[i, :], n_i[i, :]) for i in 1:3},
    redeclare model Reactivity = RK.SparseMatrix.Reactivity.Isotopes.Distributed.Isotopes_external_sparseMatrix (
      redeclare record Data = RK.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU (w_c=1.6022e-13*{0,0,60,20})));
  Real flowing=if time < t_flow then 0 else 1 "Flow over its full value";
  Real n[3,6](each nominal=1e10) "Precursors in each volume";
  Real n_loop[6](each start=0, each fixed=true, each nominal=1e10) "Precursors outside the core";
  Real n_l[3,6](each nominal=1e10) "Precursors in each volume, model with a list of isotopes";
  Real n_l_loop[6](each start=0, each fixed=true, each nominal=1e10) "The same outside the core";
  Real n_i[3,4](start=n_i0, each fixed=true, each nominal=1e20) "Isotopes in each volume";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={kinetics.Q_fission/Q0,kineticsList.Q_fission/Q0,kinetics.weights_importance[1],kineticsList.weights_importance[3],kineticsSource.Q_fission/Q0})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  n = {kinetics.betas_start[:]*2.4/(200e6*1.6022e-19)*Q0*SF[i] ./ kinetics.lambdas_start for i in 1:3};
  n_l = {kineticsList.betas_start[:]/kineticsList.ws_f_nu_bar[i]*Q0*SF[i] ./ kineticsList.lambdas_start for i in 1:3};
equation
  for i in 1:3 loop
    der(n[i, :]) = kinetics.mC_gens[i, :] + flowing*((if i == 1 then n_loop/tau_loop else n[max(i - 1, 1), :]/taus[max(i - 1, 1)]) - n[i, :]/taus[i]);
    der(n_l[i, :]) = kineticsList.mC_gens_all[i, 1:6] + flowing*((if i == 1 then n_l_loop/tau_loop else n_l[max(i - 1, 1), :]/taus[max(i - 1, 1)]) - n_l[i, :]/taus[i]);
    der(n_i[i, :]) = kineticsList.mC_gens_all[i, 7:10];
  end for;
  der(n_loop) = flowing*(n[3, :]/taus[3] - n_loop/tau_loop) - kinetics.lambdas .* n_loop;
  der(n_l_loop) = flowing*(n_l[3, :]/taus[3] - n_l_loop/tau_loop) - kineticsList.lambdas .* n_l_loop;
  annotation (experiment(StopTime=40, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SF_importance</code> of <code>PointKinetics_L1_atomBased_external</code> and
<code>PointKinetics_L1_atomBased_external_sparseMatrix</code>. Three mixed volumes in a row are the core, a fourth is the rest of the circuit. Until 5 s nothing flows:
each volume keeps its own precursors, and the power stays where it is, whatever the neutrons are worth. Then the flow starts, the precursors move, and the power falls.
The volumes hold xenon-135, and the reactivity from outside makes up for it.
In the model with a list of isotopes, captures in xenon-135 and uranium-235 release energy, so that the energy per fission neutron differs between the volumes by up to 17 %; as xenon decays
there, the power rises by 0.09 % before the flow starts.</p>
<p>x[1], x[2]: fission power over that at the start, without and with a list of isotopes. x[3], x[4]: weight of the delayed neutrons of the first and of the third volume. x[5]: fission power of a third model without a power
balance over time, below critical with a neutron source, with the precursors of the first.</p>
<p>Status: validated (reference: neutrons counted with their worth and precursors balanced in atoms, written separately and integrated with scipy).</p>
</html>"));
end PointKinetics_NeutronWorth;
