within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model GasLayer_Orientations "Heat through a horizontal and a vertical layer of argon, with either surface the warmer one"
  extends TRANSFORM.Icons.Example;
  package Argon = Modelica.Media.IdealGases.SingleGases.Ar;
  SI.TemperatureDifference dT=60*(1 - time) "Surface at port_a minus surface at port_b";
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.GasLayer layer[4](
    redeclare each package Medium = Argon,
    isHorizontal={true,false,true,false},
    L={0.05,0.05,0.004,0.05},
    each surfaceArea=2,
    height={1,1,1,0.25},
    each p=1.2e5) "The third layer is too thin for a flow, the last one is only 5 times as high as it is thick";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature a[4](each use_port=true, each T_ext=500 + dT/2);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature b[4](each use_port=true, each T_ext=500 - dT/2);
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.GasLayer heated(
    redeclare package Medium = Argon,
    isHorizontal=false,
    L=0.05,
    surfaceArea=2,
    height=1,
    p=1.2e5) "The heat flow is given and passes both joints of the correlation";
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow heater;
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold(T=400);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={layer[1].port_a.Q_flow,layer[2].port_a.Q_flow,layer[3].port_a.Q_flow,layer[4].port_a.Q_flow,heated.port_a.T - 400})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  heater.Q_flow = 1 + 20*time;
  connect(heater.port, heated.port_a);
  connect(heated.port_b, cold.port);
  connect(a.port, layer.port_a);
  connect(layer.port_b, b.port);
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-06),
    Documentation(info="<html>
<p>Validation test for <code>GasLayer</code> with argon at 1.2 bar.</p>
<p>Heat flow in W, while the temperature difference falls from 60 to -60 K, through x[1]: a horizontal and x[2]: a vertical layer of 50 mm, x[3]: a horizontal one of 4 mm and x[4]: a vertical one of 50 mm that is only 0.25 m high. x[5]: temperature difference in K of the vertical layer when the heat flow is given and rises from 1 to 41 W.</p>
<p>Status: validated (reference: the correlations with the properties of another source, calculated outside Modelica).</p>
</html>"));
end GasLayer_Orientations;
