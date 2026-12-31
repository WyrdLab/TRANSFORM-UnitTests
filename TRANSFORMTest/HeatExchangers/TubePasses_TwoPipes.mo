within TRANSFORMTest.HeatExchangers;
model TubePasses_TwoPipes "One shell pass and two tube passes from two pipes, against the balances of the volumes and the effectiveness"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater "Water with constant properties";
  model Exchanger "Shell with two heat transfer surfaces and tubes that turn once"
    parameter Integer nV "Volumes along the shell";
    parameter SI.Area A_shell=2 "Area of one tube pass, on the shell side";
    parameter SI.Area A_tube=1.7 "Area of one tube pass, inside";
    model Coefficient_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=2000);
    model Coefficient_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=3000);
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface shell(
      redeclare package Medium = Water,
      use_HeatTransfer=true,
      redeclare model HeatTransfer = Coefficient_shell,
      p_a_start=2e5,
      T_a_start=300,
      m_flow_a_start=1.5,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
          nV=nV,
          nSurfaces=2,
          dimension=0.1,
          length=3,
          surfaceArea={A_shell,A_shell}));
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface tube(
      redeclare package Medium = Water,
      use_HeatTransfer=true,
      redeclare model HeatTransfer = Coefficient_tube,
      p_a_start=2e5,
      T_a_start=350,
      m_flow_a_start=1,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
          nV=2*nV,
          dimension=0.05,
          length=6,
          surfaceArea={2*A_tube}));
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in(redeclare package Medium = Water, m_flow=1.5, T=300, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in(redeclare package Medium = Water, m_flow=1, T=350, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out(redeclare package Medium = Water, p=2e5, T=300, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out(redeclare package Medium = Water, p=2e5, T=350, nPorts=1);
    SI.HeatFlowRate Q_flow=sum(shell.heatPorts.Q_flow) "Heat flow into the shell";
    SI.Temperature T_turn=tube.mediums[nV].T "Temperature where the tubes turn";
  equation
    connect(shell_in.ports[1], shell.port_a);
    connect(shell.port_b, shell_out.ports[1]);
    connect(tube_in.ports[1], tube.port_a);
    connect(tube.port_b, tube_out.ports[1]);
    for i in 1:nV loop
      connect(tube.heatPorts[i, 1], shell.heatPorts[i, 1]);
      connect(tube.heatPorts[2*nV + 1 - i, 1], shell.heatPorts[i, 2]);
    end for;
  end Exchanger;
  Exchanger coarse(nV=5) "5 volumes along the shell"
    annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
  Exchanger fine(nV=10) "10 volumes along the shell"
    annotation (Placement(transformation(extent={{20,-20},{60,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={coarse.Q_flow,fine.Q_flow,coarse.T_turn,2*fine.Q_flow - coarse.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1000, Interval=2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for a flow arrangement that is built from two pipes: one shell pass and two tube passes, with constant properties and coefficients.</p>
<p>x[1], x[2]: heat flow with 5 and 10 volumes along the shell. x[3]: temperature where the tubes turn, 5 volumes. x[4]: heat flow continued to volumes of size zero from the two,
because the error of the mixed volumes halves with twice the number.</p>
<p>Status: validated (reference: x[1] to x[3] the heat balances of the volumes, solved outside Modelica; x[4] the effectiveness of an exchanger with one shell pass and two tube passes from textbooks).</p>
</html>"));
end TubePasses_TwoPipes;
