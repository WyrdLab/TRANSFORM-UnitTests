within TRANSFORMTest.Fluid.ClosureRelations;
model UpstreamScheme_NaturalCirculation
  "NaturalCirculation with 40 volumes in riser and downcomer: mean-property flow model (useUpstreamScheme = false) through stagnation and flow reversal"
  // TRANSFORM.Fluid.Examples.NaturalCirculation with 40 volumes in each pipe instead of 10,
  // same total geometry. Riser and downcomer use SinglePhase_Developed_2Region_NumStable with
  // useUpstreamScheme = false, set here so the test keeps checking the option if the example
  // changes. After the riser heat goes off the loop stagnates, and when the downcomer heating
  // starts its flow reverses; with the upstream properties the static head switched with the
  // flow direction at near-zero flow there, and finer pipes stopped the solver more often.
  //   unitTests.x: the loop mass flow, the temperatures at the top of the riser and at the
  //   bottom of the downcomer, and the pressure at the bottom of the riser.
  extends TRANSFORM.Fluid.Examples.NaturalCirculation(
    riser(redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
          dimension=0.01,
          length=10,
          angle=1.5707963267949,
          nV=40), redeclare model FlowModel =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
          (useUpstreamScheme=false)),
    downcomer(redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
          dimension=0.01,
          length=10,
          nV=40,
          angle=-1.5707963267949), redeclare model FlowModel =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
          (useUpstreamScheme=false)),
    unitTests(n=4, x={riser.port_a.m_flow,riser.mediums[riser.nV].T,downcomer.mediums[
          downcomer.nV].T,riser.mediums[1].p}));
  annotation (experiment(StopTime=1000, __Dymola_NumberOfIntervals=1000, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable</code>
with <code>useUpstreamScheme = false</code> in <code>TRANSFORM.Fluid.Examples.NaturalCirculation</code> at 40 volumes per
pipe, through stagnation and flow reversal. Regression-locked only: no outside reference.</p>
</html>"));
end UpstreamScheme_NaturalCirculation;
