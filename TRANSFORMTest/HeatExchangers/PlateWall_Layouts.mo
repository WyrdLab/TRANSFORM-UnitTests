within TRANSFORMTest.HeatExchangers;
model PlateWall_Layouts
  "Wall between plate channels ordered Tube-Shell-Tube in parallel flow and in a stack, and a round wall given per volume"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
  Layouts_Exchanger_Rwall plate_TST(
    alpha_tube=3000,
    alpha_shell=2000,
    m_flow=0.1,
    T_start_tube=300,
    hx(redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316, counterCurrent=false, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)),
    redeclare model Geometry = G.CompactPlateHX (
        plateStructure="Tube-Shell-Tube",
        height_tube=0.004,
        height_shell=0.006,
        width=0.2,
        length=0.5,
        th_wall=0.0005,
        nV=3,
        nR=2));
  Layouts_Exchanger plate_stack(
    alpha_tube=3000,
    alpha_shell=2000,
    m_flow=0.1,
    T_start_tube=300,
    hx(redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)),
    redeclare model Geometry = G.CompactPlateHX (
        nPairs=3,
        height_tube=0.004,
        height_shell=0.006,
        width=0.2,
        length=0.5,
        th_wall=0.0005,
        nV=3,
        nR=2));
  Layouts_Exchanger tube(
    alpha_tube=3000,
    alpha_shell=2000,
    m_flow=0.1,
    T_start_tube=300,
    hx(redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)),
    redeclare model Geometry = G.GenericHX (
        nTubes=4,
        dimensions_tube=fill(0.01, 3),
        dlengths_tube={0.3,0.4,0.3},
        ths_wall=fill(0.002, 3),
        dimensions_shell=fill(0.02, 3),
        crossAreas_shell=fill(0.001, 3),
        dlengths_shell={0.3,0.4,0.3},
        nV=3,
        nR=2));
  SI.ThermalResistance R_tube=tube.hx.summary.R_tube + tube.hx.summary.R_tubeWall + tube.hx.summary.R_shell "Fluid to fluid";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={plate_TST.Q_flow,plate_stack.Q_flow,tube.Q_flow,plate_TST.hx.lambdas_tubeWall[1],plate_stack.E_wall,tube.E_wall,R_tube})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=500, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the wall of the distributed heat exchangers, 3000 W/(m2.K) in the tube and 2000 W/(m2.K) in the shell channels,
everything at 300 K at the start: plates of 0.5 mm in the order Tube-Shell-Tube (<code>GenericDistributed_HX_Rwall</code>, stainless steel, parallel
flow) and in a stack of 3 pairs, and round tubes with the values of
each volume given (<code>GenericHX</code>).</p>
<p>x[1] to x[3]: heat flow of the three exchangers. x[4]: conductivity of the first wall in its first volume. x[5], x[6]: heat stored in the walls of
the stack and the tubes since the start. x[7]: sum of the three resistances in <code>summary</code> of the tubes.</p>
<p>Status: validated (reference: heat balance by hand with 2 and 5 plates of 0.2 m x 0.5 m and with 4 round tubes).</p>
</html>"));
end PlateWall_Layouts;
