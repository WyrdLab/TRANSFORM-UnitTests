within TRANSFORMTest.HeatExchangers;
model PlateChannels_Layouts
  "Compact plate exchangers: heat flow and pressure drop for each order of the channels"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
  Layouts_Exchanger plate_TST(redeclare model Geometry = G.CompactPlateHX (
        plateStructure="Tube-Shell-Tube",
        height_tube=0.004,
        height_shell=0.006,
        width=0.2,
        length=0.5,
        th_wall=1e-5,
        nV=3,
        nR=2));
  Layouts_Exchanger plate_STS(redeclare model Geometry = G.CompactPlateHX (
        plateStructure="Shell-Tube-Shell",
        height_tube=0.004,
        height_shell=0.006,
        width=0.2,
        length=0.5,
        th_wall=1e-5,
        nV=3,
        nR=2));
  Layouts_Exchanger plate_stack(redeclare model Geometry = G.CompactPlateHX (
        nPairs=3,
        height_tube=0.004,
        height_shell=0.006,
        width=0.2,
        length=0.5,
        th_wall=1e-5,
        nV=3,
        nR=2));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={plate_TST.Q_flow,plate_STS.Q_flow,plate_stack.Q_flow,plate_STS.dp_shell,plate_stack.dp_shell,
        plate_TST.dp_tube,plate_stack.dp_tube})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=5000, Interval=50, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>CompactPlateHX</code> in <code>GenericDistributed_HX</code>, with given heat transfer coefficients,
15 W/(m2.K) in the tube and 5 W/(m2.K) in the shell channels.</p>
<p>x[1] to x[3]: heat flow with the channels ordered Tube-Shell-Tube and Shell-Tube-Shell and of a stack of 3 pairs. x[4], x[5]: pressure
drop of the shell side of Shell-Tube-Shell and of the stack. x[6], x[7]: pressure drop of the tube side of Tube-Shell-Tube and of the
stack.</p>
<p>Status: validated (reference: heat balance and laminar friction by hand, with the channels and plates counted from the drawing).</p>
</html>"));
end PlateChannels_Layouts;
