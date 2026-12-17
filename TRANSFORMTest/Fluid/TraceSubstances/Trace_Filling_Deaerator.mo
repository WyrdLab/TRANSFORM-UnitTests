within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_Filling_Deaerator
  "Concentration of a deaerator that fills with steam of another concentration"
  extends TRANSFORM.Icons.Example;
  // Steam enters a deaerator with its other ports closed. The trace substance it holds is what it held at
  // the start plus what came in. Apart from Trace_Filling, because OpenModelica 1.27 does not start the
  // two together.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  import Modelica.Fluid.Types.Dynamics;
  constant Real C_in=1e-6 "Concentration of the steam entering, per kg";
  parameter Real C_start=0.25e-6 "Concentration at the start, per kg";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam(
    redeclare package Medium = Medium,
    m_flow=5,
    h=2.8e6,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
    energyDynamics=Dynamics.FixedInitial,
    p_start=5e5,
    level_start=2,
    use_T_start=false,
    C_start={C_start},
    d_wall=8000,
    cp_wall=500,
    Twall_start=Medium.saturationTemperature(5e5)) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  SI.Mass m_in=steam.m_flow*time "Steam that came in since the start";
  Real y=((deaerator.m - m_in)*C_start/C_in + m_in)/deaerator.m "Concentration from what was held and what came in, over C_in";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={deaerator.C[1]/C_in - y,deaerator.C[1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam.ports[1], deaerator.steam) annotation (Line(points={{-40,20},{-7,20},{-7,7}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: the trace substance held by a <code>Deaerator</code> is what it held at the start plus what came in with the steam, while its mass grows.</p>
</html>"));
end Trace_Filling_Deaerator;
