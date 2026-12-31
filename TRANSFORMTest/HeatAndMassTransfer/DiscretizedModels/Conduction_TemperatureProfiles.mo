within TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels;
model Conduction_TemperatureProfiles "Temperature along each direction of insulated solids with unequal volumes"
  extends TRANSFORM.Icons.Example;
  package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.Conduction_2D ring(
    redeclare package Material = Material,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_2D_r_z (
        nR=3,
        nZ=2,
        r_inner=0.01,
        r_outer=0.05,
        dzs=[0.1,0.3; 0.1,0.3; 0.1,0.3]),
    ds_reference=[7990,5000; 3000,7990; 6000,2000],
    Ts_start=[300,340; 360,420; 500,310]) "Three volumes in radius, two along the axis"
    annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.Conduction_3D sector(
    redeclare package Material = Material,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_3D (
        nR=2,
        nTheta=2,
        nZ=2,
        r_inner=0.01,
        r_outer=0.05,
        dthetas={{{0.5,0.5},{1,1}},{{0.5,0.5},{1,1}}},
        dzs={{{0.1,0.3},{0.1,0.3}},{{0.1,0.3},{0.1,0.3}}}),
    ds_reference={{{7990,5000},{3000,7990}},{{6000,2000},{4000,7000}}},
    Ts_start={{{300,340},{360,420}},{{500,310},{450,390}}}) "Two volumes in radius, angle and along the axis"
    annotation (Placement(transformation(extent={{20,-20},{60,20}})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.Conduction_2D massless(
    redeclare package Material = Material,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_2D (
        nX=2,
        nY=2,
        length_x=0.02,
        length_y=0.1,
        length_z=0.1),
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    exposeState_b1=true,
    ds_reference=[0,0; 7990,7990],
    T_a1_start=300,
    T_b1_start=400) "Steady plate whose first layer has no mass"
    annotation (Placement(transformation(extent={{-20,-80},{20,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold[2](each use_port=true, T_ext={300,360 + time/600}) annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature hot[2](each use_port=true, T_ext={400 + time/600,440}) annotation (Placement(transformation(extent={{80,-70},{60,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={ring.Ts_1[1],ring.Ts_1[3],ring.Ts_2[2],sector.Ts_1[2],sector.Ts_2[1],sector.Ts_3[2],massless.Ts_1[1],massless.Ts_2[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(cold.port, massless.port_a1) annotation (Line(points={{-60,-60},{-20,-60}}, color={191,0,0}));
  connect(hot.port, massless.port_b1) annotation (Line(points={{60,-60},{20,-60}}, color={191,0,0}));
  annotation (experiment(StopTime=60000, Interval=100, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the temperature profiles <code>Ts_1</code>, <code>Ts_2</code> and <code>Ts_3</code> of <code>Conduction_2D</code> and <code>Conduction_3D</code>: a ring and a sector of a
ring, both insulated, whose volumes differ in size and in density. At the start each profile is the average, by mass, of the given start temperatures.
At the end the temperature is the same everywhere, the average over the whole solid.</p>
<p>x[1] to x[3]: ring, first and last volume in radius, second along the axis. x[4] to x[6]: sector, second volume in radius, first in angle, second along
the axis.</p>
<p>x[7], x[8]: a steady plate between given temperatures, whose first layer has no mass. In this layer both volumes count equally; along the other direction only the second layer counts.</p>
<p>Status: validated (reference: averages by mass of the start temperatures, calculated outside Modelica).</p>
</html>"));
end Conduction_TemperatureProfiles;
