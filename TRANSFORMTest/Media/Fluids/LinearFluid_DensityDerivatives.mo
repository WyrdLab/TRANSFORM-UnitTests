within TRANSFORMTest.Media.Fluids;
model LinearFluid_DensityDerivatives "Derivatives of the density and internal energy of a linear liquid, and a tank that is filled with it"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=200e5 "Pressure";
  parameter SI.Temperature T_tank=1100 "Start temperature of the tank and temperature of its inflow";
  SI.Temperature T=700 + 4*time/t_unit "Temperature";
  Medium.ThermodynamicState state=Medium.setState_pT(p, T);
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank(
    redeclare package Medium = Medium,
    A=2,
    V0=0.1,
    level_start=0.5,
    p_start=p,
    T_start=T_tank,
    Q_gen=2e5,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,0},{10,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source(
    redeclare package Medium = Medium,
    m_flow=60,
    h=Medium.specificEnthalpy_pTX(p, T_tank, Medium.X_default),
    nPorts=1) annotation (Placement(transformation(extent={{-50,-40},{-30,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Medium.density_derT_p(state),Medium.density_derp_T(state)/1e-6,Medium.density_derh_p(state)/1e-3,Medium.density_derp_h(state)/1e-6,
        Medium.specificInternalEnergy(state)/1e3,tank.state_liquid.T - T_tank})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], tank.port) annotation (Line(points={{-30,-30},{0,-30},{0,1.6}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for functions of <code>TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid</code>, with FLiNaK at 200 bar from 700 to 1100 K.</p>
<p>x[1], x[2]: derivatives of the density by temperature [kg/(m3.K)] and by pressure [1e-6 kg/(m3.Pa)] with the other one constant. x[3], x[4]: derivatives by enthalpy at constant pressure [1e-3
kg2/(m3.J)] and by pressure at constant enthalpy [1e-6 kg/(m3.Pa)]. x[5]: specific internal energy [kJ/kg]. x[6]: temperature rise of a tank that is heated with 200 kW and filled at constant surface
pressure with liquid of its start temperature.</p>
<p>Status: validated (reference: x[1] to x[4] differences of the density equation, x[5] <code>h - p/d</code>, x[6] energy balance at constant pressure
<code>m*cp*(T - T_start) = Q*time</code>, all outside Modelica).</p>
</html>"));
end LinearFluid_DensityDerivatives;
