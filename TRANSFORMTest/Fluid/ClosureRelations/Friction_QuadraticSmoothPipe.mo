within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_QuadraticSmoothPipe "Quadratic friction law in smooth pipes: the loss rises with the flow everywhere"
  extends TRANSFORM.Icons.Example;
  package Law = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL;
  constant Integer n=700 "Steps in Reynolds number";
  parameter SI.Length D=0.05 "Diameter";
  parameter SI.Length L=10 "Length";
  parameter SI.DynamicViscosity mu=1e-3 "Viscosity";
  parameter Real Delta[3]={1e-6,1e-3,1e-3} "Relative roughness";
  parameter SI.ReynoldsNumber Re_turbulent[3]={4000,2300,4000} "Start of the quadratic law where the loss rises";
  final parameter SI.Area A=Modelica.Constants.pi*D^2/4;
  parameter Law.dp_IN_con IN_con[3](each length=L, each diameter_a=D, each diameter_b=D, each crossArea_a=A, each crossArea_b=A, roughness_a=Delta*D, roughness_b=Delta*D, Re_turbulent=Re_turbulent);
  parameter Law.dp_IN_var IN_var(rho_a=1000, rho_b=1000, mu_a=mu, mu_b=mu);
  SI.ReynoldsNumber Re=1000 + 7000*time "Swept Reynolds number";
  SI.Pressure dp[3]={Law.dp_DP_staticHead(IN_con[i], IN_var, Re*A*mu/D, 1e-4, 0) for i in 1:3} "Pressure loss from the flow";
  Real Re_dp[2]={Law.dp_MFLOW_staticHead(IN_con[i], IN_var, 2 + 8*time, 1e-3, 0)*D/(A*mu) for i in 1:2} "Reynolds number from a loss of 2 to 10 Pa";
  parameter SI.Pressure dps[2,n + 1]={{Law.dp_DP_staticHead(IN_con[i], IN_var, (1000 + 7000*k/n)*A*mu/D, 1e-4, 0) for k in 0:n} for i in 1:2};
  parameter Real rise[2]={sum({max(0, dps[i, k + 1] - dps[i, k]) for k in 1:n})/(dps[i, n + 1] - dps[i, 1]) for i in 1:2}
    "Sum of all rises over the whole rise: 1 if the loss never falls";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={dp[1],dp[2],dp[3],Re_dp[1],Re_dp[2],sum(rise)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>LaminarAndQuadraticTurbulent_MSL</code> in pipes with a relative roughness of 1e-6 (<code>Re_turbulent = 4000</code>) and 1e-3 (2300). At these Reynolds numbers the
quadratic loss is below or close to the laminar loss, so that the quadratic law must start later, at 6238 and 2785. In the third pipe (1e-3, 4000) the loss rises anyway.</p>
<p>x[1] to x[3]: pressure loss at a Reynolds number that rises from 1000 to 8000. x[4], x[5]: Reynolds number of the first two pipes at a loss that rises from 2 to 10 Pa.
x[6]: sum of all rises over the whole rise for the first two pipes, 2 if the loss never falls.</p>
<p>Status: validated (reference: laws of Hagen and Poiseuille and of fully rough pipes, and the lowest cubic polynomial between them that rises everywhere, calculated outside Modelica).</p>
</html>"));
end Friction_QuadraticSmoothPipe;
