within TRANSFORMTest.Fluid.Pipes;
model Boiling_WaterFromTables "Water from tables in a heated and a cooled pipe: from liquid to steam and from steam to liquid"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  parameter Integer nV=10 "Number of volumes of each pipe";
  parameter SI.AbsolutePressure p=70e5 "Pressure at the outlets";
  parameter SI.SpecificEnthalpy h_in[2]={1.0e6,3.0e6} "Enthalpies at the inlets: liquid and steam";
  parameter SI.HeatFlowRate Q_flow[2]={2.1e6,-2.1e6} "Heat flow into each pipe at the end";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe[2](
    redeclare each package Medium = Medium,
    each p_a_start=p,
    h_a_start=h_in,
    h_b_start=h_in,
    each use_Ts_start=false,
    each m_flow_a_start=1,
    each use_HeatTransfer=true,
    redeclare each model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.03, length=20, nV=nV),
    redeclare each model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_5Region)
    "Heated and cooled pipe";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source[2](redeclare each package Medium = Medium, each m_flow=1, h=h_in, each nPorts=1) "Inlets";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink[2](redeclare each package Medium = Medium, each p=p, h=h_in, each nPorts=1) "Outlets";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow_multi heat[2](each nPorts=nV, each use_port=true, each Q_flow=fill(0, nV)) "Heat flows";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={pipe[1].mediums[nV].T,pipe[1].heatPorts[5, 1].T,pipe[1].heatPorts[nV, 1].T,pipe[2].mediums[nV].T,pipe[2].heatPorts[5, 1].T,sum(pipe[1].ms)})
    "Outlet and wall temperatures of the heated and the cooled pipe, mass in the heated pipe"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:2 loop
    heat[i].Q_flow_ext = fill(Q_flow[i]/nV*min(1, time/50), nV);
    connect(source[i].ports[1], pipe[i].port_a);
    connect(pipe[i].port_b, sink[i].ports[1]);
    connect(heat[i].port, pipe[i].heatPorts[:, 1]);
  end for;
  annotation (
    experiment(StopTime=200, Interval=2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>One pipe turns liquid into superheated steam, the other superheated steam into liquid, at 70 bar.</p>
<ul>
<li>x[1]: temperature at the outlet of the heated pipe.</li>
<li>x[2], x[3]: temperature of its wall in the middle and at the end.</li>
<li>x[4], x[5]: temperatures of the fluid at the outlet and of the wall in the middle of the cooled pipe.</li>
<li>x[6]: mass in the heated pipe.</li>
</ul>
<p>Status: validated (reference: the same pipes with Modelica.Media.Water.StandardWater).</p>
</html>"));
end Boiling_WaterFromTables;
