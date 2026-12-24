within TRANSFORMTest.Units;
model Conversions_ForceAndEnergy "Forces, pressures, energies and powers in all units, both directions"
  extends TRANSFORM.Icons.Example;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_ref=1 "Unit of time";
  Real u=2.5 + time/t_ref "Value to convert, from 2.5 to 3.5";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=34, x={
        C.Force_N.to_N(u),C.Force_N.from_N(u),C.Force_N.to_lbf(u),C.Force_N.from_lbf(u),
        C.Pressure_Pa.to_Pa(u),C.Pressure_Pa.from_Pa(u),C.Pressure_Pa.to_kPa(u),C.Pressure_Pa.from_kPa(u),
        C.Pressure_Pa.to_MPa(u),C.Pressure_Pa.from_MPa(u),C.Pressure_Pa.to_bar(u),C.Pressure_Pa.from_bar(u),
        C.Pressure_Pa.to_atm(u),C.Pressure_Pa.from_atm(u),C.Pressure_Pa.to_Torr(u),C.Pressure_Pa.from_Torr(u),
        C.Pressure_Pa.to_psi(u),C.Pressure_Pa.from_psi(u),C.Pressure_Pa.to_inHg(u),C.Pressure_Pa.from_inHg(u),
        C.Pressure_Pa.from_psi_to_mH2O(u),C.Pressure_Pa.from_mH2O_to_psi(u),
        C.Energy_J.to_J(u),C.Energy_J.from_J(u),C.Energy_J.to_MeV(u),C.Energy_J.from_MeV(u),
        C.Energy_J.to_btu(u),C.Energy_J.from_btu(u),
        C.Power_W.to_W(u),C.Power_W.from_W(u),C.Power_W.to_btu_hr(u),C.Power_W.from_btu_hr(u),
        C.Power_W.to_hp(u),C.Power_W.from_hp(u)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions of <code>TRANSFORM.Units.Conversions.Functions</code> for these quantities. Each converts the same number, so every unit gives its own line in time.</p>
<p>x[1] to x[4]: <code>Force_N</code>. x[5] to x[22]: <code>Pressure_Pa</code>. x[23] to x[28]: <code>Energy_J</code>. x[29] to x[34]: <code>Power_W</code>. In each group the functions stand in the order of the code.</p>
<p>Status: validated (reference: calculated outside Modelica from the definitions of the units: pound 0.45359237 kg, standard gravity 9.80665 m/s2, inch 0.0254 m, atmosphere 101325 Pa of 760 torr, mercury of 13595.1 kg/m3, water of 998.2071 kg/m3, electronvolt 1.602176634e-19 J, Btu 1055.05585262 J, horsepower 550 foot pounds-force per second). Limit: relative 1e-6, 3e-6 for the pound-force and the megaelectronvolt, whose factors in the library have six digits.</p>
</html>"));
end Conversions_ForceAndEnergy;
