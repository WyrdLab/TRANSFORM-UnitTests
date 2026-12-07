within TRANSFORMTest.Fluid.ClosureRelations;
model UpstreamScheme_TurbulentMSL
  "SinglePhase_Turbulent_MSL with mean properties (useUpstreamScheme = false) in a heated vertical pipe, at 5 and 10 volumes"
  // UpstreamScheme_DynamicMomentum with SinglePhase_Turbulent_MSL as the flow model of both
  // pipes and steady momentum, so the flow model computes the flow from the pressure drop
  // (from_dp = true). The heat ramps from 0 to 5 kW (10-30 s) and the flow from 0.05 to
  // 0.02 kg/s (50-70 s, corners rounded).
  //   unitTests.x: the inlet pressure (the outlet pressure is fixed) and the pressure of a
  //   middle volume, of each pipe.
  extends UpstreamScheme_DynamicMomentum(redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Turbulent_MSL
        (useUpstreamScheme=false), momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState);
  annotation (experiment(StopTime=100, __Dymola_NumberOfIntervals=1000, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Turbulent_MSL</code>
with <code>useUpstreamScheme = false</code> (mean properties of neighbouring volumes) and steady momentum
(<code>from_dp = true</code>) in a heated vertical pipe with forced flow, at 5 and 10 volumes. Regression-locked
only: no outside reference.</p>
</html>"));
end UpstreamScheme_TurbulentMSL;
