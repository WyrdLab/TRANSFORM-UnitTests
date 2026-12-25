within TRANSFORMTest.Fluid.Machines;
model PumpCurve_SplineExample "The library's example of the spline flow curve, against the curve by hand"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Examples.QuadraticCurve_Test example
    "Pressure rise, speed and impeller diameter change in turn"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={example.quadraticCurve.V_flow,example.quadraticCurve.head})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=90, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>PumpCharacteristics.Flow.PerformanceCurve</code> in the library's example: the pressure rise goes from its nominal value to twice that and back,
then the speed to four times and the impeller diameter to three times the nominal value.</p>
<p>x[1]: volume flow rate, 0.005 m3/s at the nominal point and zero at twice the nominal head. x[2]: head.</p>
<p>Status: validated (reference: the cubic through the three points of the curve and the affinity laws by hand; density of water from IAPWS-IF97 outside Modelica).</p>
</html>"));
end PumpCurve_SplineExample;
