within TRANSFORMTest.Utilities;
model CharacteristicNumbers_Flow "Dimensionless numbers of a flow that turns, with changing viscosity and diffusion"
  extends TRANSFORM.Icons.Example;
  import CN = TRANSFORM.Utilities.CharacteristicNumbers;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.Length D=0.02 "Diameter for the heat and momentum numbers";
  parameter SI.Area A=5e-4 "Flow area, not that of a circle of diameter D";
  parameter SI.Density rho=998;
  parameter SI.SpecificHeatCapacity cp=4180;
  parameter SI.ThermalConductivity lambda=0.6;
  parameter SI.Velocity v_start=3;
  parameter SI.MassFlowRate m_flow_start=0.5;
  SI.Velocity v=v_start*(1 - 2*time/t_end) "3 to -3 m/s";
  SI.MassFlowRate m_flow=m_flow_start*(1 - 3*time/t_end) "0.5 to -1 kg/s";
  SI.DynamicViscosity mu=1.1e-3*(1 + time/t_end);
  SI.DiffusionCoefficient D_ab=2e-9*(1 + 0.5*time/t_end);
  Real Pr=CN.PrandtlNumber(mu, cp, lambda) "Prandtl number";
  Real Sc=CN.SchmidtNumber(mu, rho, D_ab) "Schmidt number";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={CN.ReynoldsNumber(v, rho, mu, D),CN.ReynoldsNumber_m_flow(m_flow, mu, D, A),Pr,Sc,CN.LewisNumber(Sc, Pr),
        CN.NusseltNumber(1500*(1 + time/t_end), D, lambda),CN.HeatTransferCoeffient(60*(1 + time/t_end), D, lambda),CN.SherwoodNumber(4e-5, 0.03, D_ab),CN.CoefficientOfFriction(2.5, rho, v_start*(1 + time/t_end)),CN.PecletNumber(CN.ReynoldsNumber(v, rho, mu, D), Pr)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for functions of <code>TRANSFORM.Utilities.CharacteristicNumbers</code>. Water whose viscosity and diffusion coefficient rise; the velocity and the mass
flow rate are independent of each other and both turn.</p>
<p>x[1], x[2]: Reynolds number from the velocity and from the mass flow rate. x[3], x[4], x[5]: Prandtl, Schmidt and Lewis number. x[6]: Nusselt number
for 1500 to 3000 W/(m2.K). x[7]: heat transfer coefficient for a Nusselt number of 60 to 120. x[8]: Sherwood number. x[9]: friction coefficient of 2.5 Pa at a velocity from 3
to 6 m/s. x[10]: Peclet number of the heat transfer.</p>
<p>Status: validated (reference: the definitions, by hand).</p>
</html>"));
end CharacteristicNumbers_Flow;
