within TRANSFORMTest.Fluid.Volumes;
model BoilerDrum_TraceCondensation
  "Surface condensation in a closed boiler drum moves trace substance from the vapor to the liquid and creates none"
  extends TRANSFORM.Icons.Example;
  // All ports closed and no bulk evaporation (the liquid starts 100 kJ/kg below saturation), so mass
  // goes from vapor to liquid by condensation only, mostly at the surface. The vapor carries trace
  // substance at 1 per kg, the liquid at 0.5. Condensing vapor takes its own concentration along: the
  // vapor's concentration stays at its start and the drum's trace substance stays constant, while
  // the liquid's concentration rises.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Trace"}, C_nominal={1});
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter Real C_vapor_start=1 "Start trace substance of the vapor, per kg";
  parameter Real C_liquid_start=0.5 "Start trace substance of the liquid, per kg";
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=4,
        r_inner=1,
        th_wall=0.05),
    energyDynamics=Dynamics.FixedInitial,
    p_vapor_start=p_start,
    use_T_start=false,
    h_liquid_start=Medium.bubbleEnthalpy(sat) - 100e3,
    h_vapor_start=Medium.dewEnthalpy(sat),
    C_liquid_start={C_liquid_start},
    C_vapor_start={C_vapor_start},
    Twall_start=Medium.saturationTemperature(p_start),
    d_wall=8000,
    cp_wall=500,
    alphaM_VL=0.05) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  Real mC=drum.mC_vapor[1] + drum.mC_liquid[1] "Trace substance in the drum";
  Real dmC(unit="1")=(mC - mC_start)/mC_start "Trace substance created, over what the drum held at the start";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={drum.C_vapor[1] - C_vapor_start,
      dmC,drum.C_liquid[1],drum.m_flow_cSurface})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  final parameter Medium.SaturationProperties sat=Medium.setSat_p(p_start);
  parameter Real mC_start(fixed=false) "Trace substance in the drum at the start";
initial equation
  mC_start = mC;
  annotation (
    experiment(
      StopTime=200,
      Interval=1,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: surface condensation in a closed <code>TRANSFORM.Fluid.Volumes.BoilerDrum</code>
moves trace substance from the vapor to the liquid with the condensing mass, so the vapor keeps its
concentration and the drum's trace substance stays constant.</p>
</html>"));
end BoilerDrum_TraceCondensation;
