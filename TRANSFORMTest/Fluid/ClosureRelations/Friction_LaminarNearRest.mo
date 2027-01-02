within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_LaminarNearRest "Laminar flow close to rest in level pipes, four friction laws, flow from pressure drop and pressure drop from flow"
  extends TRANSFORM.Icons.Example;
  import M = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_MSLDetailed;
  import Q = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL;
  import R = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
  import T = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed;
  parameter SI.Length D=0.02 "Diameter of the pipes";
  parameter SI.Length L=0.05 "Length of the pipes with liquid";
  parameter SI.Length L_gas=0.5 "Length of the pipes with gas";
  parameter SI.Length e=1e-6 "Roughness";
  parameter SI.Density rho=996 "Density of the liquid";
  parameter SI.Density rho_gas=5 "Density of the gas at port a";
  parameter SI.DynamicViscosity mu_gas=2e-5 "Viscosity of the gas at port a";
  parameter SI.PressureDifference dp_small=0.1 "Half width of the smooth range around rest, pressure drop";
  parameter SI.MassFlowRate m_flow_small=2e-5 "Half width of the smooth range around rest, flow";
  parameter Real d=0.005 "Viscosity of the liquid at port b is lower by this share";
  parameter Real Re_M=(745*exp(1))^0.97 "End of laminar flow in LaminarTurbulent_MSLDetailed";
  parameter Real Re_Q=745*exp(1) "End of laminar flow in LaminarAndQuadraticTurbulent_MSL";
  parameter Real Re_R=2e-4 "Flow with little influence of the form loss";
  Real k=1 + 1e-5*(2*time - 0.5) "Reynolds number over the end of laminar flow, at the edge of the smooth range";
  SI.DynamicViscosity mu_M=sqrt(D^3*rho*dp_small/(32*L*Re_M*k))/(1 - d) "Viscosity at port a";
  SI.DynamicViscosity mu_Q=sqrt(D^3*rho*dp_small/(32*L*Re_Q*k))/(1 - d) "Viscosity at port a";
  SI.DynamicViscosity mu_R=sqrt(D^3*rho*dp_small/(32*L*Re_R*k))/(1 - d) "Viscosity at port a";
  SI.PressureDifference dp=dp_small*(0.02 + 0.16*time);
  Real d_gas=0.01*time "Viscosity of the gas at port b is lower by this share, density higher by a tenth of it";
  SI.MassFlowRate m_flow=m_flow_small*(-0.9 + 1.8*time);
  parameter SI.Length D_eq=0.01 "Diameter of the pipe with equal ends";
  parameter SI.Length L_eq=1 "Length of the pipe with equal ends";
  SI.DynamicViscosity mu_eq=5e-3*(1 + time) "Viscosity at both ends, equal up to rounding";
  SI.MassFlowRate m_flow_eq=m_flow_small*(0.3 + 0.4*time);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={
        1e3*M.dp_MFLOW_staticHead(M.dp_IN_con(diameter_a=D, diameter_b=D, length=L, roughness_a=e, roughness_b=e), M.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_M, mu_b=mu_M*(1 - d)), dp, dp_small, 0),
        1e3*Q.dp_MFLOW_staticHead(Q.dp_IN_con(diameter_a=D, diameter_b=D, length=L, roughness_a=e, roughness_b=e), Q.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_Q, mu_b=mu_Q*(1 - d)), dp, dp_small, 0),
        1e6*R.dp_MFLOW_staticHead(R.dp_IN_con(diameter_a=D, diameter_b=D, A=2, B=64*L/D, C=1), R.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_R, mu_b=mu_R*(1 - d)), dp, dp_small, 0),
        1e3*T.dp_MFLOW_staticHead(T.dp_IN_con(diameter_a=D, diameter_b=D, length=L, roughness_a=e, roughness_b=e), T.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_M, mu_b=mu_M*(1 - d),
          rho_lsat_a=rho, rho_lsat_b=rho, rho_vsat_a=rho, rho_vsat_b=rho, mu_lsat_a=mu_M, mu_lsat_b=mu_M, mu_vsat_a=mu_M, mu_vsat_b=mu_M, x_abs_a=0, x_abs_b=0), dp, dp_small, 0),
        1e3*M.dp_DP_staticHead(M.dp_IN_con(diameter_a=D, diameter_b=D, length=L_gas), M.dp_IN_var(rho_a=rho_gas, rho_b=rho_gas*(1 + 0.1*d_gas), mu_a=mu_gas, mu_b=mu_gas*(1 - d_gas)), m_flow, m_flow_small, 0),
        1e3*Q.dp_DP_staticHead(Q.dp_IN_con(diameter_a=D, diameter_b=D, length=L_gas), Q.dp_IN_var(rho_a=rho_gas, rho_b=rho_gas*(1 + 0.1*d_gas), mu_a=mu_gas, mu_b=mu_gas*(1 - d_gas)), m_flow, m_flow_small, 0),
        1e3*R.dp_DP_staticHead(R.dp_IN_con(diameter_a=D, diameter_b=D, A=0, B=64*L_gas/D, C=1), R.dp_IN_var(rho_a=rho_gas, rho_b=rho_gas*(1 + 0.1*d_gas), mu_a=mu_gas, mu_b=mu_gas*(1 - d_gas)), m_flow, m_flow_small, 0),
        1e3*T.dp_DP_staticHead(T.dp_IN_con(diameter_a=D, diameter_b=D, length=L_gas), T.dp_IN_var(rho_a=rho_gas, rho_b=rho_gas*(1 + 0.1*d_gas), mu_a=mu_gas, mu_b=mu_gas*(1 - d_gas),
          rho_lsat_a=rho_gas, rho_lsat_b=rho_gas, rho_vsat_a=rho_gas, rho_vsat_b=rho_gas, mu_lsat_a=mu_gas, mu_lsat_b=mu_gas, mu_vsat_a=mu_gas, mu_vsat_b=mu_gas, x_abs_a=1, x_abs_b=1), m_flow, m_flow_small, 0),
        1e3*(M.dp_DP_staticHead(M.dp_IN_con(diameter_a=D_eq, diameter_b=D_eq, length=L_eq), M.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_eq, mu_b=mu_eq*(1 - 4e-16)), m_flow_eq, m_flow_small, 0) +
          Q.dp_DP_staticHead(Q.dp_IN_con(diameter_a=D_eq, diameter_b=D_eq, length=L_eq), Q.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_eq, mu_b=mu_eq*(1 - 4e-16)), m_flow_eq, m_flow_small, 0) +
          R.dp_DP_staticHead(R.dp_IN_con(diameter_a=D_eq, diameter_b=D_eq, A=0, B=64*L_eq/D_eq, C=1), R.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_eq, mu_b=mu_eq*(1 - 4e-16)), m_flow_eq, m_flow_small, 0) +
          T.dp_DP_staticHead(T.dp_IN_con(diameter_a=D_eq, diameter_b=D_eq, length=L_eq), T.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=mu_eq, mu_b=mu_eq*(1 - 4e-16),
            rho_lsat_a=rho, rho_lsat_b=rho, rho_vsat_a=rho, rho_vsat_b=rho, mu_lsat_a=mu_eq, mu_lsat_b=mu_eq, mu_vsat_a=mu_eq, mu_vsat_b=mu_eq, x_abs_a=0, x_abs_b=0), m_flow_eq, m_flow_small, 0)),
        (M.dp_MFLOW_staticHead(M.dp_IN_con(diameter_a=50*D, diameter_b=50*D, length=L_gas), M.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=100*mu_eq, mu_b=100*mu_eq*(1 - 4e-16)), dp, dp_small, 0) +
          Q.dp_MFLOW_staticHead(Q.dp_IN_con(diameter_a=50*D, diameter_b=50*D, length=L_gas), Q.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=100*mu_eq, mu_b=100*mu_eq*(1 - 4e-16)), dp, dp_small, 0) +
          R.dp_MFLOW_staticHead(R.dp_IN_con(diameter_a=50*D, diameter_b=50*D, A=0, B=64*L_gas/(50*D), C=1), R.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=100*mu_eq, mu_b=100*mu_eq*(1 - 4e-16)), dp, dp_small, 0) +
          T.dp_MFLOW_staticHead(T.dp_IN_con(diameter_a=50*D, diameter_b=50*D, length=L_gas), T.dp_IN_var(rho_a=rho, rho_b=rho, mu_a=100*mu_eq, mu_b=100*mu_eq*(1 - 4e-16),
            rho_lsat_a=rho, rho_lsat_b=rho, rho_vsat_a=rho, rho_vsat_b=rho, mu_lsat_a=mu_eq, mu_lsat_b=mu_eq, mu_vsat_a=mu_eq, mu_vsat_b=mu_eq, x_abs_a=0, x_abs_b=0), dp, dp_small, 0))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions with static head of <code>LaminarTurbulent_MSLDetailed</code> (one and two phases), <code>LaminarAndQuadraticTurbulent_MSL</code> and
<code>LaminarTurbulent_ReynoldsRelation</code> inside their smooth range around rest, in level pipes of 20 mm whose ends differ a little in viscosity. There the smooth curve is almost
the straight line of laminar flow.</p>
<p>x[1] to x[4]: mass flow rate of a liquid at 2 to 18 % of <code>dp_small</code>, in g/s, x[3] in mg/s. At the edge of the smooth range x[1], x[2] and x[4] pass the end of laminar
flow, with a Reynolds number that changes by 2e-5 of its value; x[3] is very slow flow with a form loss of 2. x[5] to x[8]: pressure drop of a gas from -90 to 90 % of <code>m_flow_small</code>, in
mPa. x[9] and x[10]: sum of the pressure drops, in mPa, and of the flows, in kg/s, by the four laws for a liquid with the same viscosity at both ends up to rounding.</p>
<p>Status: validated (reference: law of Hagen and Poiseuille at both edges of the smooth range, for x[2] with the start of the transition, and cubic polynomials between them, by hand).</p>
</html>"));
end Friction_LaminarNearRest;
