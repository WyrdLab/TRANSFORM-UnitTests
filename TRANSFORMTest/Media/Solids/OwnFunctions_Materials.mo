within TRANSFORMTest.Media.Solids;
model OwnFunctions_Materials "Materials whose conductivity or density a user replaces"
  extends TRANSFORM.Icons.Example;
  package Fuel "Uranium dioxide with another conductivity"
    extends TRANSFORM.Media.Solids.UO2(mediumName="Fuel");
    redeclare function thermalConductivity "Conductivity of the user"
      extends Modelica.Icons.Function;
      input ThermodynamicState state;
      output ThermalConductivity lambda;
    algorithm
      lambda := 2.5;
      annotation (Inline=true, smoothOrder=2);
    end thermalConductivity;
  end Fuel;
  package Alloy "Inconel 625 with another conductivity and density"
    extends TRANSFORM.Media.Solids.Inconel625(mediumName="Alloy");
    redeclare function thermalConductivity "Conductivity of the user"
      extends Modelica.Icons.Function;
      input ThermodynamicState state;
      output ThermalConductivity lambda;
    algorithm
      lambda := 8 + 0.02*state.T;
      annotation (Inline=true, smoothOrder=2);
    end thermalConductivity;
    redeclare function density "Density of the user"
      extends Modelica.Icons.Function;
      input ThermodynamicState state;
      output Density d;
    algorithm
      d := 8600 - 0.4*state.T;
      annotation (Inline=true, smoothOrder=2);
    end density;
  end Alloy;
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Temperature T_b=600 "Temperature of the cold side";
  Real s=time/t_unit "Input, from 0 to 1";
  SI.Temperature T=600 + 900*s "Temperature for the functions";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D plate(
    redeclare package Material = Fuel,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=4, length_x=0.01, length_y=2, length_z=0.5),
    T_a1_start=640,
    T_b1_start=T_b,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Plate of 1 m2 and 1 cm" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat(use_port=true) "Heat into the plate, 10 to 20 kW" annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold(T=T_b) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={heat.port.T - T_b,Fuel.specificHeatCapacityCp_T(T),Alloy.thermalConductivity_T(T),Alloy.density_T(T)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  heat.Q_flow_ext = 1e4*(1 + s);
  connect(heat.port, plate.port_a1) annotation (Line(points={{-40,0},{-10,0}}, color={191,0,0}));
  connect(plate.port_b1, cold.port) annotation (Line(points={{10,0},{40,0}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for a material that extends one of <code>Media.Solids</code> and replaces its functions.</p>
<p>x[1]: temperature difference over a plate of uranium dioxide whose conductivity is replaced by 2.5 W/(m.K), in steady state. x[2]: its heat capacity, which is not replaced. x[3], x[4]: conductivity and density of
Inconel 625, a material from tables, both replaced by straight lines.</p>
<p>Status: validated (reference: law of Fourier and straight lines by hand; ORNL/TM-2000/351, Eq. 4.2).</p>
</html>"));
end OwnFunctions_Materials;
