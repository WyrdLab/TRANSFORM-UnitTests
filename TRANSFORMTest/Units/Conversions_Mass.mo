within TRANSFORMTest.Units;
model Conversions_Mass "Masses, mass flow rates, densities, concentrations and viscosities in all units, both directions"
  extends TRANSFORM.Icons.Example;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_ref=1 "Unit of time";
  Real u=2.5 + time/t_ref "Value to convert, from 2.5 to 3.5";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=28, x={
        C.Mass_kg.to_kg(u),C.Mass_kg.from_kg(u),C.Mass_kg.to_lbm(u),C.Mass_kg.from_lbm(u),
        C.MassFlowRate_kg_s.to_kg_s(u),C.MassFlowRate_kg_s.from_kg_s(u),C.MassFlowRate_kg_s.to_lbm_s(u),C.MassFlowRate_kg_s.from_lbm_s(u),
        C.MassFlowRate_kg_s.to_lbm_min(u),C.MassFlowRate_kg_s.from_lbm_min(u),C.MassFlowRate_kg_s.to_lbm_hr(u),C.MassFlowRate_kg_s.from_lbm_hr(u),
        C.MassFlowRate_kg_s.to_klbm_hr(u),C.MassFlowRate_kg_s.from_klbm_hr(u),
        C.Density_kg_m3.to_kg_m3(u),C.Density_kg_m3.from_kg_m3(u),C.Density_kg_m3.to_g_cm3(u),C.Density_kg_m3.from_g_cm3(u),
        C.Density_kg_m3.to_lb_ft3(u),C.Density_kg_m3.from_lb_ft3(u),
        C.Concentration_mol_m3.to_mol_m3(u),C.Concentration_mol_m3.from_mol_m3(u),C.Concentration_mol_m3.to_mol_L(u),C.Concentration_mol_m3.from_mol_L(u),
        C.DynamicViscosity_kg_ms.to_kg_ms(u),C.DynamicViscosity_kg_ms.from_kg_ms(u),C.DynamicViscosity_kg_ms.to_lb_hrft(u),C.DynamicViscosity_kg_ms.from_lb_hrft(u)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions of <code>TRANSFORM.Units.Conversions.Functions</code> for these quantities. Each converts the same number, so every unit gives its own line in time.</p>
<p>x[1] to x[4]: <code>Mass_kg</code>. x[5] to x[14]: <code>MassFlowRate_kg_s</code>. x[15] to x[20]: <code>Density_kg_m3</code>. x[21] to x[24]: <code>Concentration_mol_m3</code>. x[25] to x[28]: <code>DynamicViscosity_kg_ms</code>. In each group the functions stand in the order of the code.</p>
<p>Status: validated (reference: calculated outside Modelica from the definitions of the units: pound 0.45359237 kg, foot 0.3048 m). Limit: relative 1e-6, 3e-6 for the units with a pound, whose factor in the library has six digits.</p>
</html>"));
end Conversions_Mass;
