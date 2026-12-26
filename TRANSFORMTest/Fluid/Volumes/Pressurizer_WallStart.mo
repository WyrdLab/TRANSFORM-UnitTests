within TRANSFORMTest.Fluid.Volumes;
model Pressurizer_WallStart "Start temperature of the pressurizer wall"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Drums = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter SI.HeatFlowRate Q[2]={5e5,2e5} "Heat into the walls";
  inner TRANSFORM.Fluid.System system(p_start=p_start) annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  model Vessel "Closed pressurizer"
    extends TRANSFORM.Fluid.Volumes.Pressurizer_withWall(
      redeclare package Medium = Modelica.Media.Water.StandardWater,
      cp_wall=500,
      rho_wall=7800,
      V_wall=0.4,
      redeclare model DrumType = Drums.DrumTypes.Traditional (r_1=1.1, r_2=1.1, h_2=1.5, r_3=1.1),
      redeclare model BulkEvaporation = Drums.Evaporation.ConstantTimeDelay (tau=5),
      redeclare model BulkCondensation = Drums.Condensation.ConstantTimeDelay (tau=5),
      redeclare model MassTransfer_VL = Drums.PhaseInterface.ConstantMassTransportCoefficient (alphaD0=0),
      redeclare model HeatTransfer_VL = Drums.PhaseInterface.ConstantHeatTransferCoefficient (alpha0=0),
      massDynamics=Dynamics.FixedInitial,
      energyDynamics=Dynamics.FixedInitial,
      Vfrac_liquid_start=0.4);
  end Vessel;
  Vessel vessel(
    redeclare model HeatTransfer_WL = Drums.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=400),
    redeclare model HeatTransfer_WV = Drums.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=150)) "Start temperature not given"
    annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
  Vessel vessel_T(
    T_wall_start=450,
    redeclare model HeatTransfer_WL = Drums.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0),
    redeclare model HeatTransfer_WV = Drums.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=0)) "Start temperature given, wall apart from the fluid"
    annotation (Placement(transformation(extent={{40,-20},{80,20}})));
  Modelica.Fluid.Sources.MassFlowSource_h closed[6](
    redeclare each package Medium = Medium,
    each h=1e6,
    each m_flow=0,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow heat[6](Q_flow={0,0,Q[1],0,0,Q[2]})
    annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={vessel.drum2Phase.p/1e5,vessel.heatTransfer_wall.T,vessel_T.heatTransfer_wall.T},
    x_reference={vessel.drum2Phase.p/1e5,vessel.heatTransfer_wall.T,450 + Q[2]*time/(500*7800*0.4)}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(closed[1].ports[1], vessel.sprayPort) annotation (Line(points={{-80,50},{-52,50},{-52,20}}, color={0,127,255}));
  connect(closed[2].ports[1], vessel.reliefPort) annotation (Line(points={{-80,50},{-28,50},{-28,20}}, color={0,127,255}));
  connect(closed[3].ports[1], vessel.surgePort) annotation (Line(points={{-80,50},{-70,50},{-70,-30},{-40,-30},{-40,-20}}, color={0,127,255}));
  connect(closed[4].ports[1], vessel_T.sprayPort) annotation (Line(points={{-80,50},{48,50},{48,20}}, color={0,127,255}));
  connect(closed[5].ports[1], vessel_T.reliefPort) annotation (Line(points={{-80,50},{72,50},{72,20}}, color={0,127,255}));
  connect(closed[6].ports[1], vessel_T.surgePort) annotation (Line(points={{-80,50},{-70,50},{-70,-30},{60,-30},{60,-20}}, color={0,127,255}));
  connect(heat[1].port, vessel.liquidHeater) annotation (Line(points={{-80,-50},{-66,-50},{-66,-8},{-60,-8}}, color={191,0,0}));
  connect(heat[2].port, vessel.vaporHeater) annotation (Line(points={{-80,-50},{-66,-50},{-66,8},{-60,8}}, color={191,0,0}));
  connect(heat[3].port, vessel.heatTransfer_wall) annotation (Line(points={{-80,-50},{-10,-50},{-10,0},{-20,0}}, color={191,0,0}));
  connect(heat[4].port, vessel_T.liquidHeater) annotation (Line(points={{-80,-50},{30,-50},{30,-8},{40,-8}}, color={191,0,0}));
  connect(heat[5].port, vessel_T.vaporHeater) annotation (Line(points={{-80,-50},{30,-50},{30,8},{40,8}}, color={191,0,0}));
  connect(heat[6].port, vessel_T.heatTransfer_wall) annotation (Line(points={{-80,-50},{90,-50},{90,0},{80,0}}, color={191,0,0}));
  annotation (experiment(StopTime=400, Interval=2, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>T_wall_start</code> of <code>TRANSFORM.Fluid.Volumes.Pressurizer_withWall</code>, with two closed vessels at 70 bar.</p>
<p>x[1], x[2]: pressure (bar) and wall temperature of a vessel whose wall takes in 500 kW and is in contact with the fluid. Its start temperature is not
given, so the wall starts at the saturation temperature. x[3]: wall temperature of a vessel whose wall starts at 450 K, takes in 200 kW and gives nothing to
the fluid.</p>
<p>Status: validated for the start of x[2] (reference: saturation temperature at 70 bar by IAPWS-IF97, 558.98 K) and for x[3] (reference: heating of one heat
capacity, by hand); regression-locked for the rest.</p>
</html>"));
end Pressurizer_WallStart;
