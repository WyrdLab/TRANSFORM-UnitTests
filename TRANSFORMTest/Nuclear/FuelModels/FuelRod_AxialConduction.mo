within TRANSFORMTest.Nuclear.FuelModels;
model FuelRod_AxialConduction "Short fuel rods whose power varies along the axis: heat also flows along the rod"
  extends TRANSFORM.Icons.Example;
  import FM = TRANSFORM.Nuclear.FuelModels;
  import CS = TRANSFORM.Media.Solids.CustomSolids;
  import Modelica.Constants.pi;
  package Heat = TRANSFORM.HeatAndMassTransfer;
  parameter Integer nZ=10 "# of axial volumes";
  parameter Real nP=2 "# of parallel rods";
  parameter SI.Length L=0.1 "Length";
  parameter SI.Length r[3]={0.010,0.011,0.014} "Outer radii of the regions";
  parameter SI.CoefficientOfHeatTransfer alpha=500 "Heat transfer coefficient at the surface";
  parameter SI.Temperature T_f=600 "Temperature of the fluid";
  parameter SI.Power P[nZ]={nP*1e7*pi*r[1]^2*L/nZ*(1 + 0.8*nZ/pi*(sin(pi*i/nZ) - sin(pi*(i - 1)/nZ))) for i in 1:nZ}
    "Power of each volume: 1e7 W/m3*(1 + 0.8*cos(pi*z/L))";
  FM.Regions_1_FD2DCyl rod_1(
    nParallel=nP,
    nZ=nZ,
    nR_1=8,
    redeclare package Material_1 = CS.Lambda_20_d_7990_cp_500,
    length=L,
    r_1_outer=r[1],
    T_start_1=T_f,
    Power_in=P) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  FM.Regions_2_FD2DCyl rod_2(
    nParallel=nP,
    nZ=nZ,
    nR_1=8,
    nR_2=3,
    redeclare package Material_1 = CS.Lambda_20_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_10_d_7990_cp_500,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    length=L,
    r_1_outer=r[1],
    r_2_outer=r[2],
    T_start_1=T_f,
    T_start_2=T_f,
    Power_in=P) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  FM.Regions_3_FD2DCyl rod_3(
    nParallel=nP,
    nZ=nZ,
    nR_1=8,
    nR_2=3,
    nR_3=4,
    redeclare package Material_1 = CS.Lambda_20_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_10_d_7990_cp_500,
    redeclare package Material_3 = CS.Lambda_50_d_7990_cp_500,
    length=L,
    r_1_outer=r[1],
    r_2_outer=r[2],
    r_3_outer=r[3],
    T_start_1=T_f,
    T_start_2=T_f,
    T_start_3=T_f,
    Power_in=P) annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Heat.Resistances.Heat.Convection convection[3,nZ](surfaceArea={{nP*2*pi*r[i]*L/nZ for j in 1:nZ} for i in 1:3}, each alpha=alpha)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Heat.BoundaryConditions.Heat.Temperature fluid[3,nZ](each T=T_f) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={rod_1.region_1.solutionMethod.Ts[1, 1],-rod_1.heatPorts_b[1].Q_flow,rod_2.region_1.solutionMethod.Ts[1, 1],
        -rod_2.heatPorts_b[1].Q_flow,rod_3.region_1.solutionMethod.Ts[1, 1],-rod_3.heatPorts_b[1].Q_flow,-rod_1.heatPorts_b[nZ].Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(rod_1.heatPorts_b, convection[1, :].port_a);
  connect(rod_2.heatPorts_b, convection[2, :].port_a);
  connect(rod_3.heatPorts_b, convection[3, :].port_a);
  connect(convection.port_b, fluid.port);
  annotation (experiment(StopTime=3000, Interval=30, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Two parallel rods of 0.1 m with one, two and three regions. The power falls along the rod as a cosine, by a factor of nine from end to end, and the rods are heated from 600 K to the steady state.</p>
<p>x[1], x[3], x[5]: temperature on the center line in the lowest volume. x[2], x[4], x[6]: heat flow of the lowest volume to the fluid, 8 to 14 % below its power, because heat flows along the rod. x[7]: heat flow of the highest volume of the first rod, above its power. The second rod is calculated without heat storage.</p>
<p>Status: validated (reference: exact solution of the steady heat conduction with Bessel functions, for each region).</p>
</html>"));
end FuelRod_AxialConduction;
