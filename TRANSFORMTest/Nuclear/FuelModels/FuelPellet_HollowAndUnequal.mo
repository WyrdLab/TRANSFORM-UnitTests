within TRANSFORMTest.Nuclear.FuelModels;
model FuelPellet_HollowAndUnequal
  "Fuel pins with a hollow pellet and with axial volumes of unequal height: heat flow and temperature rise"
  extends TRANSFORM.Icons.Example;
  import FM = TRANSFORM.Nuclear.FuelModels;
  import BC = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.BoundaryConditions;
  import CS = TRANSFORM.Media.Solids.CustomSolids;
  parameter Real nP=3 "# of parallel pins";
  parameter SI.Temperature T_s=600 "Temperature of the outer surface";
  parameter SI.Length z[4]={0.05,0.2,0.45,0.8} "Centers of volumes of 0.1, 0.2, 0.3 and 0.4 m";
  FM.Regions_1_FD2DCyl hollow(
    nParallel=nP,
    nR_1=15,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    length=1,
    r_1_inner=0.002,
    r_1_outer=0.005,
    T_start_1=T_s,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Power_in=fill(1500, 4)) "Hollow pellet, equal heights";
  FM.Regions_2_FD2DCyl unequal(
    nParallel=nP,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_20_d_7990_cp_500,
    length=1,
    zs=z,
    r_1_outer=0.0045,
    r_2_outer=0.0052,
    T_start_1=T_s,
    T_start_2=T_s,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Power_in={1200,500,900,300}) "Unequal heights, any power";
  FM.Regions_3_FD2DCyl both(
    nParallel=nP,
    nR_1=15,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_0_33_d_1200_cp_500,
    redeclare package Material_3 = CS.Lambda_20_d_7990_cp_500,
    length=1,
    zs=z,
    r_1_inner=0.001,
    r_1_outer=0.0045,
    r_2_outer=0.0046,
    r_3_outer=0.0052,
    T_start_1=T_s,
    T_start_2=T_s,
    T_start_3=T_s,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Power_in={500,1000,1500,2000}) "Hollow pellet, unequal heights, the same power per length";
  BC.FixedTemperature_FD surface[3](each nNodes=4, each T=fill(T_s, 4)) "Outer surfaces";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={-sum(hollow.heatPorts_b.Q_flow),hollow.region_1.solutionMethod.Ts[1, 2] - T_s,-sum(
        unequal.heatPorts_b.Q_flow),-both.heatPorts_b[1].Q_flow,-both.heatPorts_b[4].Q_flow,-sum(both.heatPorts_b.Q_flow),both.region_1.solutionMethod.Ts[1, 3] - T_s})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(surface[1].port, hollow.heatPorts_b);
  connect(surface[2].port, unequal.heatPorts_b);
  connect(surface[3].port, both.heatPorts_b);
  annotation (experiment(StopTime=600, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>FuelModels.Regions_1_FD2DCyl</code>, <code>Regions_2_FD2DCyl</code> and <code>Regions_3_FD2DCyl</code>: three
parallel pins of 1 m with four axial volumes and a surface at 600 K, heated from 600 K to the steady state. The first pin has a hollow pellet
and equal volumes; the second a solid pellet, volumes of 0.1, 0.2, 0.3 and 0.4 m and any power in them; the third a hollow pellet, the same
volumes and the same power per length, so that no heat flows along the axis.</p>
<p>x[1], x[2]: heat flow and temperature rise from the surface to the inner wall, first pin. x[3]: heat flow of the second. x[4] to x[7]: heat
flow of the lowest and of the highest volume, of all volumes, and temperature rise, third pin.</p>
<p>Status: validated (reference: heat balance and the conduction solution of a hollow cylinder with uniform heat generation and an adiabatic
inner wall, by hand).</p>
</html>"));
end FuelPellet_HollowAndUnequal;
