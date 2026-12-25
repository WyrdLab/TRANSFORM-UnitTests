within TRANSFORMTest.Media.Solids;
model Polynomials_Functions "Value, derivatives, integral and fit of polynomials, with their time derivatives"
  extends TRANSFORM.Icons.Example;
  import Poly = TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter Real p[4]={1.5,-2,0.5,3} "Coefficients, highest power first";
  final parameter Real p_fit[3]=Poly.fitting(
      {-1,0,0.5,1.5,2},
      {4,3,2.5,5,9},
      2) "Parabola near five points";
  Real u=-1 + 3*(time/t_ref) + 0.5*(time/t_ref)^2 "Abscissa, from -1 to 2.5";
  Real y=Poly.evaluateWithRange(p, -0.5, 1.2, u) "Value, on straight lines below -0.5 and above 1.2";
  Real dy(unit="1/s")=der(y) "Its time derivative, from evaluateWithRange_der";
  Real slope=Poly.derivativeValue(p, u) "First derivative";
  Real dslope(unit="1/s")=der(slope) "Its time derivative, from derivativeValue_der";
  Real u_low=0.5 - 0.7*(time/t_ref) "Lower limit of the integral, from 0.5 to -0.2";
  Real area=Poly.integralValue(p, u, u_low) "Integral between two limits that change";
  Real darea(unit="1/s")=der(area) "Its time derivative, from integralValue_der";
  Real fit=Poly.evaluate(p_fit, u) "Value of the parabola";
  Real dfit(unit="1/s")=der(fit) "Its time derivative, from evaluate_der";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={y,dy,slope,dslope,area,darea,fit,dfit,Poly.evaluate(Poly.integral(p), u) + 10*Poly.evaluate(Poly.derivative(p), u)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_commandLineOptions="-d=-inlineFunctions",
    Documentation(info="<html>
<p>Validation test for the functions of <code>TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp</code> with the polynomial 1.5*u^3 - 2*u^2 + 0.5*u + 3.</p>
<p>x[1], x[2]: value and its time derivative; below -0.5 and above 1.2 the function follows straight lines. x[3], x[4]: first derivative and its time derivative. x[5], x[6]: integral between two limits that both change, and its time derivative.
x[7], x[8]: parabola of least squares through five points and its time derivative. x[9]: integral from zero, by the coefficients of the integral, plus ten times the first derivative, by the coefficients of the
derivative.</p>
<p>Status: validated (reference: the polynomial by hand; least squares and difference quotients outside Modelica).</p>
</html>"));
end Polynomials_Functions;
