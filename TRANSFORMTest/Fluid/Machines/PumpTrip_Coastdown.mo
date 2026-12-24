within TRANSFORMTest.Fluid.Machines;
model PumpTrip_Coastdown "Flow after a pump trip: the function, and a loop slowed by its own friction"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_trip=4 "Time of the trip";
  parameter SI.Time t_half=8 "Time from the trip to half of the flow";
  parameter SI.MassFlowRate m_flow_0=450 "Flow at the trip";
  SI.Time t=max(time - t_trip, 0) "Time since the trip";
  Real y=TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.PumpTripCoastdown(
      450,
      t,
      t_half) "Flow of the function";
  Real y_short=TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.PumpTripCoastdown(
      1,
      t,
      2.5) "Relative flow of the function with a shorter half time";
  SI.MassFlowRate m_flow(start=m_flow_0, fixed=true) "Flow of a loop whose friction pressure drop goes with the square of the flow";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={y,y_short,m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(m_flow) = if time < t_trip then 0 else -m_flow^2/(m_flow_0*t_half);
  annotation (experiment(StopTime=40, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>PumpTripCoastdown</code>: the pump trips at 4 s.</p>
<p>x[1]: the function with 450 kg/s and 8 s. x[2]: the function with a relative flow of 1 and 2.5 s. x[3]: flow of a loop without a pump head, whose
inertia is slowed by friction in proportion to the square of the flow, with the same half time as x[1].</p>
<p>Status: validated (reference: solution of the momentum balance by hand, half of the flow after one half time, a quarter after three).</p>
</html>"));
end PumpTrip_Coastdown;
