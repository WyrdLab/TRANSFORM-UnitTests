within TRANSFORMTest.Fluid.Pipes;
model OpenEnds_LightGasStart "Start of a heated pipe with a light gas, one pressure, momentum flows and steady momentum"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.IdealGases.MixtureGases.CombustionAir (
      mediumName="HydrogenNitrogen",
      data={Modelica.Media.IdealGases.Common.SingleGasesData.H2,Modelica.Media.IdealGases.Common.SingleGasesData.N2},
      fluidConstants={Modelica.Media.IdealGases.Common.FluidData.H2,Modelica.Media.IdealGases.Common.FluidData.N2},
      substanceNames={"Hydrogen","Nitrogen"},
      reference_X={0.3,0.7},
      extraPropertiesNames={"a"});
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  package Heat = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
  // Loss coefficient 2 on the flow segment
  model Flow = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable (A=2, B=0, C=1, use_I_flows=true);
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.06, length=3, nV=4),
    redeclare model FlowModel = Flow,
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens=fill(4500, 4)),
    exposeState_a=true, exposeState_b=false, useLumpedPressure=true, momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    p_a_start=1.24e5, p_b_start=1.24e5, T_a_start=320, T_b_start=500, X_a_start={0.05,0.95}, m_flow_a_start=0.08)
    annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, m_flow=0.08, T=320, X={0.05,0.95}, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{10,-10},{30,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=1.2e5, T=900, X={0.6,0.4}, nPorts=1) "T and X do not matter once the gas flows out"
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={-pipe.port_b.m_flow,pipe.port_a.p - pipe.port_b.p,pipe.mediums[4].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-60,0},{-30,0}}, color={0,127,255}));
  connect(pipe.port_b, resistance.port_a) annotation (Line(points={{-10,0},{13,0}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{27,0},{60,0}}, color={0,127,255}));
  annotation (experiment(StopTime=20, Interval=0.2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start of the momentum balance. With <code>use_I_flows = true</code> and a steady balance, a second solution near the speed of sound, 22 kg/s, satisfies the equations at
the start; the start must find the flow near the 0.08 kg/s that enter. The steady state after about 1 s is the second check.</p>
<p>x[1]: mass flow rate at the outlet. x[2]: pressure drop. x[3]: temperature of the last volume.</p>
<p>Status: validated for the steady state (reference: momentum balance with two velocity heads lost, energy balance and heat capacities of the NIST Chemistry WebBook, calculated outside
Modelica; within 0.2 %). The first second is regression-locked only.</p>
</html>"));
end OpenEnds_LightGasStart;
