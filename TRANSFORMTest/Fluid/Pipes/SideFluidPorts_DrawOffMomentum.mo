within TRANSFORMTest.Fluid.Pipes;
model SideFluidPorts_DrawOffMomentum "Half of the water leaves through a side port; dynamic momentum against steady momentum"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.WaterIF97_pT;
  model Pipe "Water pipe, 1 kg/s in, 0.5 kg/s out of volume 2"
    parameter Modelica.Fluid.Types.Dynamics momentumDynamics;
    parameter Boolean ea;
    parameter Boolean eb;
    package Medium = Modelica.Media.Water.WaterIF97_pT;
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.02,length=4,nV=4),
      iVs={2},
      exposeState_a=ea,
      exposeState_b=eb,
      momentumDynamics=momentumDynamics,
      p_a_start=20.1e5,
      p_b_start=20e5,
      T_a_start=300,
      m_flow_a_start=1,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T main(redeclare package Medium = Medium,m_flow=1,T=300,nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T side(redeclare package Medium = Medium,use_m_flow_in=true,T=300,nPorts=1);
    TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance out(redeclare package Medium = Medium,R=100);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium,p=20e5,T=300,nPorts=1);
    Modelica.Blocks.Sources.Ramp ramp(height=-0.5,duration=20,startTime=5);
  equation
    connect(main.ports[1], pipe.port_a);
    connect(pipe.port_b, out.port_a);
    connect(out.port_b, sink.ports[1]);
    connect(ramp.y, side.m_flow_in);
    connect(side.ports[1], pipe.fluidPorts[1]);
  end Pipe;
  Pipe dynTF(momentumDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,ea=true,eb=false);
  Pipe dynTT(momentumDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,ea=true,eb=true);
  Pipe dynFF(momentumDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,ea=false,eb=false);
  Pipe dynFT(momentumDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,ea=false,eb=true);
  Pipe ss(momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,ea=true,eb=false);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=5,
    x={ss.pipe.port_a.p - dynTF.pipe.port_a.p,ss.pipe.port_a.p - dynTT.pipe.port_a.p,ss.pipe.port_a.p - dynFF.pipe.port_a.p,
        ss.pipe.port_a.p - dynFT.pipe.port_a.p,ss.pipe.m_flows[5]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=60, Tolerance=1e-08), Documentation(info="<html>
<p>Pressure recovered at the pipe inlet by the momentum of the flow that leaves the pipe, in the four state layouts.</p>
</html>"));
end SideFluidPorts_DrawOffMomentum;
