within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model McCarthyWolf_Coefficients "Nusselt number of a gas in a tube with a hot wall, with the coefficients of the source and with others"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
  parameter SI.Temperature T=300 "Temperature of the gas";
  constant SI.Time tau=1 "Time in which the flow and the wall go through their range";
  SI.ReynoldsNumber Re=1e4*(1 + 19*time/tau) "Reynolds number";
  SI.Temperature T_wall=T*(1 + 3*time/tau) "Temperature of the wall";
  SI.NusseltNumber Nu=F.Nu_McCarthyWolf(Re, 0.7, T/T_wall) "Coefficients of the source";
  SI.NusseltNumber Nu_cold=F.Nu_McCarthyWolf(Re, 0.7, 1) "Wall at the temperature of the gas";
  SI.NusseltNumber Nu_far=F.Nu_McCarthyWolf(Re, 2, T/T_wall, A=0.02, B=1, alpha=0.78, beta=1, gamma=0.5) "Other coefficients";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={Nu,Nu_cold,Nu_far})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the function <code>Nu_McCarthyWolf</code>: a gas in a tube at Reynolds numbers from 10000 to 200000, while the wall
goes from the temperature of the gas to four times that.</p>
<p>x[1]: Prandtl number 0.7 and the coefficients of the source. x[2]: the same with a wall as cold as the gas. x[3]: Prandtl number 2, with every
coefficient changed.</p>
<p>Status: validated (reference: the equation of McCarthy and Wolf by hand).</p>
</html>"));
end McCarthyWolf_Coefficients;
