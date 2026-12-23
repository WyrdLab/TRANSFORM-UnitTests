within TRANSFORMTest.HeatExchangers;
model PrintedCircuit_Layouts
  "Printed circuit exchangers: heat flow and pressure drop for each order of the channels"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
  Layouts_Exchanger printed_TST(m_flow=0.02, redeclare model Geometry = G.PrintedCircuitHX (
        plateStructure="Tube-Shell-Tube",
        th_tube=0.03,
        th_shell=0.035,
        length=0.5,
        CF_th_wall=0.001,
        nV=3,
        nR=2));
  Layouts_Exchanger printed_STS(m_flow=0.02, redeclare model Geometry = G.PrintedCircuitHX (
        plateStructure="Shell-Tube-Shell",
        th_tube=0.03,
        th_shell=0.035,
        length=0.5,
        CF_th_wall=0.001,
        nV=3,
        nR=2));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={printed_TST.Q_flow,printed_STS.Q_flow,printed_TST.dp_shell,printed_STS.dp_shell,
        printed_TST.dp_tube})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=5000, Interval=50, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PrintedCircuitHX</code> in <code>GenericDistributed_HX</code>, with given heat transfer coefficients,
15 W/(m2.K) in the tube and 5 W/(m2.K) in the shell channels.</p>
<p>x[1], x[2]: heat flow with the channels ordered Tube-Shell-Tube and Shell-Tube-Shell. x[3], x[4]: pressure drop of the shell side in
the same order. x[5]: pressure drop of the tube side of Tube-Shell-Tube.</p>
<p>Status: validated (reference: heat balance and laminar friction by hand, with every channel using its whole wall, which is exact
for a metal that conducts well; the coefficients of the test are low).</p>
</html>"));
end PrintedCircuit_Layouts;
