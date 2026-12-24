within TRANSFORMTest.Fluid.Machines;
model PumpSets_MixedAxial "The mixed flow and the axial pump set in both forms, around all four quadrants"
  extends TRANSFORM.Icons.Example;
  PumpSet_Circuit mixed(redeclare model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Mixed, redeclare model HomoSet =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Mixed) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  PumpSet_Circuit axial(redeclare model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Axial, redeclare model HomoSet =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Axial) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={mixed.homologous.h,mixed.homologous.beta,mixed.suter.h,mixed.suter.beta,axial.homologous.h,axial.homologous.beta,
        axial.suter.h,axial.suter.beta}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=8, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the pump sets <code>Mixed</code> and <code>Axial</code> in both forms. Speed and flow go once around all four quadrants (see
<code>PumpSet_Circuit</code>); the water is 1.25 times as dense as at the rated point.</p>
<p>x[1], x[2]: relative head and relative torque of <code>TurboPump_homologouscurves</code> with <code>Mixed</code>; x[3], x[4]: the same of <code>TurboPump</code>.
x[5] to x[8]: the same for <code>Axial</code>. At the rated point, at 2 s, the head is 1 and the torque 1.25.</p>
<p>Status: regression-locked only, except the rated point. The published tables were not available for a comparison.</p>
</html>"));
end PumpSets_MixedAxial;
