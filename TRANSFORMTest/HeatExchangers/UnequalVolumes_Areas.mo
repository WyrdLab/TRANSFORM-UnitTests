within TRANSFORMTest.HeatExchangers;
model UnequalVolumes_Areas "Exchangers with volumes of unequal length and diameter, in counter and in parallel flow"
  extends TRANSFORM.Icons.Example;
  model Tubes = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.GenericHX (
      nV=2,
      nR=2,
      nTubes=10,
      dimensions_tube={0.02,0.028},
      dlengths_tube={1,3},
      ths_wall={0.001,0.001},
      dimensions_shell={0.05,0.05},
      crossAreas_shell={0.01,0.01}) "Ten tubes of 4 m, 1 m with an inner diameter of 20 mm and 3 m with 28 mm";
  Layouts_Exchanger counter(redeclare model Geometry = Tubes (dlengths_shell={3,1}),
    alpha_tube=200,
    alpha_shell=80);
  Layouts_Exchanger parallel_ab(redeclare model Geometry = Tubes (dlengths_shell={1,3}),
    alpha_tube=200,
    alpha_shell=80,
    hx(counterCurrent=false));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={counter.Q_flow/1e3,counter.hx.tube.mediums[1].T,counter.hx.shell.mediums[1].T,parallel_ab.Q_flow/1e3,
        parallel_ab.hx.shell.mediums[1].T}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=20000, Interval=200, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the areas that <code>GenericHX</code> gives the shell side of <code>GenericDistributed_HX</code>. Ten tubes are divided into volumes
of 1 m and 3 m with inner diameters of 20 mm and 28 mm. In counter flow the first shell volume lies next to the last tube volume.</p>
<p>x[1]: heat flow rate in counter flow (kW). x[2], x[3]: temperatures of the first tube volume and of the first shell volume. x[4], x[5]: heat flow rate
(kW) and temperature of the first shell volume in parallel flow.</p>
<p>Status: validated for the end of the run (reference: steady heat balances of the two pairs of volumes, solved outside Modelica).</p>
</html>"));
end UnequalVolumes_Areas;
