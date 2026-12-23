within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model EPRI_CriticalHeatFlux "EPRI correlation: critical heat flux, critical quality and measured critical powers of a rod bundle"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
  package Water = Modelica.Media.Water.StandardWater;
  constant SI.Pressure p_crit=22.064e6 "Critical pressure of water";
  // Part 1: the correlation itself, while the local heat flux rises
  SI.HeatFlux q=0.5e6 + 1.5e6*time "Local heat flux";
  SI.HeatFlux CHF=F.EPRI_flux(q, q, 0.1, 3000, -0.3, 15.5e6/p_crit) "All correction factors off";
  SI.HeatFlux CHF_factors=F.EPRI_flux(q, 0.8*q, 0.2, 1500, -0.2, 12e6/p_crit, 1.5, true, true) "All correction factors on";
  Real x_CHF=F.EPRI_quality(q, q, 0, 3000, 15.5e6/p_crit) "All correction factors off";
  Real x_CHF_factors=F.EPRI_quality(q, 0.8*q, 0, 1500, 12e6/p_crit, 1.5, true, true) "All correction factors on";
  SI.HeatFlux CHF_low=F.EPRI_flux(0.1*q, 0.1*q, 0.1, 3000, -0.3, 15.5e6/p_crit) "As CHF at a tenth of the heat flux";
  // Part 2: 11 tests of a bundle of 2 x 2 rods in a square channel, cosine power profile
  parameter Integer m=11 "Number of tests";
  parameter Integer n=50 "Number of axial positions";
  parameter SI.Temperature Ts_in[m]=273.15 .+ {254.33,251.19,250.61,251.05,251.17,275.29,273.41,271.56,271.12,265.52,269.14} "Inlet temperature";
  parameter SI.Pressure ps[m]=1e6*{12.55,12.30,12.37,12.11,12.11,13.02,12.90,12.47,12.47,12.16,12.20} "Pressure";
  parameter Real Gs[m]={585.68,740.34,740.97,889.43,889.61,542.19,547.46,701.66,702.05,860.17,852.36} "Mass flux [kg/(m2.s)]";
  parameter SI.Power Ps[m]=1e3*{46.06,51.03,52.00,55.98,55.98,39.98,40.67,45.00,45.00,50.01,49.00} "Measured critical power of one rod";
  parameter SI.Length D=0.0095 "Rod diameter";
  parameter SI.Length L=2.0 "Heated length";
  parameter SI.Area A=0.02675^2 - 4*Modelica.Constants.pi/4*D^2 "Flow area";
  parameter Real a[3]={0.8187458177,0.6812541823,2.436354311} "Constants of the power profile";
  parameter Real z[n]={i/n for i in 1:n} "Position over heated length";
  parameter Real shape[n]={a[1] + a[2]*cos(2*a[3]*(z[i] - 0.5)) for i in 1:n} "Local over average heat flux";
  parameter Real heated[n]={a[1]*z[i] + 0.5*a[2]/a[3]*(sin(2*a[3]*(z[i] - 0.5)) + sin(a[3])) for i in 1:n}
    "Part of the power given up to this position";
  parameter SI.SpecificEnthalpy hs_l[m]={Water.bubbleEnthalpy(Water.setSat_p(ps[k])) for k in 1:m} "Saturated liquid";
  parameter SI.SpecificEnthalpy hs_lv[m]={Water.dewEnthalpy(Water.setSat_p(ps[k])) - hs_l[k] for k in 1:m} "Heat of vaporization";
  parameter Real xs_in[m]={(Water.specificEnthalpy_pT(ps[k], Ts_in[k]) - hs_l[k])/hs_lv[k] for k in 1:m} "Inlet quality";
  Real f=0.6 + 0.8*time "Rod power over measured critical power";
  Real ratio[m,n] "Critical over local heat flux";
  Real ratio_min "Smallest ratio along the rod, average of the tests; 1 where the correlation predicts the critical power";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={CHF,CHF_factors,x_CHF,x_CHF_factors,ratio_min,CHF_low})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  parameter SI.HeatFlux qs[m]=Ps/(Modelica.Constants.pi*D*L) "Average heat flux at the measured critical power";
equation
  for k in 1:m loop
    for i in 1:n loop
      ratio[k, i] = F.EPRI_flux(
        f*qs[k]*shape[i],
        f*qs[k]*heated[i]/z[i],
        xs_in[k] + 4*f*Ps[k]*heated[i]/(Gs[k]*A*hs_lv[k]),
        Gs[k],
        xs_in[k],
        ps[k]/p_crit,
        1.0,
        true,
        true)/(f*qs[k]*shape[i]);
    end for;
  end for;
  ratio_min = sum({min(ratio[k, :]) for k in 1:m})/m;
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>EPRI_flux</code> and <code>EPRI_quality</code> while the heat flux rises from 0.5 to 2 MW/m2.</p>
<p>x[1], x[2]: critical heat flux with all correction factors off, and with the grid, cold wall and nonuniform factors on. x[3], x[4]:
critical quality for the same two cases. x[5]: 11 measured critical powers of a bundle of 2 x 2 rods at 12 to 13 MPa: the smallest ratio
of critical to local heat flux along the rod, averaged over the tests, while the rod power rises from 0.6 to 1.4 times the measured critical
power. At the measured power, t = 0.5 s, an exact correlation gives 1. x[6]: as x[1] at a tenth of the heat flux.</p>
<p>The bundle is one channel with average conditions, so x[5] shows that the units are right, not how accurate the correlation is.</p>
<p>Status: validated (reference: x[1] to x[4] and x[6] the correlation written out outside Modelica; x[5] tests published
in <i>Critical Heat Flux Phenomena at High Pressure and Low Mass Fluxes</i>, OSTI 1183661, 2014, Table 2-4).</p>
</html>"));
end EPRI_CriticalHeatFlux;
