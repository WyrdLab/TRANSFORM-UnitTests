within TRANSFORMTest.HeatAndMassTransfer.MassTransfer;
model Sherwood_LongPipe "Laminar Sherwood numbers of long pipes, at rest and with reversed flow"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater(extraPropertiesNames={"A","B"}) "Density 995.586 kg/m3, viscosity 1e-3 Pa.s";
  parameter SI.Length D=0.02 "Pipe diameter";
  parameter SI.Length dL[4]={1,2,3,4} "Segment lengths";
  parameter SI.DiffusionCoefficient D_ab[2]={2e-9,5e-9} "Diffusion coefficients of the substances in the water";
  parameter Real Gz0[4]={0.1,1,8,100} "Re*Sc*D/L of the first substance at the start, L = sum(dL)";
  constant SI.Time tau=1 "Time in which the flow goes from its start value to the opposite one";
  constant SI.DynamicViscosity mu=1e-3 "Viscosity of the water";
  constant SI.Density rho=995.586 "Density of the water";
  Real f=1 - 2*time/tau "Flow divided by its start value";
  SI.ReynoldsNumber Res[4]=f*Gz0*sum(dL)*rho*D_ab[1]/(mu*D) "Reynolds number, negative against the flow direction";
  SI.Velocity vs[4]=Res*mu/(rho*D) "Velocity";
  SI.Area crossArea=Modelica.Constants.pi*D^2/4 "Flow area";
  Water.ThermodynamicState states[4]=Water.setState_pTX(fill(1e5, 4), fill(300, 4));
  Real Sh_f[2]={TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow.Sh_Laminar_Local_Developed_Circular_SiederTate(
      Gz*f*7/(300*0.05), 300, 7, 0.05) for Gz in {50,(3.66/1.86)^3}} "The function by itself, the second one starts where both laws meet";
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.ConvectionMedia wall(n=4, nC=2, redeclare package Medium = Water, states=states, Ts_wall=fill(300, 4),
    m_flows=vs*rho*crossArea, dimensions=fill(D, 4), dlengths=dL,
    redeclare model MassTransferCoeff = TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models.Shs_SinglePhase_Overall(Ds_ab=fill(D_ab, 4)))
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_wall(nPorts=4, nC=2, C=fill({3,1}, 4))
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_fluid(nPorts=4, nC=2, C=fill({1,2}, 4))
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D.Shs_SinglePhase_Overall pipe(redeclare package Medium = Water, nMT=4,
    states=states, Ts_wall=fill(300, 4), CsM_fluid=fill(0, 4, 2), vs=vs, dimensions=fill(D, 4), crossAreas=fill(crossArea, 4), dlengths=dL,
    roughnesses=fill(2.5e-5, 4), surfaceAreas=Modelica.Constants.pi*D*dL, CsM_start=fill(0, 4, 2),
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_abs0=D_ab))
    annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_pipe(nPorts=4, nC=2, C=fill({3,1}, 4))
    annotation (Placement(transformation(extent={{60,-20},{40,0}})));
  TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.Shs_SinglePhase_2Region pipe2(redeclare package Medium = Water,
    nMT=4, nSurfaces=1, states=states, Ts_wall=fill(300, 4, 1), CsM_fluid=fill(0, 4, 2), vs=vs, dimensions=fill(D, 4), crossAreas=fill(crossArea, 4), dlengths=dL,
    roughnesses=fill(2.5e-5, 4), surfaceAreas=Modelica.Constants.pi*D*[dL], CsM_start=fill(0, 4, 2),
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_abs0=D_ab))
    annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_pipe2(nPorts=4, nC=2, C=fill({3,1}, 4))
    annotation (Placement(transformation(extent={{60,-80},{40,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={wall.massTransferCoeff.Shs[1, 1],wall.massTransferCoeff.Shs[2, 1],
        wall.massTransferCoeff.Shs[3, 1],wall.massTransferCoeff.Shs[4, 1],wall.port_a[1].n_flow[2],
        pipe.alphasM[3, 1],pipe2.massPorts[2, 1].n_flow[2],Sh_f[1],Sh_f[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(C_wall.port, wall.port_a);
  connect(wall.port_b, C_fluid.port);
  connect(C_pipe.port, pipe.massPorts);
  connect(C_pipe2.port, pipe2.massPorts[:, 1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the lower limit of <code>Sh_Laminar_Local_Developed_Circular_SiederTate</code> and for the models that use it. Water with two dissolved
substances flows through pipes of 20 mm and 10 m at <code>Re*Sc*D/L</code> of 0.1, 1, 8 and 100. The flow falls to zero at 0.5 s and is reversed after it.</p>
<p>x[1] to x[4]: Sherwood number of the first substance for the four flows in <code>Shs_SinglePhase_Overall</code>. x[5]: molar flow
rate of the second substance at the lowest flow, toward the wall. x[6]: mass transfer coefficient at the third flow in the class of the same name for pipes. x[7]:
molar flow rate of the second substance at the second flow in <code>Shs_SinglePhase_2Region</code>. x[8]: the function by itself for a pipe of 50 mm and 7 m. x[9]:
the function at the start where the two laws meet, within 0.1 %.</p>
<p>Status: validated (reference: equation of Sieder and Tate, and 3.66 where it gives less, Incropera and DeWitt, Fundamentals of Heat and Mass Transfer, chapter 8,
by hand).</p>
</html>"));
end Sherwood_LongPipe;
