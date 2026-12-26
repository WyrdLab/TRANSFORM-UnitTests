within TRANSFORMTest.Fluid.Pipes;
model StartTemperature_Ends "Pipes that start between the temperatures or the enthalpies of their two ends"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.DryAirNasa "Its states are pressure and temperature";
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface temperatures(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    exposeState_a=false, exposeState_b=false,
    p_a_start=1e5, T_a_start=320, T_b_start=560, m_flow_a_start=0)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface enthalpies(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    exposeState_a=false, exposeState_b=false,
    p_a_start=1e5, use_Ts_start=false, h_a_start=Medium.specificEnthalpy_pTX(1e5, 610, {1}), h_b_start=Medium.specificEnthalpy_pTX(1e5, 430, {1}), m_flow_a_start=0)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe oneSurface(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    exposeState_a=false, exposeState_b=false,
    p_a_start=1e5, use_Ts_start=false, h_a_start=Medium.specificEnthalpy_pTX(1e5, 380, {1}), h_b_start=Medium.specificEnthalpy_pTX(1e5, 520, {1}), m_flow_a_start=0)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={temperatures.mediums[2].T,temperatures.mediums[4].T,
    enthalpies.mediums[1].T,enthalpies.mediums[4].T,oneSurface.mediums[1].T,oneSurface.mediums[4].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Three closed, insulated pipes with air at rest, free start. The temperatures stay at their start values. The first and the last volume start with the values of the two ends, the others at even steps between them.</p>
<p>x[1], x[2]: second and last volume of a <code>GenericPipe_MultiTransferSurface</code> from 320 to 560 K. x[3], x[4]: first and last volume of one from the enthalpy of 610 K to that of 430 K. x[5], x[6]: the same for a
<code>GenericPipe</code> from the enthalpy of 380 K to that of 520 K.</p>
<p>Status: validated (reference: the start values that were set, by hand).</p>
</html>"));
end StartTemperature_Ends;
