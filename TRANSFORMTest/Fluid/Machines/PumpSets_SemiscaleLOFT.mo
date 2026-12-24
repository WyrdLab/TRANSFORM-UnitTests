within TRANSFORMTest.Fluid.Machines;
model PumpSets_SemiscaleLOFT "The pump sets Semiscale and LOFT in both forms, around all four quadrants"
  extends TRANSFORM.Icons.Example;
  PumpSet_Circuit semiscale(redeclare model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Semiscale, redeclare model HomoSet =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Semiscale) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  PumpSet_Circuit loft(redeclare model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.LOFT, redeclare model HomoSet =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.LOFT) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={semiscale.homologous.h,semiscale.homologous.beta,semiscale.suter.h,semiscale.suter.beta,loft.homologous.h,loft.homologous.beta,
        loft.suter.h,loft.suter.beta}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=8, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the pump sets <code>Semiscale</code> and <code>LOFT</code> in both forms. Speed and flow go once around all four quadrants (see
<code>PumpSet_Circuit</code>); the water is 1.25 times as dense as at the rated point.</p>
<p>x[1], x[2]: relative head and relative torque of <code>TurboPump_homologouscurves</code> with <code>Semiscale</code>; x[3], x[4]: the same of <code>TurboPump</code>.
x[5] to x[8]: the same for <code>LOFT</code>. At the rated point, at 2 s, the head is 1 and the torque 1.25.</p>
<p>Status: x[1] to x[4] validated (reference: head and torque read from Figs. 11 and 14 of NUREG/CR-0063, the curves of TRAC-P1); x[5] to x[8]
regression-locked only, except the rated point.</p>
</html>"));
end PumpSets_SemiscaleLOFT;
