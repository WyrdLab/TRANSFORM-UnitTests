within TRANSFORMTest.Units;
model Conversions_Thermal "Temperatures, temperature differences and thermal properties in all units, both directions, and the model Conversion"
  extends TRANSFORM.Icons.Example;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_ref=1 "Unit of time";
  Real u=300 + 100*time/t_ref "Value to convert, from 300 to 400";
  TRANSFORM.Units.Conversions.Models.Conversion toF(redeclare function convert = C.Temperature_K.to_degF, k=2)
    annotation (Placement(transformation(extent={{0,0},{20,20}})));
  TRANSFORM.Units.Conversions.Models.Conversion fromC(use_port=false, val=u, redeclare function convert = C.Temperature_K.from_degC, k=-0.5)
    annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  Modelica.Blocks.Sources.RealExpression signal(y=u) annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=30, x={
        C.Temperature_K.to_K(u),C.Temperature_K.from_K(u),C.Temperature_K.to_degC(u),C.Temperature_K.from_degC(u),
        C.Temperature_K.to_degR(u),C.Temperature_K.from_degR(u),C.Temperature_K.to_degF(u),C.Temperature_K.from_degF(u),
        C.TemperatureDifference_dK.to_degCorK_diff(u),C.TemperatureDifference_dK.from_degCorK_diff(u),C.TemperatureDifference_dK.to_degForR_diff(u),C.TemperatureDifference_dK.from_degForR_diff(u),
        C.SpecificHeatAndEntropy_J_kgK.to_J_kgK(u),C.SpecificHeatAndEntropy_J_kgK.from_J_kgK(u),C.SpecificHeatAndEntropy_J_kgK.to_btu_lbdegF(u),C.SpecificHeatAndEntropy_J_kgK.from_btu_lbdegF(u),
        C.SpecificHeatAndEntropy_J_kgK.to_cal_gK(u),C.SpecificHeatAndEntropy_J_kgK.from_cal_gK(u),
        C.SpecificEnergy_J_kg.to_J_kg(u),C.SpecificEnergy_J_kg.from_J_kg(u),
        C.CoefficientOfHeatTransfer_W_m2K.to_W_m2K(u),C.CoefficientOfHeatTransfer_W_m2K.from_W_m2K(u),C.CoefficientOfHeatTransfer_W_m2K.to_btu_hrft2degF(u),C.CoefficientOfHeatTransfer_W_m2K.from_btu_hrft2degF(u),
        C.ThermalConductivity_W_mK.to_W_mK(u),C.ThermalConductivity_W_mK.from_W_mK(u),C.ThermalConductivity_W_mK.to_btu_hrftdegF(u),C.ThermalConductivity_W_mK.from_btu_hrftdegF(u),
        toF.y,fromC.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(signal.y, toF.u) annotation (Line(points={{-19,10},{-2,10}}, color={0,0,127}));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions of <code>TRANSFORM.Units.Conversions.Functions</code> for these quantities. Each converts the same number, so every unit gives its own line in time.</p>
<p>x[1] to x[8]: <code>Temperature_K</code>. x[9] to x[12]: <code>TemperatureDifference_dK</code>. x[13] to x[18]: <code>SpecificHeatAndEntropy_J_kgK</code>. x[19] to x[20]: <code>SpecificEnergy_J_kg</code>. x[21] to x[24]: <code>CoefficientOfHeatTransfer_W_m2K</code>. x[25] to x[28]: <code>ThermalConductivity_W_mK</code>. x[29], x[30]: the model <code>Conversion</code> with an input port and with a given value, each with a factor and a function with an offset. In each group the functions stand in the order of the code.</p>
<p>Status: validated (reference: calculated outside Modelica from the definitions of the units: 0 degC = 32 degF = 273.15 K, 1 degF = 5/9 K, calorie 4.1868 J, Btu the heat of 1 degF in one pound at 1 cal/(g.K), foot 0.3048 m). Limit: relative 1e-6.</p>
</html>"));
end Conversions_Thermal;
