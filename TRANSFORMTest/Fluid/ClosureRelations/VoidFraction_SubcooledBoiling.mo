within TRANSFORMTest.Fluid.ClosureRelations;
model VoidFraction_SubcooledBoiling "Vapor at a hot wall below boiling, and void fraction with drift flux"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions;
  parameter SI.Density rho_l=739.7 "Water at 7 MPa";
  parameter SI.Density rho_v=36.5 "Steam at 7 MPa";
  parameter SI.ThermalConductivity lambda=0.57;
  parameter SI.SpecificHeatCapacity cp=5400;
  parameter SI.SpecificEnthalpy h_lv=1.505e6;
  parameter SI.SurfaceTension sigma=0.0176;
  Real x_th=-0.2 + 1.3*time "Thermodynamic quality";
  Real x_slow=F.x_SubcooledBoiling(x_th, 5e5, 200, 0.01, lambda, cp, h_lv) "Low mass flux: the diameter counts";
  Real x_fast=F.x_SubcooledBoiling(x_th, 1.2e6, -1500, 0.012, lambda, cp, h_lv) "High mass flux, reversed: the mass flux counts";
  Real x_cold=F.x_SubcooledBoiling(x_th, -1.2e6, 1500, 0.012, lambda, cp, h_lv) "Cooled wall";
  Real alpha=F.alphaV_DriftFlux(x_fast, -1500, rho_l, rho_v, sigma) "Default constants, reversed";
  Real alpha_flow=F.alphaV_DriftFlux(0.05, 2000*time, rho_l, rho_v, sigma) "Flow from rest";
  Real alpha_own=F.alphaV_DriftFlux(max(0, min(1, x_th)), 1500, rho_l, rho_v, sigma, C_0=1, v_drift=0) "Without drift: equal velocities";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={x_slow,x_fast,x_cold,alpha,alpha_flow,alpha_own})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>x_SubcooledBoiling</code> and <code>alphaV_DriftFlux</code> with the properties of water at 7 MPa, while the thermodynamic quality rises from -0.2 to 1.1.</p>
<p>x[1], x[2]: quality with the vapor at the wall at 200 kg/(m2.s), where the diameter sets the onset, and at 1500 kg/(m2.s), where the mass flux does. x[3]: with a cooled wall, that of equilibrium.
x[4]: void fraction for x[2]. x[5]: void fraction at a quality of 0.05 while the flow rises from rest. x[6]: void fraction without drift, that of equal velocities.</p>
<p>Status: validated (reference: the equations of Saha and Zuber, Levy, and Zuber and Findlay written out outside Modelica).</p>
</html>"));
end VoidFraction_SubcooledBoiling;
