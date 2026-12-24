within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_StaticHead
  "Friction plus static head: pressure drop from flow and flow from pressure drop, two friction laws, rising and falling pipes"
  extends TRANSFORM.Icons.Example;
  import Q = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL;
  import R = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
  parameter Q.dp_IN_con pipe(diameter_a=0.048, diameter_b=0.052, length=10, roughness_a=1e-4, roughness_b=2e-4);
  parameter Q.dp_IN_var water(rho_a=998, rho_b=970, mu_a=1e-3, mu_b=3.5e-4) "Port b hot";
  parameter Q.dp_IN_var oil(rho_a=870, rho_b=860, mu_a=0.05, mu_b=0.03) "Port b hot";
  parameter R.dp_IN_con path(diameter_a=0.03, diameter_b=0.05, crossArea_a=0.002, crossArea_b=0.003, A=2, B=63.28, C=0.25) "Blasius and a form loss of 2";
  parameter R.dp_IN_var water_R(rho_a=998, rho_b=970, mu_a=1e-3, mu_b=3.5e-4);
  parameter Real rise(unit="m2/s2")=Modelica.Constants.g_n*3;
  parameter Real fall(unit="m2/s2")=-Modelica.Constants.g_n*2;
  SI.MassFlowRate m_flow=-2 + 5*time "Reverses at 0.4 s";
  SI.Pressure dp=(-1 + 2.5*time)*4e4 "Reverses at 0.4 s";
  Real X=1e4*(1 + 1e6*time^2) "Modified loss coefficient times Re^2";
  Real Re=R.Internal.Re_of_fLDplusK_Re2(X, 2, 63.28, 0.25);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={
        Q.dp_DP_staticHead(pipe, water, m_flow, 0.01, rise),
        Q.dp_MFLOW_staticHead(pipe, water, dp, 1, rise),
        Q.dp_DP_staticHead(pipe, oil, m_flow, 0.01, fall),
        Q.dp_MFLOW_staticHead(pipe, oil, 0.1*dp - 17e3, 1, fall),
        R.dp_DP_staticHead(path, water_R, m_flow, 0.01, rise),
        R.dp_MFLOW_staticHead(path, water_R, dp, 1, fall),
        der(Re),
        R.Internal.Re_of_fLDplusK_Re2_der(X, 0.5, 640, 1, 3e6),
        R.Internal.Re_of_fLDplusK_Re2_der(0, 0.5, 640, 1, 3e6*(1 + time))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions with static head of <code>LaminarAndQuadraticTurbulent_MSL</code> and
<code>LaminarTurbulent_ReynoldsRelation</code>. The flow (-2 to 3 kg/s) and the pressure difference (-40 to 60 kPa) reverse at 0.4 s; density and
viscosity differ at the two ends.</p>
<p>x[1], x[2]: pressure drop and mass flow rate of water in a rough pipe of 50 mm and 10 m that rises by 3 m. x[3], x[4]: the same of oil in laminar
flow, falling by 2 m, with a tenth of the pressure difference less 17 kPa. x[5], x[6]: pressure drop, rising, and mass flow rate, falling, of a flow path with
the friction of Blasius and a form loss of 2. x[7]: rate of change of the Reynolds number that belongs to a rising loss. x[8], x[9]: the derivative
function for laminar flow with a form loss, in flow and at rest.</p>
<p>Status: validated (reference: laws of Hagen and Poiseuille, of Blasius and of fully rough pipes plus the weight of the fluid that enters, by hand;
derivatives from roots found numerically).</p>
</html>"));
end Friction_StaticHead;
