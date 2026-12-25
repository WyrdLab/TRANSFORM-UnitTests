within TRANSFORMTest.Nuclear.ReactorKinetics;
model TraceSubstances_Absorption "Two absorbers in the fluid of two volumes with unequal power"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.Area sigmasA[2]={3840e-28,760e-28} "Absorption cross-sections";
  Real N[2,2]={{3e23*(1 + time/t_end),5e23},{1e24,2e24*(1 - 0.5*time/t_end)}} "Atoms, volumes in rows";
  TRANSFORM.Nuclear.ReactorKinetics.Reactivity.TraceSubstances absorbers(
    nV=2,
    nC=2,
    Qs_fission={2e8*(1 - 0.5*time/t_end),6e8},
    Vs={0.5,2},
    SigmaF_start=20,
    dSigmaF=2,
    nu_bar_start=2.5,
    dnu_bar=-0.1,
    w_f_start=3.1e-11,
    dw_f=1e-12,
    sigmasA_start=0.5*sigmasA,
    dsigmasA=0.5*sigmasA,
    mCs=N);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={absorbers.phi[1],absorbers.phi[2]*(1 + time/t_end),absorbers.mC_gens[1, 1],absorbers.mC_gens[1, 2],absorbers.mC_gens[2,
        2],absorbers.rhos[1, 1],absorbers.rhos[2, 1]*(1 + time/t_end),absorbers.rhos[2, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Nuclear.ReactorKinetics.Reactivity.TraceSubstances</code>: two absorbers in two volumes of 0.5 and 2 m3, with every
quantity given as a start value and a change.</p>
<p>x[1], x[2]: neutron flux of the two volumes. x[3], x[4], x[5]: loss of atoms. x[6], x[7], x[8]: reactivity. x[2] and x[7] are multiplied by a factor that rises
from 1 to 2.</p>
<p>Status: validated (reference: flux from the power, absorption rate, and absorption over neutrons from fission, by hand).</p>
</html>"));
end TraceSubstances_Absorption;
