within TRANSFORMTest.Fluid.Machines;
model PumpSets_BinghamWestinghouse "The pump sets Bingham and Westinghouse in both forms, around all four quadrants"
  extends TRANSFORM.Icons.Example;
  PumpSet_Circuit bingham(redeclare model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Bingham, redeclare model HomoSet =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Bingham) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  PumpSet_Circuit westinghouse(redeclare model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Westinghouse, redeclare model HomoSet =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Westinghouse) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={bingham.homologous.h,bingham.homologous.beta,bingham.suter.h,bingham.suter.beta,westinghouse.homologous.h,westinghouse.homologous.beta,
        westinghouse.suter.h,westinghouse.suter.beta}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=8, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the pump sets <code>Bingham</code> and <code>Westinghouse</code> in both forms. Speed and flow go once around all four quadrants (see
<code>PumpSet_Circuit</code>); the water is 1.25 times as dense as at the rated point.</p>
<p>x[1], x[2]: relative head and relative torque of <code>TurboPump_homologouscurves</code> with <code>Bingham</code>; x[3], x[4]: the same of <code>TurboPump</code>.
x[5] to x[8]: the same for <code>Westinghouse</code>. At the rated point, at 2 s, the head is 1 and the torque 1.25.</p>
<p>Status: validated (reference: corner points of the curves in Figs. 2-61 and 2-63 for <code>Bingham</code>, 2-65 and 2-67 for <code>Westinghouse</code>, of the
TRACE V5.0 User's Manual, Volume 2, in both forms). The head of <code>Bingham</code> at 5 s, where the tables hold -0.1 and the figure 0, is not compared with the figure.
Between the points regression-locked only.</p>
</html>"));
end PumpSets_BinghamWestinghouse;
