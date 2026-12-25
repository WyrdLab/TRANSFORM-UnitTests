within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ClassicalCylinder_VariableConductivity
  "Heated steel rod against the exact solution with a conductivity that rises with temperature"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Examples.Cylinder_NodeCentered_2O_vs_Analytic_1Dradial(
    nRadial=20,
    q_ppp=8e4,
    T_surface=350);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={T_analytic[1],T_analytic[10],cylinder.solutionMethod.Ts[1, 1],cylinder.solutionMethod.Ts[10, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the node centered <code>Cylinder_FD</code> and for the exact solution in the library example that this test extends: a long
stainless steel rod of 1 m radius, 80 kW/m3, 350 K at the surface, 20 nodes along the radius.</p>
<p>x[1], x[2]: exact temperature at the axis and at node 10, from the example. x[3], x[4]: the same from <code>Cylinder_FD</code>.</p>
<p>Status: validated (reference: integral of the conductivity over temperature equals q*(r_o^2 - r^2)/4, solved by hand).</p>
</html>"));
end ClassicalCylinder_VariableConductivity;
