within TRANSFORMTest.Fluid.ClosureRelations;
model UpstreamScheme_TwoPhaseAlternate
  "TwoPhase_Developed_2Region_NumStable_alternate with mean properties (useUpstreamScheme = false) in a heated vertical pipe with forced, boiling flow at 10 bar, at 10 and 20 volumes"
  // UpstreamScheme_TwoPhaseForced at 10 bar instead of 70 (inlet 440 K, 13 K below saturation)
  // with TwoPhase_Developed_2Region_NumStable_alternate as the flow model of both pipes. With
  // useUpstreamScheme = false it also takes the mean of the saturation densities and
  // viscosities and of the quality of neighbouring volumes. At 10 bar the vapour is light, so
  // friction dominates the pressure drop (19 kPa before the heat, 111 kPa boiling, 134 kPa at
  // the low flow, outlet quality about 0.34), and the saturation properties of neighbouring
  // volumes differ enough for their mean to show in it; at 70 bar they hardly differ.
  //   unitTests.x: the inlet pressure (the outlet pressure is fixed) and the outlet volume's
  //   density, of each pipe.
  extends UpstreamScheme_TwoPhaseForced(
    p_out=10e5,
    T_in=440,
    pipe10(redeclare model FlowModel =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable_alternate
          (useUpstreamScheme=false)),
    pipe20(redeclare model FlowModel =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable_alternate
          (useUpstreamScheme=false)));
  annotation (experiment(StopTime=1000, __Dymola_NumberOfIntervals=1000, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable_alternate</code>
with <code>useUpstreamScheme = false</code> (mean properties of neighbouring volumes) in a heated vertical
pipe with forced, boiling flow at 10 bar, at 10 and 20 volumes. Regression-locked only: no outside reference.</p>
</html>"));
end UpstreamScheme_TwoPhaseAlternate;
