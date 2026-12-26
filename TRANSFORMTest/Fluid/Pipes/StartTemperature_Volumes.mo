within TRANSFORMTest.Fluid.Pipes;
model StartTemperature_Volumes "Each volume of a pipe starts at its own temperature"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.DryAirNasa "Its states are pressure and temperature";
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  TRANSFORM.Fluid.Pipes.GenericPipe onePressure(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    exposeState_a=true, exposeState_b=false, useLumpedPressure=true,
    p_a_start=1e5, T_a_start=300, T_b_start=600, m_flow_a_start=0)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface eachVolume(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    exposeState_a=false, exposeState_b=false,
    p_a_start=1e5, Ts_start={330,410,370,490}, m_flow_a_start=0)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe fromEnthalpy(
    redeclare package Medium = Medium,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    exposeState_a=true, exposeState_b=false,
    p_a_start=1e5, use_Ts_start=false, h_a_start=Medium.specificEnthalpy_pTX(1e5, 450, {1}), h_b_start=fromEnthalpy.h_a_start, m_flow_a_start=0)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={onePressure.mediums[2].T,onePressure.mediums[3].T,
    eachVolume.mediums[1].T,eachVolume.mediums[4].T,fromEnthalpy.mediums[2].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Three closed, insulated pipes with air at rest, free start. The temperatures stay at their start values.</p>
<p>x[1], x[2]: volumes 2 and 3 of a pipe with one pressure, 300 to 600 K along the pipe. x[3], x[4]: first and last volume with a start temperature for each volume.
x[5]: volume 2 of a pipe that starts from the enthalpy of 450 K.</p>
<p>Status: validated (reference: the start values that were set, by hand).</p>
</html>"));
end StartTemperature_Volumes;
