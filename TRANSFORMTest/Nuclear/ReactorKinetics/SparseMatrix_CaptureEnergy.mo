within TRANSFORMTest.Nuclear.ReactorKinetics;
model SparseMatrix_CaptureEnergy "Kinetics of flowing fuel whose neutron captures release energy, driven by a neutron source"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter Integer nV=2 "# of volumes";
  parameter SI.Power Q0=1e8 "Fission power at the start";
  parameter Real MeV=1.6022e-13;
  parameter Real n0[nV,10]={{0,0,0,0,0,0,0,0,6e20,2e25},{0,0,0,0,0,0,0,0,1e20,3e25}} "No precursors; Xe-135 and U-235, with more xenon per fuel atom in the first volume";
  RK.SparseMatrix.PointKinetics_L1_atomBased_external_sparseMatrix kinetics(
    nV=nV,
    Q_nominal=Q0,
    Lambda_start=1e-3,
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    N_external=2e17,
    SF_Q_fission={0.3,0.7},
    mCs_all=n,
    redeclare model Reactivity = RK.SparseMatrix.Reactivity.Isotopes.Distributed.Isotopes_external_sparseMatrix (
      redeclare record Data = RK.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU (w_c=MeV*{0,0,60,20})));
  Real n[nV,10](start=n0, each fixed=true, each nominal=1e18) "Atoms in each volume, balanced here";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={kinetics.Q_fission,kinetics.w_f_nu_bar,n[1, 6],n[2, 6],n[2, 3],kinetics.mC_gens_all[1, 10]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(n) = kinetics.mC_gens_all;
  annotation (experiment(StopTime=30, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the energy <code>w_c</code> of the neutron captures in <code>PointKinetics_L1_atomBased_external_sparseMatrix</code>. Two volumes are kept
below criticality by xenon and driven by a neutron source; there are no precursors at the start. A capture releases 20 MeV in U-235 and 60 MeV in Xe-135. The values are chosen large,
so that the energy per fission neutron is 12 % higher than without them and differs between the volumes.</p>
<p>x[1]: fission power, with the energy of the captures. x[2]: energy per fission neutron of both volumes together. x[3], x[4]: atoms of the sixth precursor group in each volume. x[5]: atoms of the third
in the second volume. x[6]: loss of U-235 in the first volume.</p>
<p>Status: validated (reference: neutrons, precursors and isotopes counted in atoms, with the power calculated from the neutrons, integrated with scipy).</p>
</html>"));
end SparseMatrix_CaptureEnergy;
