within TRANSFORMTest.Fluid.Volumes;
model Condenser_ManyTubes "Condenser whose tubes and liquid need more space than the shell has"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=20000,
        r_tube_inner=0.008,
        th_tube=0.002),
    p_start=1e4,
    level_start=0.6,
    T_start_wall=300,
    alphaInt_WExt=1000,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Shell of 35.3 m3, tubes of 31.4 m3, 5.0 m3 of liquid"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam(redeclare package Medium = Medium, m_flow=8, h=2.4e6, nPorts=1)
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain(redeclare package Medium = Medium, m_flow=-5, h=2e5, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant(redeclare package Medium = Medium, m_flow=300, T=290, nPorts=1)
    annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, p=2e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={condenser.geometry.level,condenser.medium.p/1e4})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam.ports[1], condenser.portSteamFeed) annotation (Line(points={{-40,30},{-7,30},{-7,7}}, color={0,127,255}));
  connect(drain.ports[1], condenser.portFluidDrain) annotation (Line(points={{-40,-50},{0,-50},{0,-10}}, color={0,127,255}));
  connect(coolant.ports[1], condenser.portCoolant_a) annotation (Line(points={{60,30},{40,30},{40,4},{11,4}}, color={0,127,255}));
  connect(condenser.portCoolant_b, outlet.ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of a condenser whose tubes are given too large for its shell: 31.4 m3 of tubes and 5.0 m3 of liquid in 35.3 m3. The condenser does not use the space of the vapor, so it runs, with a warning.
8 kg/s of wet steam flow in, 5 kg/s of water leave, and 300 kg/s of coolant of 290 K flow through the tubes.</p>
<p>x[1]: level. x[2]: pressure (0.1 bar).</p>
<p>Status: regression-locked only.</p>
</html>"));
end Condenser_ManyTubes;
