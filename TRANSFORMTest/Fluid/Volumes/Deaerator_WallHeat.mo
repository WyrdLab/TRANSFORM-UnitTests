within TRANSFORMTest.Fluid.Volumes;
model Deaerator_WallHeat "A closed deaerator is warmed by its hot wall, then cools with it through the outside"
  extends TRANSFORM.Icons.Example;
  // All ports closed, so the mass m of the saturated water is constant. Beside the deaerator stand the two
  // energy balances of water and wall, with areas and wall mass from the dimensions of the cylinder:
  //   m*du_sat/dt = alpha_i*A_i*(Twall - T)
  //   C_wall*dTwall/dt = -alpha_i*A_i*(Twall - T) - alpha_o*A_o*(Twall - T_o)
  package Medium = Modelica.Media.Water.StandardWater;
  import Modelica.Constants.pi;
  parameter SI.Length length=4;
  parameter SI.Radius r_i=1 "Inner radius";
  parameter SI.Length th_wall=0.1;
  parameter SI.Radius r_o=r_i + th_wall "Outer radius";
  parameter SI.Length level_start=2;
  parameter SI.Pressure p_start=5e5;
  parameter SI.Temperature Twall_start=480;
  parameter SI.Temperature T_o=283.15 "Temperature outside";
  parameter SI.CoefficientOfHeatTransfer alpha_i=300;
  parameter SI.CoefficientOfHeatTransfer alpha_o=50;
  parameter SI.Area A_i=2*pi*r_i*length + 2*pi*r_i^2;
  parameter SI.Area A_o=2*pi*r_o*(length + 2*th_wall) + 2*pi*r_o^2 "With the rims of the end plates";
  parameter SI.HeatCapacity C_wall=8000*500*(pi*(r_o^2 - r_i^2)*length + 2*pi*r_o^2*th_wall);
  parameter SI.Mass m=pi*r_i^2*level_start*Medium.bubbleDensity(Medium.setSat_p(p_start));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=length, r_inner=r_i, th_wall=th_wall),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=p_start,
    level_start=level_start,
    use_T_start=false,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=alpha_i,
    alpha_external=alpha_o,
    T_external=T_o,
    Twall_start=Twall_start) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  // By hand
  SI.Pressure p(start=p_start, fixed=true) "Saturation pressure";
  Medium.SaturationProperties sat=Medium.setSat_p(p);
  SI.Density d=Medium.bubbleDensity(sat);
  Real du_dp=Medium.dBubbleEnthalpy_dPressure(sat) - 1/d + p/d^2*Medium.dBubbleDensity_dPressure(sat)
    "Change of the internal energy of saturated water with pressure, J/(kg.Pa)";
  SI.Temperature Tw(start=Twall_start, fixed=true) "Wall temperature";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={deaerator.medium.T,deaerator.Twall,deaerator.level},
    x_reference={sat.Tsat,Tw,m/d/(pi*r_i^2)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  m*du_dp*der(p) = alpha_i*A_i*(Tw - sat.Tsat);
  C_wall*der(Tw) = -alpha_i*A_i*(Tw - sat.Tsat) - alpha_o*A_o*(Tw - T_o);
  annotation (experiment(StopTime=10000, Interval=50, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test for the wall heat of <code>TRANSFORM.Fluid.Volumes.Deaerator</code>: a closed vessel, half full of
saturated water at 5 bar, with a wall 0.1 m thick at 480 K and cold air outside. The wall first warms the water, then both
cool.</p>
<p>x[1]: water temperature. x[2]: wall temperature. x[3]: liquid level, which follows the density of saturated water.</p>
<p>Status: validated (reference: the energy balances of water and wall for the inner and outer area of the cylinder, the outer one with the rims of the end plates, solved
outside Modelica with another implementation of the water properties).</p>
</html>"));
end Deaerator_WallHeat;
