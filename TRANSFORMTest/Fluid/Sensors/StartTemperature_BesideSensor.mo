within TRANSFORMTest.Fluid.Sensors;
model StartTemperature_BesideSensor "A sensor, a fitting or a turbine does not change the start temperature of the volumes beside it"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Water = Modelica.Media.Water.StandardWater;
  model Vessel "A volume inside another component, as the pipes of a heat exchanger are"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium "Fluid";
    parameter SI.AbsolutePressure p_start "Start pressure";
    parameter SI.Temperature T_start "Start temperature";
    parameter SI.Volume V "Volume";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium) "Inlet";
    TRANSFORM.Fluid.Interfaces.FluidPort_State port_b(redeclare package Medium = Medium) "Outlet";
    TRANSFORM.Fluid.Volumes.SimpleVolume volume(
      redeclare package Medium = Medium,
      p_start=p_start,
      T_start=T_start,
      redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V)) "Volume, start values are guesses";
  equation
    connect(port_a, volume.port_a);
    connect(volume.port_b, port_b);
  end Vessel;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T cold(redeclare package Medium = Water, m_flow=1, T=310, nPorts=1) "Water of 310 K";
  Vessel before(redeclare package Medium = Water, p_start=2e5, T_start=350, V=0.01) "Volume before the sensor";
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor(redeclare package Medium = Water) "Sensor without any setting";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Water, R=1000) "Between the pressures of the two volumes";
  TRANSFORM.Fluid.Sensors.MassFlowRate sensor_m_flow(redeclare package Medium = Water) "Sensor without any setting";
  Vessel after(redeclare package Medium = Water, p_start=1.99e5, T_start=370, V=0.01) "Volume after the sensor";
  TRANSFORM.Fluid.FittingsAndResistances.Elbow elbow(redeclare package Medium = Water) "Fitting without any setting";
  Vessel last(redeclare package Medium = Water, p_start=1.98e5, T_start=330, V=0.01) "Volume after the fitting";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance outlet(redeclare package Medium = Water, R=98000) "Resistance to the outlet";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT drain(redeclare package Medium = Water, p=1e5, T=300, nPorts=1) "Outlet";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T hot(redeclare package Medium = Water, m_flow=2, T=800, nPorts=1) "Steam of 800 K";
  Vessel chamber(redeclare package Medium = Water, p_start=30e5, T_start=900, V=1) "Volume before the turbine";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola turbine(redeclare package Medium = Water, p_a_start=30e5, p_b_start=12e5, T_a_start=1000, m_flow_nominal=2, m_flow_start=2)
    "Turbine with another start temperature at its inlet";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed(w_fixed=300, useSupport=false) "Shaft speed";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT exhaust(redeclare package Medium = Water, p=12e5, T=600, nPorts=1) "Outlet of the turbine";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={before.volume.medium.T,after.volume.medium.T,chamber.volume.medium.T,last.volume.medium.T}) "Temperatures of the volumes"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(cold.ports[1], before.port_a);
  connect(before.port_b, sensor.port_a);
  connect(sensor.port_b, resistance.port_a);
  connect(resistance.port_b, sensor_m_flow.port_a);
  connect(sensor_m_flow.port_b, after.port_a);
  connect(after.port_b, elbow.port_a);
  connect(elbow.port_b, last.port_a);
  connect(last.port_b, outlet.port_a);
  connect(outlet.port_b, drain.ports[1]);
  connect(hot.ports[1], chamber.port_a);
  connect(chamber.port_b, turbine.port_a);
  connect(turbine.port_b, exhaust.ports[1]);
  connect(speed.flange, turbine.shaft_a);
  annotation (
    experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Three volumes of water stand beside sensors and a fitting, a volume of steam before a turbine. The volumes are part of another model, so that a start value of the sensor, the fitting or the turbine would come before theirs.</p>
<ul>
<li>x[1]: temperature of the water before the sensor, 350 K at the start.</li>
<li>x[2]: temperature of the water after the sensor, 370 K at the start.</li>
<li>x[3]: temperature of the steam before the turbine, 900 K at the start.</li>
<li>x[4]: temperature of the water after the fitting, 330 K at the start.</li>
</ul>
<p>Status: validated (reference: the start temperatures of the volumes at time 0; regression-locked afterwards).</p>
</html>"));
end StartTemperature_BesideSensor;
