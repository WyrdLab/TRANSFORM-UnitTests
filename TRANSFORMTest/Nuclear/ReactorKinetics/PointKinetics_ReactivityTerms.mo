within TRANSFORMTest.Nuclear.ReactorKinetics;
model PointKinetics_ReactivityTerms
  "Point kinetics: the same step of reactivity from a feedback, from an absorber beside the fuel, and with xenon at its start value"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Power Q0=8e6 "Fission power before the step, low enough that the xenon hardly changes";
  parameter SI.Volume V=3.12 "Fuel volume";
  parameter SI.Area sigma=1e-22 "Cross-section of the absorber";
  RK.PointKinetics_L1_powerBased feedback(
    Q_nominal=Q0,
    nFeedback=2,
    alphas_feedback={-2e-5,-1e-3},
    vals_feedback={775,302},
    vals_feedback_reference={1000,300},
    energyDynamics=Dynamics.FixedInitial) "+0.0045 from the first and -0.002 from the second feedback";
  RK.PointKinetics_L1_powerBased absorber(
    Q_nominal=Q0,
    rho_input=0.0065,
    redeclare record Data_FP = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    V=V,
    V_start=V,
    nu_bar_start=2.4,
    SigmaF_start=10,
    nC_add=1,
    sigmasA_add_start={sigma},
    mCs_add={0.004*2.4*10*V/sigma},
    energyDynamics=Dynamics.FixedInitial) "-0.004 from the absorber; the xenon of long operation counts only with its change";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={feedback.Q_fission,absorber.Q_fission}/Q0)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the terms of the reactivity in <code>PointKinetics_L1_powerBased</code>, with the six precursor groups of the TRACE
default: in both models they add up to a step of +0.0025 at time 0, as in <code>PointKinetics_Inhour</code>.</p>
<p>Fission power over that before the step. x[1]: two feedbacks. x[2]: an input, an absorber beside the fuel and the fission products
<code>fissionProducts_TeIXe_U235</code> of long operation, whose amount hardly changes in 10 s.</p>
<p>Status: validated (reference: the seven roots of the inhour equation with their amplitudes, calculated outside the library).</p>
</html>"));
end PointKinetics_ReactivityTerms;
