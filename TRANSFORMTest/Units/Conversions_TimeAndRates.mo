within TRANSFORMTest.Units;
model Conversions_TimeAndRates "Times, speeds, volume flow rates, frequency and activity in all units, both directions"
  extends TRANSFORM.Icons.Example;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_ref=1 "Unit of time";
  Real u=2.5 + time/t_ref "Value to convert, from 2.5 to 3.5";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=30, x={
        C.Time_s.to_s(u),C.Time_s.from_s(u),C.Time_s.to_min(u),C.Time_s.from_min(u),
        C.Time_s.to_hr(u),C.Time_s.from_hr(u),C.Time_s.to_day(u),C.Time_s.from_day(u),
        C.Time_s.to_yr(u),C.Time_s.from_yr(u),
        C.AngularVelocity_rad_s.to_rad_s(u),C.AngularVelocity_rad_s.from_rad_s(u),C.AngularVelocity_rad_s.to_rpm(u),C.AngularVelocity_rad_s.from_rpm(u),
        C.Frequency_Hz.to_Hz(u),C.Frequency_Hz.from_Hz(u),
        C.Velocity_m_s.to_m_s(u),C.Velocity_m_s.from_m_s(u),C.Velocity_m_s.to_ft_s(u),C.Velocity_m_s.from_ft_s(u),
        C.VolumeFlowRate_m3_s.to_m3_s(u),C.VolumeFlowRate_m3_s.from_m3_s(u),C.VolumeFlowRate_m3_s.to_ft3_min(u),C.VolumeFlowRate_m3_s.from_ft3_min(u),
        C.VolumeFlowRate_m3_s.to_gpm(u),C.VolumeFlowRate_m3_s.from_gpm(u),
        C.Activity_Bq.to_Bq(u),C.Activity_Bq.from_Bq(u),C.Activity_Bq.to_Ci(u),C.Activity_Bq.from_Ci(u)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions of <code>TRANSFORM.Units.Conversions.Functions</code> for these quantities. Each converts the same number, so every unit gives its own line in time.</p>
<p>x[1] to x[10]: <code>Time_s</code>. x[11] to x[14]: <code>AngularVelocity_rad_s</code>. x[15] to x[16]: <code>Frequency_Hz</code>. x[17] to x[20]: <code>Velocity_m_s</code>. x[21] to x[26]: <code>VolumeFlowRate_m3_s</code>. x[27] to x[30]: <code>Activity_Bq</code>. In each group the functions stand in the order of the code.</p>
<p>Status: validated (reference: calculated outside Modelica from the definitions of the units: year of 365 days, foot 0.3048 m, US gallon 231 cubic inches, curie 3.7e10 Bq). Limit: relative 1e-6.</p>
</html>"));
end Conversions_TimeAndRates;
