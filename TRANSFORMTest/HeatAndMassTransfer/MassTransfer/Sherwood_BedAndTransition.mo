within TRANSFORMTest.HeatAndMassTransfer.MassTransfer;
model Sherwood_BedAndTransition "Sherwood numbers of a packed bed of spheres and of a pipe between laminar and turbulent flow"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase;
  parameter SI.Length d=0.004 "Diameter of the spheres";
  parameter Real eps=0.4 "Void fraction of the bed";
  parameter SI.Density rho=1000 "Density of the water";
  parameter SI.DynamicViscosity mu=1e-3 "Viscosity of the water";
  parameter SI.DiffusionCoefficient D_ab=2e-9 "Diffusion coefficient of the solute";
  constant SI.Time tau=1 "Time in which the flows go through their range";
  SI.Velocity v=0.005 + 0.995*time/tau "Superficial velocity in the bed";
  SI.ReynoldsNumber Re_bed=rho*v*d/(mu*(1 - eps)) "Reynolds number of the bed";
  SI.ReynoldsNumber Re_pipe=2100 + 7900*time/tau "Reynolds number of the pipe";
  Real Sh_bed=F.ExternalFlow.Sh_Overall_Local_Developed_Sphere_Stempien(Re_bed, mu/(rho*D_ab)) "Bed, solute in water";
  TRANSFORM.Units.CoefficientOfMassTransfer alphaM=Sh_bed*D_ab*(1 - eps)/(eps*d) "Mass transfer coefficient of the bed";
  Real Sh_bed_1=F.ExternalFlow.Sh_Overall_Local_Developed_Sphere_Stempien(Re_bed, 1) "Bed, Schmidt number 1";
  Real Sh_pipe=F.InternalFlow.Sh_Transition_Local_Developed_Circular_Whitaker(Re_pipe, mu/(rho*D_ab)) "Pipe, solute in water";
  Real Sh_pipe_2=F.InternalFlow.Sh_Transition_Local_Developed_Circular_Whitaker(Re_pipe, 2) "Pipe, Schmidt number 2";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={Sh_bed,alphaM,Sh_bed_1,Sh_pipe,Sh_pipe_2})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Sh_Overall_Local_Developed_Sphere_Stempien</code> and <code>Sh_Transition_Local_Developed_Circular_Whitaker</code>.
Water with a solute (Schmidt number 500) flows through a bed of spheres of 4 mm with a void fraction of 0.4, at Reynolds numbers from 33 to 6667,
and through a pipe at Reynolds numbers from 2100 to 10000.</p>
<p>x[1]: Sherwood number of the bed. x[2]: mass transfer coefficient that follows from it. x[3]: bed with a Schmidt number of 1.
x[4], x[5]: pipe with a Schmidt number of 500 and of 2.</p>
<p>Status: bed validated (reference: Whitaker's equation as given by Sassanis et al., Chemical Engineering Journal, 2020, by hand). Pipe
compared with the published equation by hand; its coefficients were taken from secondary sources, not from the original paper.</p>
</html>"));
end Sherwood_BedAndTransition;
