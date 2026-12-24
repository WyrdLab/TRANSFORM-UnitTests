within TRANSFORMTest.Media.Fluids;
model SimpleMedium_Derivatives "Sodium with straight line properties that is heated slowly, and time derivatives of the properties"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear;
  package Other = TRANSFORM.Media.Fluids.Sodium.Sodium_simpleLinear (cv_T_coef={1,500}, cp_h_coef={1e-4,1200});
  parameter SI.Time t_unit=1000 "Unit of time";
  Real dT(unit="K/s")=3*(1 + time/t_unit) "Rate of change of the temperature";
  Real dh(unit="W/kg")=2e4*(1 + time/t_unit) "Rate of change of the enthalpy";
  parameter SI.TemperatureSlope slope=0.3 "Rate of change of T";
  parameter SI.Temperature T0=600 "Temperature at the start";
  SI.Temperature T=T0 + slope*time "Temperature that changes in time";
  Real cp=Na.specificHeatCapacityCp_T(T) "Heat capacity at T";
  Real dcp=der(cp) "Time derivative that the tool finds";
  SI.ThermalConductivity lambda=Na.thermalConductivity_T(T) "Thermal conductivity at T";
  Real dlambda=der(lambda) "Time derivative that the tool finds";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Na,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1),
    p_start=1e5,
    T_start=T0,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=875.042) "Heated with 1 W per kg" annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary(
    redeclare package Medium = Na,
    p=1e5,
    T=T0,
    nPorts=1) annotation (Placement(transformation(extent={{40,-10},{20,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={volume.medium.T - T0,dcp/1e-3,Na.density_T_der(T, dT),Na.dynamicViscosity_T_der(T, dT)/1e-6,
      Na.specificHeatCapacityCp_T_der(T, dT)/1e-3,Other.specificHeatCapacityCp_h_der(2e5, dh),Other.specificHeatCapacityCv_T_der(T, dT),Na.thermalConductivity_T_der(T, dT),
      Na.velocityOfSound_T_der(T, dT),dlambda/1e-3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(volume.port_b, boundary.ports[1]) annotation (Line(points={{-4,0},{20,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    __OpenModelica_commandLineOptions="-d=-inlineFunctions",
    Documentation(info="<html>
<p>Test of the functions named <code>_der</code> of <code>TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other</code> and of the energy balance of a volume with this
medium.</p>
<p>x[1]: temperature rise of 1 m3 of sodium at 600 K that is heated with 1 W/kg. x[2]: time derivative of the heat capacity as the tool finds it, with 0.3 K/s, in
1e-3 J/(kg.K.s). x[3] to x[9]: the functions for density, viscosity (1e-6), heat capacity at constant pressure from temperature (1e-3) and from enthalpy, heat capacity at constant volume,
conductivity and velocity of sound, with 3 to 6 K/s or 2e4 to 4e4 W/kg. x[10]: time derivative of the conductivity as the tool finds it, in 1e-3 W/(m.K.s).</p>
<p>OpenModelica runs this test without putting functions in line, because only then it uses the <code>derivative</code> annotation of the conductivity.</p>
<p>Status: validated (reference: energy balance <code>d*V*cp*der(T) = Q</code> and derivatives of the straight lines, by hand).</p>
</html>"));
end SimpleMedium_Derivatives;
