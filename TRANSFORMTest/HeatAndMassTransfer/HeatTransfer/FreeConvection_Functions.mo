within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model FreeConvection_Functions "Nusselt numbers of free convection for a wide range of Rayleigh numbers"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
  parameter SI.PrandtlNumber Pr=0.69 "Prandtl number of a gas";
  parameter SI.PrandtlNumber Pr_water=5.54 "Prandtl number of water";
  SI.RayleighNumber Ra=10^time "Rayleigh number";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={
        log10(FreeConvection.Nu_ChurchillChu_VerticalPlate(Ra, Pr)),
        log10(FreeConvection.Nu_ChurchillChu_HorizontalCylinder(Ra, Pr)),
        log10(FreeConvection.Nu_Churchill_Sphere(Ra, Pr)),
        log10(FreeConvection.Nu_RaithbyHollands_HorizontalPlate_Unstable(Ra, Pr_water)),
        log10(FreeConvection.Nu_RaithbyHollands_HorizontalPlate_Stable(Ra, Pr_water)),
        FreeConvection.Nu_Hollands_HorizontalLayer(Ra, Pr),
        FreeConvection.Nu_Hollands_HorizontalLayer(Ra, Pr_water),
        FreeConvection.Nu_Wright_VerticalLayer(Ra, 20),
        FreeConvection.Nu_Wright_VerticalLayer(Ra, 5)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=9, Interval=0.05, Tolerance=1e-06),
    Documentation(info="<html>
<p>Validation test for the Nusselt numbers of free convection. The time of the run is the logarithm of the Rayleigh number, 1 to 1e9.</p>
<p>Logarithm of the Nusselt number for a gas at x[1]: a vertical plate, x[2]: a horizontal cylinder, x[3]: a sphere; for water at x[4]: a hot horizontal plate that faces up and x[5]: one that faces down.
Nusselt number of x[6]: a horizontal layer of gas, x[7]: of water, x[8] and x[9]: a vertical layer of gas 20 and 5 times as high as it is thick.</p>
<p>Status: validated (reference: x[1], x[2] and x[5] to x[7] a published package of heat transfer correlations, x[3] and x[4] the published equations, x[8] and x[9] those of ISO 15099 with factors with which they meet, all calculated outside Modelica).</p>
</html>"));
end FreeConvection_Functions;
