within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_JoinedLaws "Friction where two laws join and where three estimates of the friction factor agree"
  extends TRANSFORM.Icons.Example;
  package Pipes = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits;
  parameter SI.Length D=0.02 "Diameter";
  parameter SI.Length L=3 "Length";
  parameter SI.Length roughness=2e-4 "Roughness";
  parameter SI.DynamicViscosity mu=8e-4 "Viscosity";
  parameter SI.Density rho=990 "Density";
  parameter SI.PressureDifference dp_unit=L*mu^2/(2*D^3*rho) "Pressure drop at lambda*Re^2 = 1";
  Pipes.SinglePhase.LaminarTurbulent_MSLDetailed.dp_IN_con con(diameter_a=D, diameter_b=D, length=L, roughness_a=roughness, roughness_b=roughness, Re_turbulent=4000);
  Pipes.SinglePhase.LaminarTurbulent_MSLDetailed.dp_IN_var var(rho_a=rho, rho_b=rho, mu_a=mu, mu_b=mu);
  Real lambda_Re2=7.78e5 + 3.6e4*time "Friction factor times Re^2, across the end of the transition";
  SI.ReynoldsNumber Re=4/(Modelica.Constants.pi*D*mu)*Pipes.SinglePhase.LaminarTurbulent_MSLDetailed.dp_MFLOW(con, var, lambda_Re2*dp_unit);
  SI.ReynoldsNumber Re_height=4/(Modelica.Constants.pi*D*mu)*Pipes.SinglePhase.LaminarTurbulent_MSLDetailed.dp_MFLOW_staticHead(con, var, -lambda_Re2*dp_unit, 1, 0) "Backward";
  Real f_equal=1e-8*Pipes.SinglePhase.fRe2_Turbulent_Local_Developed_Serghides(1e4, 1, 0.010617867699665773) "Friction factor where the estimates of Serghides agree";
  Real f=Pipes.SinglePhase.fRe2_Turbulent_Local_Developed_Serghides(1e4*(1 + 9*time), 1, 0.010617867699665773)/(1e4*(1 + 9*time))^2 "Friction factor for a rising Reynolds number";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Re,Re_height,f_equal,f})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for two places where the friction functions of a pipe need care. <code>dp_MFLOW</code> and <code>dp_MFLOW_staticHead</code> of
<code>LaminarTurbulent_MSLDetailed</code> cross the end of the transition, where the flow must rise without a step. <code>fRe2_Turbulent_Local_Developed_Serghides</code>
starts at a Reynolds number and a roughness for which its three estimates are equal.</p>
<p>x[1], x[2]: Reynolds number from the pressure drop, forward and backward. x[3]: friction factor where the estimates are equal, x[4]: for a rising Reynolds number.</p>
<p>Status: validated (reference: the cubic transition and the equation of Colebrook, solved outside Modelica).</p>
</html>"));
end Friction_JoinedLaws;
