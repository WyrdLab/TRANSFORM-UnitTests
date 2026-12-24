within TRANSFORMTest.Media;
model Saturation_PowerLaw "Saturated states of BaseProperties2Phase, vapor pressure of Therminol 66 and diffusion coefficients by a power law"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  SI.Pressure p=(5 + 120*s)*1e5 "Pressure of the water";
  TRANSFORM.Media.BaseProperties2Phase water(state=Modelica.Media.Water.StandardWater.setState_ph(p, 1.5e6))
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.PowerLawTemperature record_data(
    nC=1,
    T=800 + 300*s,
    use_RecordData=true) "Row 1 of the table" annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.PowerLawTemperature own_data(
    nC=2,
    T=300 + 600*s,
    D_abs0={2e-10,3e-9},
    ns={1.75,2}) "Own coefficients" annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={water.h_lv/1e6,water.rho_lsat + water.rho_vsat,water.sigma/1e-3,water.cp_lsat,water.cp_vsat,water.mu_lsat/1e-4 + water.mu_vsat/1e-5,
      water.lambda_lsat + 10*water.lambda_vsat,TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66.vaporPressure_T(423.15 + 200*s),record_data.D_abs[1]/1e-9,(own_data.D_abs[1] + own_data.D_abs[2])/1e-4})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the saturated states of <code>Media.BaseProperties2Phase</code>, for <code>vaporPressure_T</code> of Therminol 66 and for
<code>Media.ClosureModels.MassDiffusionCoefficient.Models.PowerLawTemperature</code>.</p>
<p>x[1] to x[7]: water from 5 to 125 bar: heat of vaporization in MJ/kg, sum of the densities of liquid and vapor, surface tension in 1e-3 N/m, heat capacity of the liquid and of the vapor, viscosity of the liquid in
1e-4 Pa.s plus that of the vapor in 1e-5 Pa.s, conductivity of the liquid plus ten times that of the vapor. x[8]: vapor pressure of Therminol 66 from 150 to 350 degC. x[9]: diffusion coefficient of tritium fluoride in
FLiBe from 800 to 1100 K, in 1e-9 m2/s. x[10]: sum of two diffusion coefficients with own data, in 1e-4 m2/s.</p>
<p>Status: validated (reference: IAPWS formulations of CoolProp; table of the supplier of Therminol 66, 1998; the power law by hand, with the coefficients of Stempien, 2015, eq. 2.15).</p>
</html>"));
end Saturation_PowerLaw;
