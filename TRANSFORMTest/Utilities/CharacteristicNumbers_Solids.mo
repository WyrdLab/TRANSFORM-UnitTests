within TRANSFORMTest.Utilities;
model CharacteristicNumbers_Solids "Biot number and time constants, functions beside models, and Bond and Knudsen number"
  extends TRANSFORM.Icons.Example;
  import CN = TRANSFORM.Utilities.CharacteristicNumbers;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.CoefficientOfHeatTransfer alpha=250;
  parameter SI.ThermalConductivity lambda=16;
  parameter SI.Density d=7900;
  parameter SI.SpecificHeatCapacity cp=500;
  parameter SI.Area surfaceArea=0.3;
  parameter SI.Volume V=0.004;
  parameter SI.ThermalResistance R=0.02;
  parameter SI.DiffusionCoefficient D_ab=3e-10;
  SI.Length L=0.01*(1 + 2*time/t_end) "10 to 30 mm";
  CN.Models.BiotNumber biot(alpha=alpha, L=L, lambda=lambda);
  CN.Models.BiotNumber_general biot_lengths(R_conv=1/(alpha*surfaceArea), L=L, lambda=lambda, surfaceArea=surfaceArea);
  CN.Models.BiotNumber_general biot_resistances(use_R_cond_int=true, R_conv=R, R_cond_int=L/(lambda*surfaceArea), L=1, lambda=1, surfaceArea=1);
  CN.Models.DiffusiveHeatTimeConstant heat(L=L, d=d, cp=cp, lambda=lambda);
  CN.Models.DiffusiveHeatTimeConstant heat_alpha(use_alpha_d=true, L=L, alpha_d=lambda/(d*cp), d=1, cp=1, lambda=1);
  CN.Models.DiffusiveMassTimeConstant mass(L=L, D_ab=D_ab);
  CN.Models.LumpedHeatTimeConstant lumped(R=R, d=d, cp=cp, V=V*(1 + time/t_end));
  CN.Models.LumpedHeatTimeConstant lumped_C(use_C=true, R=R, C=d*cp*V*(1 + time/t_end), d=1, cp=1, V=1);
  Real gap=abs(biot.y/CN.BiotNumber(alpha, L, lambda) - 1) + abs(heat.y/CN.DiffusiveHeatTimeConstant(lambda/(d*cp), L) - 1)
      + abs(heat_alpha.y/heat.y - 1) + abs(mass.y/CN.DiffusiveMassTimeConstant(D_ab, L) - 1)
      + abs(lumped.y/CN.LumpedHeatTimeConstant(R, d*cp*V*(1 + time/t_end)) - 1) + abs(lumped_C.y/lumped.y - 1)
    "Relative differences between functions and models of the same number";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={biot.y,biot_lengths.y,biot_resistances.y,heat.y,CN.DiffusiveMassTimeConstant(D_ab, L),lumped.y,
        CN.BondNumber(9.81, 958, 0.6, L, 0.0589),CN.KnudsenNumber(68e-9, 1e-5*(1 + time/t_end)),gap})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the models of <code>TRANSFORM.Utilities.CharacteristicNumbers.Models</code> and for functions of the package above it. A steel body whose
length grows from 10 to 30 mm.</p>
<p>x[1], x[2], x[3]: Biot number from a heat transfer coefficient, from a convective resistance, and from two resistances. x[4], x[5]: time constant of
heat conduction and of mass diffusion over the length. x[6]: time constant of a body with one temperature whose volume doubles. x[7]: Bond number of water and
steam at 1 atm. x[8]: Knudsen number of air in a channel of 10 to 20 um. x[9]: differences between functions and models, 0 when they agree.</p>
<p>Status: validated (reference: the definitions, by hand).</p>
</html>"));
end CharacteristicNumbers_Solids;
