within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_SectionShapes
  "Laminar friction in ducts of several shapes, and friction with an earlier turbulent region"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
  package Q = F.LaminarAndQuadraticTurbulent_MSL;
  Real ab=1 + 7*time "Ratio of the long to the short side, 1 to 8";
  SI.Angle theta=Modelica.Units.Conversions.from_deg(10 + 140*time) "Angle between the equal sides of the triangle, 10 to 150 deg";
  Real fRe[4]={F.fRe2_Laminar_Local_Developed_MultipleShapes(500, "Rectangle", ab)/500,
      F.fRe2_Laminar_Local_Developed_MultipleShapes(500, "Rectangle", 1/ab)/500,
      F.fRe2_Laminar_Local_Developed_MultipleShapes(500, "Ellipse", ab)/500,
      F.fRe2_Laminar_Local_Developed_MultipleShapes(500, "Isosceles Triangle", 1, theta)/500}
    "Friction factor times Reynolds number: {rectangle, the same turned, ellipse, triangle}";
  Real fRe_default=F.fRe2_Laminar_Local_Developed_MultipleShapes(500, "Isosceles Triangle")/500 "The same for the default triangle, 10 deg";
  Q.dp_IN_con IN_con(
    diameter_a=0.05,
    diameter_b=0.05,
    length=10,
    roughness_a=5e-5,
    roughness_b=5e-5,
    Re_turbulent=2300) "Pipe with the turbulent region from a Reynolds number of 2300";
  Q.dp_IN_var IN_var(
    rho_a=1000,
    rho_b=800,
    mu_a=1e-3,
    mu_b=1e-3);
  SI.MassFlowRate m_flow=0.15*(1 - 2*time) "Mass flow rate, Reynolds number 3820 to -3820";
  SI.PressureDifference dp=Q.dp_DP(IN_con, IN_var, m_flow, 1e-6);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={fRe[1],fRe[2],fRe[3],fRe[4],dp,fRe_default})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>fRe2_Laminar_Local_Developed_MultipleShapes</code> and for <code>dp_DP</code> of
<code>LaminarAndQuadraticTurbulent_MSL</code>.</p>
<p>x[1], x[2]: friction factor times Reynolds number of a rectangle with sides from 1:1 to 8:1, given as long over short and as short over long
side. x[3]: ellipse with the same axes. x[4]: triangle with an angle of 10 to 150 deg between its equal sides. x[5]: pressure drop in 10 m of a 50 mm
pipe whose turbulent region starts at a Reynolds number of 2300, forward with 1000 and backward with 800 kg/m3. x[6]: triangle with the angle left at its default,
10 deg.</p>
<p>Status: validated (reference: exact laminar flow in the section, by Fourier series, elliptic integral and finite elements; for x[5] the quadratic law of
the turbulent region by hand).</p>
</html>"));
end Friction_SectionShapes;
