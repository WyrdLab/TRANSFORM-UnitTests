within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Obsolete_Copies "Heat transfer models of Fluid.Pipes_Obsolete that repeat the correlations"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package Liquid = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Length D=0.012 "Hydraulic diameter";
  parameter SI.Area A=Modelica.Constants.pi/4*D^2 "Flow area";
  parameter SI.Pressure p=70e5 "Pressure";
  parameter Water.SaturationProperties sat=Water.setSat_p(p) "Saturation";
  Real x=-0.4 + 1.8*time "Thermodynamic quality, from subcooled liquid to superheated vapor";
  Water.ThermodynamicState states[1]={Water.setState_ph(p, (1 - x)*Water.bubbleEnthalpy(sat) + x*Water.dewEnthalpy(sat))};
  TRANSFORM.Fluid.Pipes_Obsolete.ClosureModels.HeatTransfer.TwoPhase.Overall_Evaporation_smoothed evaporation(
    redeclare package Medium = Water,
    nHT=1,
    nParallel=1,
    states=states,
    m_flows={1000*A},
    lengths={1},
    dimensions={D},
    crossAreas={A},
    surfaceAreas={Modelica.Constants.pi*D},
    roughnesses={2.5e-5}) annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Pipes_Obsolete.ClosureModels.HeatTransfer.SinglePhase.LiquidMetal.TubeBundle.GraberRieger bundle(
    redeclare package Medium = Liquid,
    nHT=1,
    nParallel=1,
    PDratio=1.3,
    states={Liquid.setState_pT(1e5, 300)},
    m_flows={(150 + 3850*time)*A*0.598/(D*4184)},
    lengths={1},
    dimensions={D},
    crossAreas={A},
    surfaceAreas={Modelica.Constants.pi*D},
    roughnesses={2.5e-5}) "Peclet number from 150 to 4000" annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedTemperature wall[2](T={sat.Tsat + 10,310})
    annotation (Placement(transformation(extent={{-50,40},{-30,60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={evaporation.alphas[1],bundle.Nus[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall[1].port, evaporation.heatPorts[1])
    annotation (Line(points={{-30,50},{-20,50},{-20,20},{-40,20},{-40,7}}, color={191,0,0}));
  connect(wall[2].port, bundle.heatPorts[1]) annotation (Line(points={{-30,50},{40,50},{40,7}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for two classes of <code>Fluid.Pipes_Obsolete.ClosureModels.HeatTransfer</code>.</p>
<p>x[1]: coefficient of <code>TwoPhase.Overall_Evaporation_smoothed</code> with water at 70 bar: Dittus-Boelter for the liquid, Chen while it
boils, Dittus-Boelter for the vapor. x[2]: Nusselt number of <code>GraberRieger</code> for a pitch-to-diameter ratio of 1.3.</p>
<p>Status: validated (reference: the correlations written out outside Modelica; for x[1] with the water properties of CoolProp).</p>
</html>"));
end Obsolete_Copies;
