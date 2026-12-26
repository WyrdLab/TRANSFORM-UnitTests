within TRANSFORMTest.Nuclear.FuelModels;
model FuelRod_OwnMaterials "Fuel rods with materials of the user, built directly on PartialAlloy"
  extends TRANSFORM.Icons.Example;
  package Fuel "Fuel of the user"
    extends TRANSFORM.Media.Interfaces.Solids.PartialAlloy(mediumName="Fuel");
    redeclare record extends ThermodynamicState
      Temperature T "Temperature";
    end ThermodynamicState;
    redeclare function extends setState_T
    algorithm
      state := ThermodynamicState(T=T);
      annotation (Inline=true, smoothOrder=2);
    end setState_T;
    redeclare function extends density
    algorithm
      d := 9000;
      annotation (Inline=true, smoothOrder=2);
    end density;
    redeclare function extends specificHeatCapacityCp
    algorithm
      cp := 350;
      annotation (Inline=true, smoothOrder=2);
    end specificHeatCapacityCp;
    redeclare function extends thermalConductivity
    algorithm
      lambda := 8;
      annotation (Inline=true, smoothOrder=2);
    end thermalConductivity;
    redeclare function extends specificEnthalpy
    algorithm
      h := 350*(state.T - T_reference);
      annotation (Inline=true, smoothOrder=2);
    end specificEnthalpy;
  end Fuel;
  package Clad "Cladding of the user, with a range of its own"
    extends TRANSFORM.Media.Interfaces.Solids.PartialAlloy(mediumName="Clad");
    constant SI.Temperature T_min=300 "Lowest temperature of the data";
    constant SI.Temperature T_max=1500 "Highest temperature of the data";
    redeclare record extends ThermodynamicState
      Temperature T "Temperature";
    end ThermodynamicState;
    redeclare function extends setState_T
    algorithm
      state := ThermodynamicState(T=T);
      annotation (Inline=true, smoothOrder=2);
    end setState_T;
    redeclare function extends density
    algorithm
      d := 7000;
      annotation (Inline=true, smoothOrder=2);
    end density;
    redeclare function extends specificHeatCapacityCp
    algorithm
      cp := 500;
      annotation (Inline=true, smoothOrder=2);
    end specificHeatCapacityCp;
    redeclare function extends thermalConductivity
    algorithm
      lambda := 16;
      annotation (Inline=true, smoothOrder=2);
    end thermalConductivity;
    redeclare function extends specificEnthalpy
    algorithm
      h := 500*(state.T - T_reference);
      annotation (Inline=true, smoothOrder=2);
    end specificEnthalpy;
  end Clad;
  parameter SI.Temperature T_s=600 "Temperature of the cooled surface and at the start";
  TRANSFORM.Nuclear.FuelModels.Regions_2_FD2DCyl cooled(
    nParallel=2,
    redeclare package Material_1 = Fuel,
    redeclare package Material_2 = Clad,
    length=1.2,
    r_1_outer=0.004,
    r_2_outer=0.005,
    T_start_1=T_s,
    T_start_2=T_s,
    Power_in=fill(3000, 4)) "Two rods, cooled at the surface";
  TRANSFORM.Nuclear.FuelModels.Regions_3_FD2DCyl insulated(
    redeclare package Material_1 = Fuel,
    redeclare package Material_2 = Fuel,
    redeclare package Material_3 = Clad,
    length=0.8,
    r_1_outer=0.003,
    r_2_outer=0.004,
    r_3_outer=0.005,
    T_start_1=T_s,
    T_start_2=T_s,
    T_start_3=T_s,
    Power_in=fill(10, 4)) "One rod without cooling, heated in the inner region";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.BoundaryConditions.FixedTemperature_FD surface(nNodes=4, T=fill(T_s, 4)) "Cooled surface";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD noFlow(nNodes=4) "Insulated surface";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={-sum(cooled.heatPorts_b.Q_flow),cooled.region_1.solutionMethod.Ts[1, 2] - cooled.region_1.solutionMethod.Ts[end, 2],cooled.region_2.solutionMethod.Ts[1, 2] - T_s,insulated.region_3.solutionMethod.Ts[end, 3] - T_s})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(surface.port, cooled.heatPorts_b);
  connect(noFlow.port, insulated.heatPorts_b);
  annotation (experiment(StopTime=240, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nuclear.FuelModels.Regions_2_FD2DCyl</code> and <code>Regions_3_FD2DCyl</code> with materials of the user built directly on
<code>Media.Interfaces.Solids.PartialAlloy</code>: constant density, heat capacity and conductivity. The cladding has constants <code>T_min</code> and <code>T_max</code> of its own.
Two parallel rods with a surface at 600 K are heated to the steady state; one rod without cooling heats up.</p>
<p>x[1]: heat flow of the cooled rods. x[2], x[3]: temperature rise over their fuel and over their cladding. x[4]: temperature rise of the surface of the rod without cooling.</p>
<p>Status: validated (reference: heat conduction in cylinders and heat balance, by hand).</p>
</html>"));
end FuelRod_OwnMaterials;
