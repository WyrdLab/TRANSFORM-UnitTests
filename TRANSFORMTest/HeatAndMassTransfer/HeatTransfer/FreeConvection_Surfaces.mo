within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model FreeConvection_Surfaces "Heat from surfaces in still air, and a surface that is warmer and colder than the gas in turn"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.DryAirNasa;
  package Argon = Modelica.Media.IdealGases.SingleGases.Ar;
  import TRANSFORM.Types.FreeConvectionSurface;
  model Surface "Surface between two temperatures"
    replaceable package Medium = Air constrainedby Modelica.Media.Interfaces.PartialMedium;
    parameter FreeConvectionSurface surface;
    parameter SI.Length dimension;
    parameter SI.Area area=1;
    parameter SI.Temperature T_fluid=296.15;
    parameter SI.Pressure p=1.01325e5;
    input SI.Temperature T_wall;
    TRANSFORM.HeatAndMassTransfer.Resistances.Heat.ConvectionMedia convection(
      redeclare package Medium = Medium,
      states={Medium.setState_pTX(p, T_fluid, Medium.X_default)},
      dimensions={dimension},
      surfaceAreas={area},
      redeclare model HeatTransferCoeff = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.FreeConvection (surface=surface));
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall(use_port=true, T_ext=T_wall);
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature fluid(T=T_fluid);
  equation
    connect(wall.port, convection.port_a[1]);
    connect(convection.port_b[1], fluid.port);
  end Surface;
  Surface door(surface=FreeConvectionSurface.Vertical, dimension=0.71, area=0.71*1.02, T_wall=505.15*(1 - 0.1*time)) "Glass door of a fireplace";
  Surface pipe(surface=FreeConvectionSurface.HorizontalCylinder, dimension=0.1, area=Modelica.Constants.pi*0.1, T_wall=438.15*(1 - 0.1*time)) "One meter of a steam pipe";
  Surface up(redeclare package Medium = Argon, surface=FreeConvectionSurface.HorizontalFacingUp, dimension=0.25, T_fluid=600, T_wall=600 + 50*sin(2*Modelica.Constants.pi*time));
  Surface down(redeclare package Medium = Argon, surface=FreeConvectionSurface.HorizontalFacingDown, dimension=0.25, T_fluid=600, T_wall=600 + 50*sin(2*Modelica.Constants.pi*time));
  Surface sphere(redeclare package Medium = Argon, surface=FreeConvectionSurface.Sphere, dimension=0.25, T_fluid=600, T_wall=600 + 50*sin(2*Modelica.Constants.pi*time));
  Surface cold(redeclare package Medium = Modelica.Media.Water.StandardWater, surface=FreeConvectionSurface.HorizontalFacingUp, dimension=0.25, p=2e5, T_fluid=273.65, T_wall=273.65 + 0.4*sin(2*Modelica.Constants.pi*time)) "Water below 4 degC, which is lighter where it is colder";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={door.convection.Q_flows[1],pipe.convection.Q_flows[1],up.convection.Q_flows[1],down.convection.Q_flows[1],sphere.convection.Q_flows[1],cold.convection.Q_flows[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06),
    Documentation(info="<html>
<p>Validation test for <code>FreeConvection</code> in <code>ConvectionMedia</code>.</p>
<p>Heat flow in W from x[1]: a glass door and x[2]: a steam pipe in air, while they cool; to argon of 600 K from x[3]: a surface that faces up, x[4]: one that faces down and x[5]: a sphere, each up to 50 K warmer and colder in turn; x[6]: from a surface that faces up to water of 0.5 &deg;C, up to 0.4 K warmer and colder.</p>
<p>Status: validated (reference: the correlations with the properties of another source, calculated outside Modelica; x[1] and x[2] start at two examples of a textbook).</p>
</html>"));
end FreeConvection_Surfaces;
