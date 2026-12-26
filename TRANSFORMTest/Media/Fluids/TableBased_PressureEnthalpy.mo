within TRANSFORMTest.Media.Fluids;
model TableBased_PressureEnthalpy "A liquid defined by tables whose enthalpy depends on the pressure"
  extends TRANSFORM.Icons.Example;
  package Liquid = TRANSFORM.Media.Interfaces.Fluids.TableBased (
      mediumName="Test liquid",
      enthalpyOfT=false,
      TinK=true,
      T0=300,
      T_min=280,
      T_max=600,
      tableDensity=[300,1000; 400,900; 500,800],
      tableHeatCapacity=[300,1600; 400,1800; 500,2000],
      tableViscosity=[300,2e-3; 400,1e-3; 500,7e-4],
      tableConductivity=[300,0.5; 400,0.4; 500,0.3],
      tableVaporPressure=[300,1e3; 400,5e4; 500,5e5]) "Liquid with cp = 1000 + 2*T and d = 1300 - T";
  package WithPressure = Liquid (singleState=false) "The same with the pressure in the internal energy, for properties only";
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=300e5 "Pressure";
  SI.Temperature T=320 + 200*time/t_unit "Temperature";
  Liquid.BaseProperties medium;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={medium.h/1e3,Liquid.specificEnthalpy(medium.state)/1e3,Liquid.specificInternalEnergy(medium.state)/1e3,
        Liquid.temperature(Liquid.setState_phX(p, medium.h, Liquid.reference_X)),medium.u/1e3,
        WithPressure.specificInternalEnergy(WithPressure.setState_pTX(p, T, WithPressure.reference_X))/1e3,volume.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  // A stirred volume at 5 to 6 bar that warmer liquid flows through
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Liquid, m_flow=100/t_unit, T=420, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(redeclare package Medium = Liquid,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial, massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial, p_start=6e5, T_start=400)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Liquid, R=1e3*t_unit)
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Liquid, p=5e5, T=400, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
equation
  connect(source.ports[1], volume.port_a) annotation (Line(points={{-60,0},{-36,0}}, color={0,127,255}));
  connect(volume.port_b, resistance.port_a) annotation (Line(points={{-24,0},{3,0}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{17,0},{40,0}}, color={0,127,255}));
  medium.p = p;
  medium.T = T;
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>TRANSFORM.Media.Interfaces.Fluids.TableBased</code> with <code>enthalpyOfT = false</code>, for a liquid whose tables are straight lines, at 300 bar.</p>
<p>x[1], x[2]: specific enthalpy from the model of the medium and from the function [kJ/kg]. x[4]: temperature from the pressure and the
enthalpy of the model.</p>
<p>x[3], x[5]: specific internal energy from the function and from the model of the medium [kJ/kg]; with <code>singleState = true</code> it is that at the reference pressure. x[6]: with
<code>singleState = false</code>, at the pressure of the state [kJ/kg]. x[7]: temperature of a stirred volume, in which liquid of 420 K replaces liquid of 400 K.</p>
<p>Status: validated (reference: <code>dh = cp*dT + (1 + T/d*dd/dT)/d*dp</code> integrated by hand, <code>du = T*ds - p*d(1/d)</code> integrated by hand, and for x[7] the balances of mass and energy with <code>u = h - p/d</code>, solved outside Modelica).</p>
</html>"));
end TableBased_PressureEnthalpy;
