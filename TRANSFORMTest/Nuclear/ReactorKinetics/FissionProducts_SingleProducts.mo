within TRANSFORMTest.Nuclear.ReactorKinetics;
model FissionProducts_SingleProducts "Xenon and samarium of the record with 91 fission products build up in fresh fuel and peak after a shutdown"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q0=3e7 "Fission power before the shutdown";
  parameter SI.Volume V=1.7 "Fuel volume";
  parameter SI.Time t_off=20*86400 "Time of the shutdown";
  constant Integer iKr=8 "Index of Kr-85";
  constant Integer iXe=53 "Index of Xe-135";
  constant Integer iCs=55 "Index of Cs-133";
  constant Integer iSm=79 "Index of Sm-149";
  model Fuel "Fuel volume without fission products at the start"
    extends RK.Reactivity.FissionProducts(
      redeclare record Data = RK.Data.FissionProducts.fissionProducts_91_U235_Pu239,
      SigmaF_start=5,
      mCs_start=zeros(nC),
      traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  end Fuel;
  SI.Power Q=if time < t_off then Q0 else 0 "Fission power";
  Fuel U(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={1,0}, fissionTypes_start={{1,0},{1,0}}) "U-235, thermal";
  Fuel Pu(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={0,1}, fissionTypes_start={{0,1},{0,1}}, sigmasA_start=U.data.sigmasA_f)
    "Pu-239, fast";
  SI.Power Q_gamma=sum(U.data.w_far_decay .* U.lambdas .* U.mCs) "Heat of the gamma rays, U-235";
  SI.Power Q_beta=sum(U.data.w_near_decay .* U.lambdas .* U.mCs) "Heat of the electrons, U-235";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={U.mCs[iXe],U.mCs[iSm],U.mCs[iKr],U.mCs[iCs],Pu.mCs[iXe],Pu.mCs[iSm],Q_gamma,Q_beta,sum(U.mCs),sum(Pu.mCs)})
    "Atoms of Xe-135, Sm-149, Kr-85 and Cs-133 with U-235; of Xe-135 and Sm-149 with Pu-239; heat with U-235; all atoms with U-235 and with Pu-239"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=3456000, Interval=3600, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>fissionProducts_91_U235_Pu239</code>. A closed volume of fresh fuel gives 30 MW for 20 days and is then shut down. Xenon-135 then rises
for some hours, because more iodine-135 decays than xenon-135, and samarium-149 rises to a final value as promethium-149 decays.</p>
<p>x[1] to x[4]: atoms of Xe-135, Sm-149, Kr-85 and Cs-133 with thermal fission of U-235. x[5], x[6]: Xe-135 and Sm-149 with fast fission of Pu-239 and the
absorption cross-sections of a fast reactor. x[7], x[8]: heat of the gamma rays and of the electrons with U-235. x[9], x[10]: atoms of all products with U-235 and with
Pu-239.</p>
<p>Status: validated (reference: each decay chain calculated outside the library with the matrix exponential, from the cumulative yields of the IAEA table and the
half-lives, branches and cross-sections of ENDF/B-VIII.0 and JENDL-4.0, for the fast reactor of NEA/WPEC-17; x[7] five and twenty days after the
shutdown: all nuclides of ENDF/B-VIII.0). x[8], x[9] and x[10] regression-locked only.</p>
</html>"));
end FissionProducts_SingleProducts;
