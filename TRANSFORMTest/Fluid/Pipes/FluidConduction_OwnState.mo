within TRANSFORMTest.Fluid.Pipes;
model FluidConduction_OwnState "Conduction with a conductivity that depends on the temperature"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  parameter SI.AbsolutePressure p=1e5;
  parameter SI.Temperature T_hot=800;
  parameter SI.Temperature T_cold=450;
  parameter SI.Length lengths[3]={0.1,0.2,0.05};
  parameter SI.Area crossAreas[3]={0.1,0.2,0.1};
  SI.ThermalConductivity ks[3]={Medium.thermalConductivity(Medium.setState_pTX(pipe.mediums[i].p, pipe.mediums[i].T)) for i in 1:3}
    "Conductivity at the pressure and temperature of each volume";
  SI.HeatFlowRate Q_flows[2]={(pipe.mediums[i].T - pipe.mediums[i + 1].T)/(lengths[i]/(2*ks[i]*crossAreas[i]) + lengths[i + 1]/(2*ks[i + 1]*crossAreas[i + 1])) for i in 1:2}
    "Heat flow rates between the volumes";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(nV=3,crossAreas=crossAreas,dimensions=fill(0.3, 3),dlengths=lengths),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear(dp_nominal=10,m_flow_nominal=0.1),
    redeclare model FluidConduction = TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    T_a_start=T_hot,
    T_b_start=T_cold,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary(redeclare package Medium = Medium,p=p,T=T_hot,nPorts=1);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={pipe.fluidConduction.Q_flows[1],pipe.fluidConduction.Q_flows[2],pipe.mediums[1].T,pipe.mediums[3].T},
    x_reference={Q_flows[1],Q_flows[2],pipe.mediums[1].T,pipe.mediums[3].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(boundary.ports[1], pipe.port_a);
  annotation (experiment(StopTime=500, Tolerance=1e-09), Documentation(info="<html>
<p>Three volumes of sodium that start at different temperatures and even out by conduction. The conductivity of each volume is the one at its own temperature.</p>
</html>"));
end FluidConduction_OwnState;
