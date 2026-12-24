within TRANSFORMTest.Fluid.ClosureRelations;
model VoidFraction_SlipRatio "Void fraction of steam and water that move at different velocities"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.Density rho_l=739.7 "Density of the water";
  parameter SI.Density rho_v=36.5 "Density of the steam";
  parameter SI.Velocity v_l=2 "Velocity of the water";
  SI.Velocity v_v=v_l*(1 + 3*time/t_end) "Velocity of the steam";
  SI.QualityFactor x=0.02 + 0.3*time/t_end "Mass flow quality";
  Real S=TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.SlipRatio.S_simpleVelocity(v_l, v_v) "Slip ratio";
  Real alphaV_noSlip=TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.alphaV_Homogeneous_wSlipRatio(
      x,
      rho_l,
      rho_v) "Void fraction at equal velocities";
  TRANSFORM.Fluid.ClosureRelations.VoidFraction.Homogeneous_wSlipVelocity slip(
    S=S,
    x_abs=x,
    rho_p=rho_l,
    rho_s=rho_v)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={S,slip.alphaV,alphaV_noSlip})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>S_simpleVelocity</code>, <code>Homogeneous_wSlipVelocity</code> and <code>alphaV_Homogeneous_wSlipRatio</code>:
water at 2 m/s and steam at 2 to 8 m/s, with 2 to 32 % of the mass flow as steam, at the densities of 7 MPa.</p>
<p>x[1]: slip ratio. x[2]: void fraction with this slip ratio. x[3]: void fraction at equal velocities.</p>
<p>Status: validated (reference: the flow areas that the two mass flow rates need at their densities and velocities, by hand).</p>
</html>"));
end VoidFraction_SlipRatio;
