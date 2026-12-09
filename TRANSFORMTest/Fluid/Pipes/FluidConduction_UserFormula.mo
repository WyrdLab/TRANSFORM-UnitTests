within TRANSFORMTest.Fluid.Pipes;
model FluidConduction_UserFormula "A user's formula that uses the flows between the volumes, their heights and the gravity"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium;
  model Lift "Heat flow proportional to the flow and to the height between two volumes"
    extends TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.PartialFluidConduction;
    parameter Real c(unit="K.s2/m2") "Temperature per specific potential energy";
  equation
    for i in 1:nV - 1 loop
      Q_flows[i] = c*m_flows[i]*Medium.specificHeatCapacityCp(states[i])*g_n*(dheights[i] + dheights[i + 1])/2;
    end for;
  end Lift;
  parameter Real c(unit="K.s2/m2")=10;
  parameter Real nParallel=2;
  parameter SI.Temperature T_in=500;
  parameter SI.AbsolutePressure p_out=1e5;
  parameter SI.MassFlowRate m_flow=1 "Final flow per pipe at the inlet";
  parameter SI.MassFlowRate m_flow_side=0.5 "Flow per pipe into volume 2 from the side";
  parameter SI.Acceleration g_n=5 "Gravity of the pipe";
  parameter SI.Length lengths[4]={0.1,0.2,0.3,0.1};
  parameter SI.Angle angles[4]=Modelica.Constants.pi/180*{90,30,90,60};
  final parameter SI.Length dheights[4]=lengths .* sin(angles);
  final parameter SI.Temperature Ts[4]={T_in - c*g_n*(dheights[1] + dheights[2])/2,T_in - c*g_n*(dheights[2] + dheights[3])/2,
      T_in - c*g_n*(dheights[3] + dheights[4])/2,T_in} "Each volume loses its own heat flow to the next one and the flow brings the rest";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe(nV=4,crossAreas=fill(0.01, 4),dimensions=fill(0.1, 4),dlengths=lengths,angles=angles),
    redeclare model FluidConduction = Lift(c=c),
    nParallel=nParallel,
    iVs={2},
    g_n=g_n,
    calc_Wb=false,
    p_a_start=p_out + Medium.d_const*g_n*sum(dheights),
    p_b_start=p_out,
    T_a_start=T_in,
    m_flow_a_start=nParallel*m_flow/2,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium,use_m_flow_in=true,T=T_in,nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,p=p_out,T=T_in,nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T side(redeclare package Medium = Medium,m_flow=nParallel*m_flow_side,T=T_in,nPorts=1);
  Modelica.Blocks.Sources.Ramp ramp(height=nParallel*m_flow/2,offset=nParallel*m_flow/2,duration=10,startTime=20);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=5,
    x={pipe.mediums[1].T,pipe.mediums[2].T,pipe.mediums[3].T,pipe.mediums[4].T,pipe.fluidConduction.Q_flows[2]},
    x_reference={Ts[1],Ts[2],Ts[3],Ts[4],(m_flow + m_flow_side)*Medium.cp_const*(T_in - Ts[2])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ramp.y, source.m_flow_in);
  connect(source.ports[1], pipe.port_a);
  connect(side.ports[1], pipe.fluidPorts[1]);
  connect(pipe.port_b, outlet.ports[1]);
  annotation (experiment(StopTime=400, Tolerance=1e-09), Documentation(info="<html>
<p>A formula that extends <code>PartialFluidConduction</code> in the pipe's <code>FluidConduction</code>: heat carried up with the flow, in proportion to the height between two volumes. Fluid at the inlet temperature enters volume 2 from the side, so the flows between the volumes differ, and the gravity is not the standard one. In steady state each volume is colder than the inlet by its own heat flow over the heat capacity flow, and the last volume has the inlet temperature.</p>
</html>"));
end FluidConduction_UserFormula;
