within TRANSFORMTest.Fluid.Volumes;
model Deaerator_Summary "Wall temperature and heat loss in the summary of a deaerator"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=5,
        r_inner=1.5,
        th_wall=0.05),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=3e5,
    level_start=2.5,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0,
    alpha_external=30,
    T_external=280,
    Twall_start=400) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={deaerator.summary.T_wall,deaerator.summary.Q_loss/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=20000, Interval=100, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Validation test for the <code>summary</code> of <code>TRANSFORM.Fluid.Volumes.Deaerator</code>: a closed vessel whose wall, 50 mm thick, cools to the
outside and exchanges no heat with the fluid.</p>
<p>x[1]: wall temperature. x[2]: heat loss to the outside (kW).</p>
<p>Status: validated (reference: exponential cooling of one heat capacity through the outer area of the cylinder, with the rims of its end plates, by hand).</p>
</html>"));
end Deaerator_Summary;
