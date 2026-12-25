within TRANSFORMTest.Fluid.Sensors;
model DisplayUnits_Choices "Volume flow rate, pressure and specific entropy on the icon in units other than SI"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=2 + 3*time/t_end, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, use_p_in=true, p_in=2e5 + 1e5*time/t_end, T=350, nPorts=3)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.Sensors.VolumeFlowRate volumeFlow(redeclare package Medium = Medium, redeclare function iconUnit = C.VolumeFlowRate_m3_s.to_ft3_min)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Sensors.Pressure pressure(redeclare package Medium = Medium, redeclare function iconUnit = C.Pressure_Pa.to_psi)
    annotation (Placement(transformation(extent={{10,30},{30,50}})));
  TRANSFORM.Fluid.Sensors.SpecificEntropy entropy(redeclare package Medium = Medium, redeclare function iconUnit = C.SpecificHeatAndEntropy_J_kgK.to_cal_gK)
    annotation (Placement(transformation(extent={{10,-50},{30,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={volumeFlow.y,pressure.y,entropy.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], volumeFlow.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(volumeFlow.port_b, sink.ports[1]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  connect(pressure.port, sink.ports[2]) annotation (Line(points={{20,30},{20,0},{40,0}}, color={0,127,255}));
  connect(entropy.port, sink.ports[3]) annotation (Line(points={{20,-50},{20,-54},{40,-54},{40,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the unit shown on the icon of <code>Fluid.Sensors.VolumeFlowRate</code>, <code>Pressure</code> and <code>SpecificEntropy</code>: water of constant density
and heat capacity at 350 K, whose flow rises from 2 to 5 kg/s and whose pressure rises from 2 to 3 bar.</p>
<p>x[1]: volume flow rate in cubic feet per minute. x[2]: pressure in psi. x[3]: specific entropy in cal/(g.K), above 0 degC.</p>
<p>The test holds the values on the icon. Which functions a tool offers for <code>iconUnit</code> cannot be seen in a result.</p>
<p>Status: validated (reference: by hand; density 995.586 kg/m3 and heat capacity 4184 J/(kg.K) of the medium).</p>
</html>"));
end DisplayUnits_Choices;
