within TRANSFORMTest.Nuclear.ReactorKinetics;
model FissionProducts_LongChain "Equilibrium of twelve fission products in a row, at a rising power"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter Integer nC=12 "# of products in the chain";
  parameter SI.Time t_end=1 "Length of the run";
  parameter Real lambda[nC]={1e-3*(1 + 0.25*j) for j in 1:nC} "Decay constant of each product, 1/s";
  parameter Real sigma[nC]={if mod(j, 4) == 0 then 2e-22 else 0 for j in 1:nC} "Absorption cross-section of each product, m2";
  parameter Real w_f=3.2e-11 "Energy per fission, J";
  parameter Real SigmaF=20 "Macroscopic fission cross-section, 1/m";
  parameter Real V=0.5 "Fuel volume, m3";
  parameter Real sigmaF=500e-28 "Microscopic fission cross-section, m2";
  parameter Real yield=0.05 "Atoms of the first product per fission";
  SI.Power Q=1e8*(1 + time/t_end) "Fission power";
  Real dense[nC]=RK.Functions.Initial_FissionProducts(
      nC=nC,
      nFS=1,
      nT=1,
      parents={{if i == j + 1 then 1 else 0 for j in 1:nC} for i in 1:nC},
      w_f_start=w_f,
      SigmaF_start=SigmaF,
      sigmasA_start=sigma,
      fissionYields_start={{{if j == 1 then yield else 0 for k in 1:1} for i in 1:1} for j in 1:nC},
      lambdas_start=lambda,
      mCs_guess=fill(1e10, nC),
      Qs_fission_start=Q,
      Vs_start=V) "Atoms of each product";
  Real reversed[nC + 1]=RK.SparseMatrix.Functions.Initial_FissionProducts(
      nC=nC + 1,
      phi=Q/(w_f*SigmaF*V),
      lambdas=cat(1, {0}, {lambda[nC + 1 - j] for j in 1:nC}),
      l_lambdas_col={j + 2 for j in 1:nC - 1},
      l_lambdas_count=cat(1, {0}, fill(1, nC - 1), {0}),
      l_lambdas={lambda[nC - j] for j in 1:nC - 1},
      sigmasA=cat(1, {600e-28}, {sigma[nC + 1 - j] for j in 1:nC}),
      f_sigmasA_col={1},
      f_sigmasA_count=cat(1, fill(0, nC), {1}),
      f_sigmasA={yield*sigmaF},
      mCs_guess=cat(1, {SigmaF*V/sigmaF}, fill(1e10, nC)),
      i_noGen={1}) "The fuel, then the same chain with the last product first";
  Real sparse[nC + 1]=RK.SparseMatrix.Functions.Initial_FissionProducts(
      nC=nC + 1,
      phi=Q/(w_f*SigmaF*V),
      lambdas=cat(1, lambda, {0}),
      l_lambdas_col={j for j in 1:nC - 1},
      l_lambdas_count=cat(1, {0}, fill(1, nC - 1), {0}),
      l_lambdas={lambda[j] for j in 1:nC - 1},
      sigmasA=cat(1, sigma, {600e-28}),
      f_sigmasA_col={nC + 1},
      f_sigmasA_count=cat(1, {1}, fill(0, nC)),
      f_sigmasA={yield*sigmaF},
      mCs_guess=cat(1, fill(1e10, nC), {SigmaF*V/sigmaF}),
      i_noGen={nC + 1}) "The chain with the first product first, then the fuel";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={dense[4],dense[11],dense[12],reversed[10],reversed[3],reversed[2],sparse[4],sparse[11],sparse[12]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the two functions <code>Initial_FissionProducts</code>, of <code>ReactorKinetics.Functions</code> and of <code>SparseMatrix.Functions</code>, with a
chain of twelve products of which every fourth also absorbs neutrons. Only the first is made by fission. The second function gets the list in two orders: the fuel
first and the products in reverse order, and the products in their order with the fuel last.</p>
<p>x[1], x[2], x[3]: atoms of the products 4, 11 and 12 from the first function. x[4], x[5], x[6]: the same from the second, with the fuel first. x[7], x[8], x[9]:
with the fuel last.</p>
<p>Status: validated (reference: the equilibrium of the Bateman equations with loss by absorption, by hand).</p>
</html>"));
end FissionProducts_LongChain;
