within TRANSFORMTest.Fluid.Volumes;
model BoilerDrum_WallLoss "The wall of a boiler drum cools through its outer area"
  extends TRANSFORM.Icons.Example;
  // No heat flows between wall and fluid, so the wall alone cools: Twall - T_o falls with exp(-alpha_o*A_o*time/C_wall).
  package Medium = Modelica.Media.Water.StandardWater;
  import Modelica.Constants.pi;
  parameter SI.Length length=4;
  parameter SI.Radius r_i=1 "Inner radius";
  parameter SI.Length th_wall=0.1;
  parameter SI.Radius r_o=r_i + th_wall "Outer radius";
  parameter SI.Pressure p_start=70e5;
  parameter SI.Temperature Twall_start=550;
  parameter SI.Temperature T_o=283.15 "Temperature outside";
  parameter SI.CoefficientOfHeatTransfer alpha_o=50;
  parameter SI.Area A_o=2*pi*r_o*(length + 2*th_wall) + 2*pi*r_o^2 "With the rims of the end plates";
  parameter SI.HeatCapacity C_wall=8000*500*(pi*(r_o^2 - r_i^2)*length + 2*pi*r_o^2*th_wall);
  parameter SI.Temperature T_liquid=Medium.temperature_ph(p_start, Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) - 100e3) "Start temperature of the liquid";
  SI.Temperature Tw=T_o + (Twall_start - T_o)*exp(-alpha_o*A_o*time/C_wall) "By hand";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=length, r_inner=r_i, th_wall=th_wall),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_vapor_start=p_start,
    use_T_start=false,
    h_liquid_start=Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) - 100e3,
    h_vapor_start=Medium.dewEnthalpy(Medium.setSat_p(p_start)),
    d_wall=8000,
    cp_wall=500,
    alpha_WL=0,
    alpha_WV=0,
    alpha_external=alpha_o,
    T_external=T_o,
    Twall_start=Twall_start) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={drum.Twall,drum.Q_flow_WExt,drum.medium_liquid.T},
    x_reference={Tw,alpha_o*A_o*(Tw - T_o),T_liquid})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=10000, Interval=50, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for the heat loss of <code>TRANSFORM.Fluid.Volumes.BoilerDrum</code> to the outside: a closed drum whose
wall, 0.1 m thick, exchanges heat with the outside only.</p>
<p>x[1]: wall temperature. x[2]: heat flow from the wall to the outside. x[3]: liquid
temperature, which does not change.</p>
<p>Status: validated (reference: exponential cooling of one heat capacity through the outer area of the cylinder, with the rims of its
end plates).</p>
</html>"));
end BoilerDrum_WallLoss;
