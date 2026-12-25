within TRANSFORMTest.HeatExchangers;
model PlateWall_Exchangers
  "Wall between plate channels in the three distributed heat exchangers: heat flow, stored heat and resistances"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
  Layouts_Exchanger base(
    alpha_tube=3000,
    alpha_shell=4000,
    m_flow=0.1,
    T_start_tube=300,
    hx(shell(heatTransfer(CF=0.5)), redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3), nParallel=2),
    redeclare model Geometry = G.CompactPlateHX (
        plateStructure="Shell-Tube-Shell",
        height_tube=0.004,
        height_shell=0.006,
        width=0.1,
        length=0.5,
        th_wall=0.0005,
        nV=3,
        nR=2));
  Layouts_Exchanger_withMass withMass(
    alpha_tube=6000,
    alpha_shell=2000,
    m_flow=0.1,
    T_start_tube=300,
    hx(tube(heatTransfer(CF=0.5)), redeclare package Material_wall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3), nParallel=2),
    redeclare model Geometry = G.CompactPlateHX (
        plateStructure="Shell-Tube-Shell",
        height_tube=0.004,
        height_shell=0.006,
        width=0.1,
        length=0.5,
        th_wall=0.0005,
        nV=3,
        nR=2));
  Layouts_Exchanger_Rwall Rwall(
    alpha_tube=6000,
    alpha_shell=4000,
    m_flow=0.1,
    T_start_tube=300,
    hx(tube(heatTransfer(CF=0.5)), shell(heatTransfer(CF=0.5)), redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316, energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3), nParallel=2),
    redeclare model Geometry = G.CompactPlateHX (
        plateStructure="Shell-Tube-Shell",
        height_tube=0.004,
        height_shell=0.006,
        width=0.1,
        length=0.5,
        th_wall=0.0005,
        nV=3,
        nR=2));
  SI.ThermalResistance R_base=base.hx.summary.R_tube + base.hx.summary.R_tubeWall + base.hx.summary.R_shell "Fluid to fluid";
  SI.ThermalResistance R_withMass=withMass.hx.summary.R_tube + withMass.hx.summary.R_tubeWall + withMass.hx.summary.R_shell "Fluid to fluid";
  SI.ThermalResistance R_Rwall=Rwall.hx.summary.R_tube + Rwall.hx.summary.R_tubeWall + Rwall.hx.summary.R_shell "Fluid to fluid";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={base.Q_flow,withMass.Q_flow,Rwall.Q_flow,base.E_wall,withMass.E_wall,R_base,R_withMass,R_Rwall,Rwall.hx.lambdas_tubeWall[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=500, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the flat wall of <code>GenericDistributed_HX</code>, <code>GenericDistributed_HX_withMass</code> and
<code>GenericDistributed_HX_Rwall</code>: plate channels ordered Shell-Tube-Shell, plates of 0.5 mm, 3000 W/(m2.K) in the tube and 2000 W/(m2.K)
in the shell channels, two exchangers in parallel, everything at 300 K at the start.
Some of these coefficients are given as twice the value with a correction factor <code>CF</code> of 0.5.</p>
<p>x[1] to x[3]: heat flow of the three models. x[4], x[5]: heat stored in the wall since the start, first and second model. x[6] to x[8]: sum of
the three resistances in <code>summary</code>. x[9]: conductivity of the wall in the first volume of the third model, stainless steel.</p>
<p>Status: validated (reference: heat balance by hand with four plates of 0.1 m x 0.5 m).</p>
</html>"));
end PlateWall_Exchangers;
