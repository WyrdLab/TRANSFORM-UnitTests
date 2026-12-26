within TRANSFORMTest.Math;
model Derivatives_FlowPolynomial "Time derivatives that a tool forms from functions: flow past the ends of a pump curve, polynomials"
  extends TRANSFORM.Icons.Example;
  import Pump = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Functions;
  import Poly = TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
  parameter Real p[6]={1,-2,3,-4,5,-6} "Coefficients of a polynomial";
  Real t=time;
  Real u=0.8 + t/2 + t^2/4;
  SI.VolumeFlowRate V_flow=Pump.flowPastEnds(6 + t + t^2, 5 - t, {10,50}, {2,0.1}, 2 + t/10, 1) "Head below the curve";
  SI.VolumeFlowRate V_flow_reverse=Pump.flowPastEnds(-1 - t^2/2, 60 + 4*t, {10,50}, {2,0.1}, 20 + t, 1) "Head above the curve";
  Real y=Poly.evaluate(p, u);
  Real dy=der(y) "From evaluate_der";
  Real g=Poly.derivativeValue(p, u);
  Real dg=der(g) "From secondDerivativeValue";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={der(V_flow),der(V_flow_reverse),dy,der(dy),dg,der(dg)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for time derivatives that the tool forms from the statements of a function, not from a derivative function.</p>
<p>x[1], x[2]: the flow of a pump past the ends of its curve, at a low head and at a head that drives it back (<code>flowPastEnds</code>). x[3], x[4]: first and second derivative of a polynomial
(<code>evaluate</code>, <code>evaluate_der</code>). x[5], x[6]: the same for its slope (<code>derivativeValue</code>, <code>secondDerivativeValue</code>).</p>
<p>Status: validated (reference: derivatives of the published equations, calculated outside Modelica with 30 digits).</p>
</html>"));
end Derivatives_FlowPolynomial;
