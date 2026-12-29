within TRANSFORMTest.Fluid.Volumes;
model Condensers_CoolantFlow "Condensers whose coolant turns round, stops, or becomes warmer than the tubes"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser2 turning(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1800,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    p_start=1e4,
    level_start=0.3,
    T_start_wall=300,
    alphaInt_WExt=1000) "Coolant flow from 10 kg/s through zero to 12 kg/s the other way" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Condenserold stopping(
    redeclare package Medium = Modelica.Media.Water.WaterIF97_ph,
    redeclare package CoolMedium = Medium,
    redeclare package MaterialWall = Steel,
    p_start=2e4,
    level_start=0.25,
    Twall_start=305,
    diameter=1.6,
    length=4,
    V_hotwell=0.8,
    A_hotwell=1.6,
    N_tubes=900,
    d_inner=0.014,
    d_outer=0.018,
    alpha=800) "Coolant flow from 8 kg/s to zero" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.Condenser2 warming(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=6,
        r_inner=1.2,
        nTubes=1000,
        r_tube_inner=0.01,
        th_tube=0.0015,
        th_wall=0.001),
    p_start=1.5e4,
    level_start=0.4,
    T_start_wall=310,
    alphaInt_WExt=1500) "Small coolant flow that becomes warmer than the shell" annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[3](
    redeclare each package Medium = Medium,
    m_flow={0.8,0.3,0.05},
    h={2.4e6,2.5e6,2.45e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[3](
    redeclare each package Medium = Medium,
    m_flow=-steam.m_flow,
    each h=2e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[3](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    each use_T_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[3](
    redeclare each package Medium = Medium,
    each p=2e5,
    T={300,295,290},
    each nPorts=1) annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={turning.medium.p/1e4,noEvent(max(turning.Tcool_in, turning.Tcool_out)),stopping.medium.p/1e4,stopping.Tcool_out,warming.medium.p/1e4,
        warming.Tcool_out}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
  discrete Modelica.Units.SI.Time t_point(start=0, fixed=true) "Last multiple of 5 s: an event there gives an exact output point at each time that is checked; OpenModelica can leave out the regular ones after another event";
equation
  when sample(5, 5) then
    t_point = time;
  end when;
  coolant.m_flow_in = {10 - 22*min(1, time/150),8*max(0, 1 - time/60),0.5};
  coolant.T_in = {290,285,290 + 60*time/200};
  connect(steam[1].ports[1], turning.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], stopping.feed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(steam[3].ports[1], warming.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,-43},{-7,-43}}, color={0,127,255}));
  connect(drain[1].ports[1], turning.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[2].ports[1], stopping.drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(drain[3].ports[1], warming.portFluidDrain) annotation (Line(points={{-40,-70},{0,-70},{0,-60}}, color={0,127,255}));
  connect(coolant[1].ports[1], turning.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[2].ports[1], stopping.feed_cool) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(coolant[3].ports[1], warming.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,-46},{11,-46}}, color={0,127,255}));
  connect(turning.portCoolant_b, outlet[1].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-50},{60,-50}}, color={0,127,255}));
  connect(stopping.drain_cool, outlet[2].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  connect(warming.portCoolant_b, outlet[3].ports[1]) annotation (Line(points={{11,-52},{30,-52},{30,-50},{60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the coolant side of <code>TRANSFORM.Fluid.Volumes.Condenser2</code> and <code>Condenserold</code>. Steam flows into three condensers and as much water leaves. In the first the coolant slows down, stops
at 68 s and then flows the other way. In the second it stops at 60 s and stays at rest. In the third a small coolant flow is heated until it is warmer than the shell and gives heat to it.</p>
<p>x[1], x[2]: pressure (0.1 bar) of the first condenser and temperature of its coolant at the outlet, which is the warmer end in both directions of the flow. x[3], x[4]: pressure and outlet temperature of the second.
x[5], x[6]: the same for the third.</p>
<p>Status: validated (reference: energy balances of the shell and the tube wall, log mean temperature difference and laminar heat transfer coefficient of the VDI Heat Atlas, solved outside Modelica with IAPWS-IF97).</p>
</html>"));
end Condensers_CoolantFlow;
