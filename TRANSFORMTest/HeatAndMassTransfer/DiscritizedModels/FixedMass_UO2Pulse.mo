within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model FixedMass_UO2Pulse
  "Fuel rod in a power pulse: the density of the fuel falls with temperature, its mass does not"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.UO2;
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Constants.pi;
  parameter SI.Length R=4.1e-3 "Radius of the rods, 1 m long";
  parameter SI.CoefficientOfHeatTransfer alpha=2e4;
  Real q_ppp(unit="W/m3") = if time < 0.1 then 4e10 else 3e8 "Heat generated in the rods";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D rod(
    exposeState_a1=false,
    exposeState_b1=false,
    redeclare package Material = Mat,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_r (nR=5, r_outer=R),
    redeclare model InternalHeatModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.VolumetricHeatGeneration (q_ppp=q_ppp),
    energyDynamics=Dynamics.FixedInitial,
    T_a1_start=600) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection convection(surfaceArea=2*pi*R, alpha=alpha)
    annotation (Placement(transformation(extent={{-30,30},{-10,50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature water(T=580)
    annotation (Placement(transformation(extent={{20,30},{0,50}})));
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Cylinder_FD rod_FD(
    redeclare package Material = Mat,
    nR=6,
    nZ=3,
    r_outer=R,
    length=1,
    use_q_ppp=true,
    Tref=600,
    energyDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection convection_FD[3](
    surfaceArea=2*pi*R*{0.25,0.5,0.25}, each alpha=alpha)
    annotation (Placement(transformation(extent={{-30,-30},{-10,-10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature water_FD[3](each T=580)
    annotation (Placement(transformation(extent={{20,-30},{0,-10}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia volume(
    redeclare package Material = Mat,
    V=1e-3,
    Q_gen=if time < 1 then 4.6e6 else 0,
    energyDynamics=Dynamics.FixedInitial,
    T_start=300) annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={rod.materials[1].T,rod.materials[5].T,rod_FD.solutionMethod.Ts[1, 2],volume.material.T,sum(rod.ms)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  rod_FD.q_ppp_input = fill(q_ppp, 6, 3);
  connect(rod.port_b1, convection.port_a);
  connect(convection.port_b, water.port);
  connect(rod_FD.heatPorts_outer, convection_FD.port_a);
  connect(convection_FD.port_b, water_FD.port);
  annotation (experiment(StopTime=3, Interval=0.05, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat stored by a solid whose density falls with temperature. Two fuel rods of uranium dioxide at 600 K get 40 GW/m3 for 0.1 s,
then 0.3 GW/m3, and are cooled from outside: <code>Conduction_1D</code> with five volumes and <code>Cylinder_FD</code> with six nodes along the radius.
An insulated <code>UnitVolume_withMedia</code> at 300 K gets 4.6 GJ/m3 in 1 s.</p>
<p>x[1], x[2]: temperature of the inner and the outer volume of the first rod. x[3]: temperature at the axis of the second rod. x[4]: temperature of the
insulated volume. x[5]: mass of the first rod, which does not depend on its start temperature.</p>
<p>Status: validated (reference: separate solution of the heat balances of volumes and nodes of fixed mass; hand calculation for x[4] and x[5]).</p>
</html>"));
end FixedMass_UO2Pulse;
