within TRANSFORMTest.HeatExchangers;
model PrintedCircuit_Wall
  "Wall between printed circuit channels: heat flow of a pair against a conduction calculation, orders of three channels"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
  Layouts_Exchanger thick(
    alpha_tube=10000,
    alpha_shell=10000,
    m_flow=0.01,
    T_start_tube=300,
    hx(redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)),
    redeclare model Geometry = G.PrintedCircuitHX (
        plateStructure="Tube-Shell",
        length=0.5,
        th_tube=0.0032,
        r_tube=0.001,
        r_shell=0.001,
        pitch_tube=0.0025,
        pitch_shell=0.0025,
        nV=3,
        nR=2));
  Layouts_Exchanger printed_TST(
    alpha_tube=3000,
    alpha_shell=3000,
    m_flow=0.01,
    T_start_tube=300,
    hx(redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)),
    redeclare model Geometry = G.PrintedCircuitHX (
        plateStructure="Tube-Shell-Tube",
        length=0.5,
        th_tube=0.0016,
        r_tube=0.001,
        r_shell=0.001,
        pitch_tube=0.0025,
        pitch_shell=0.0035,
        nV=3,
        nR=2));
  Layouts_Exchanger printed_STS(
    alpha_tube=3000,
    alpha_shell=3000,
    m_flow=0.01,
    T_start_tube=300,
    hx(redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)),
    redeclare model Geometry = G.PrintedCircuitHX (
        plateStructure="Shell-Tube-Shell",
        length=0.5,
        th_tube=0.0016,
        r_tube=0.001,
        r_shell=0.001,
        pitch_tube=0.0025,
        pitch_shell=0.0035,
        nV=3,
        nR=2));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={thick.Q_flow,printed_TST.Q_flow,printed_STS.Q_flow,thick.E_wall,printed_STS.E_wall})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=500, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the wall of <code>PrintedCircuitHX</code> in <code>GenericDistributed_HX</code>: half-circle channels of 1 mm radius, steel
with 20 W/(m.K), everything at 300 K at the start.</p>
<p>x[1]: heat flow of a pair, plates of 3.2 mm, pitch 2.5 mm, 10000 W/(m2.K). x[2], x[3]: heat flow of the orders Tube-Shell-Tube and
Shell-Tube-Shell, plates of 1.6 mm, pitch 2.5 mm in the tube and 3.5 mm in the shell plates, 3000 W/(m2.K). x[4], x[5]: heat stored in the wall
of the pair and of Shell-Tube-Shell since the start.</p>
<p>Status: x[1], x[4] validated (reference: two-dimensional heat conduction in the metal of a stack, and the volume of the metal);
x[2], x[3], x[5] regression-locked only (reference: the flat wall by hand).</p>
</html>"));
end PrintedCircuit_Wall;
