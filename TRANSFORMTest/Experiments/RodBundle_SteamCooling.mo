within TRANSFORMTest.Experiments;
model RodBundle_SteamCooling "Steam cools the dry upper part of a rod bundle: six steady states of the THTF (NUREG/CR-2456)"
  extends TRANSFORM.Icons.Example;
  Real x=min(1, max(0, (time - 500)/500)) "Place along the dry part: moves from its lower end (0) to the top (1), so that a plot over time shows the profile";
  Bundle test_I(p=4.50308e+06, m_flow=0.18396, q=2220.61, loss=0.01767, nV=13,
    z={3.02,3.12,3.2,3.27,3.34,3.4,3.45,3.5,3.57,3.62},
    Ts_vapor={606.655,636.71,659.745,684.118,706.575,723.024,738.697,754.629,778.067,792.378},
    Ts_rod={933.071,950.543,972.22,978.729,912.223,952.954,1014.39,1031.11,1052.81,1062.23},
    q_rods=1e4*{7.84436,7.85436,7.98209,7.86334,7.5028,7.72733,7.89253,7.84797,7.91632,7.919},
    x=x) "Test 3.09.10I"
    annotation (Placement(transformation(extent={{-70,20},{-50,40}})));
  Bundle test_J(p=4.20079e+06, m_flow=0.0782442, q=1066.58, loss=0.05167, nV=13,
    z={3.02,3.12,3.2,3.27,3.34,3.4,3.45,3.5,3.57,3.62},
    Ts_vapor={629.279,662.795,687.561,712.224,736.075,753.549,769.984,786.077,811.058,826.241},
    Ts_rod={931.686,958.129,973.569,969.363,911.71,930.967,977.194,1002.92,1026.76,1029.22},
    q_rods=1e4*{3.70499,3.69402,3.71641,3.68904,3.50107,3.631,3.6943,3.67536,3.6962,3.70017},
    x=x) "Test 3.09.10J"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  Bundle test_K(p=4.00692e+06, m_flow=0.0193361, q=316.974, loss=0.176, nV=22,
    z={2.42,2.51,2.58,2.66,2.84,2.89,2.97,3.02,3.12,3.2,3.27,3.34,3.4,3.45},
    Ts_vapor={565.336,597.368,622.641,648.816,706.92,726.059,753.179,772.719,809.211,833.851,854.821,876.297,891.573,902.684},
    Ts_rod={788.316,790.347,815.314,839.62,868.739,888.227,914.797,915.549,934.066,943.869,961.158,963.127,987.453,995.097},
    q_rods=1e4*{1.08859,1.09002,1.11153,1.1151,1.0918,1.10517,1.12283,1.08756,1.08795,1.07704,1.05792,1.03157,1.04654,1.04534},
    x=x) "Test 3.09.10K"
    annotation (Placement(transformation(extent={{50,20},{70,40}})));
  Bundle test_L(p=7.52e+06, m_flow=0.179916, q=2168.06, loss=0.01707, nV=13,
    z={3.02,3.12,3.2,3.27,3.34,3.4,3.45,3.5,3.57,3.62},
    Ts_vapor={574.712,596.938,614.537,632.661,649.36,663.398,676.69,689.63,708.571,720.612},
    Ts_rod={909.232,960.18,985.814,981.984,859.821,892.403,945.91,973.096,993.451,999.945},
    q_rods=1e4*{7.43256,7.39421,7.44862,7.41369,7.08053,7.319,7.47207,7.41099,7.42993,7.41609},
    x=x) "Test 3.09.10L"
    annotation (Placement(transformation(extent={{-70,-40},{-50,-20}})));
  Bundle test_M(p=6.96e+06, m_flow=0.0780733, q=1022.71, loss=0.04227, nV=13,
    z={3.02,3.12,3.2,3.27,3.34,3.4,3.45,3.5,3.57,3.62},
    Ts_vapor={631.011,658.49,679.156,699.758,719.427,734.224,747.82,761.256,780.799,792.765},
    Ts_rod={849.258,875.811,901.479,923.076,875.106,905.63,946.836,978.404,1007.11,1017.23},
    q_rods=1e4*{3.53755,3.52368,3.54236,3.53615,3.35672,3.4933,3.5286,3.52447,3.53226,3.52834},
    x=x) "Test 3.09.10M"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  Bundle test_N(p=7.1e+06, m_flow=0.0284625, q=474.161, loss=0.1622, nV=23,
    z={2.42,2.51,2.58,2.66,2.84,2.89,2.97,3.02,3.12,3.2,3.27,3.34,3.4,3.45,3.5},
    Ts_vapor={588.247,616.694,640.639,666.19,725.217,744.769,771.117,789.168,824.405,849.219,870.115,890.308,905.438,915.321,924.891},
    Ts_rod={720.958,744.622,769.567,795.132,834.7,862.501,885.221,898.452,921.259,939.301,961.098,956.15,986.135,999.748,1011.3},
    q_rods=1e4*{1.62135,1.617,1.60219,1.64224,1.55495,1.65485,1.65485,1.64296,1.64012,1.64861,1.6427,1.55603,1.618,1.63815,1.63442},
    x=x) "Test 3.09.10N"
    annotation (Placement(transformation(extent={{50,-40},{70,-20}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
protected
  model Bundle "Dry part of the bundle with the average steam flow"
    replaceable package Medium = Modelica.Media.Water.StandardWater constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium;
    parameter SI.Pressure p "Measured: pressure";
    parameter SI.MassFlowRate m_flow "Measured: steam flow";
    parameter Real q(unit="W/m") "Measured: power per length of a rod";
    parameter Real loss "Measured: fraction of the heat lost to the surroundings";
    parameter Integer nV "Number of volumes: the first one ends at the lowest level";
    parameter SI.Length z[:] "Levels of the thermocouples above the start of the heated length";
    parameter SI.Temperature Ts_vapor[size(z, 1)] "Steam temperature of the report, from its heat balance";
    parameter SI.Temperature Ts_rod[size(z, 1)] "Measured: mean surface temperature of the rods";
    parameter SI.HeatFlux q_rods[size(z, 1)] "Measured: heat flux of the rods away from the box";
    input Real x "Place along the dry part, 0 to 1";
    parameter Integer nRods=60 "Number of heated rods";
    parameter SI.Length D_rod=0.0095 "Diameter of a rod";
    parameter SI.Area A=0.183960/29.7614 "Flow area: flow over mass flux in the report";
    parameter SI.Length D_h=0.0123 "Hydraulic diameter of a channel between the rods";
    final parameter SI.Length dz=(z[end] - z[1])/(nV - 1) "Length of a volume";
    final parameter SI.Power Q_dz=nRods*q*(1 - loss)*dz "Heat given to the steam in one volume";
    final parameter SI.SpecificEnthalpy h_in=Medium.specificEnthalpy_pT(p, Ts_vapor[1]) - Q_dz/m_flow "Enthalpy that gives the first level its temperature";
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source(m_flow=m_flow, h=h_in, nPorts=1, redeclare package Medium = Medium);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(p=p, h=h_in, nPorts=1, redeclare package Medium = Medium);
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface channel(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
          nV=nV, crossAreas=fill(A, nV), dimensions=fill(D_h, nV), dlengths=fill(dz, nV), dheights=fill(dz, nV)),
      redeclare model HeatTransfer =
          TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
      redeclare model InternalHeatGen =
          TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration (Q_gen=Q_dz),
      useLumpedPressure=true, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, exposeState_a=false, exposeState_b=true, p_a_start=p, p_b_start=p, h_a_start=h_in + Q_dz/m_flow, h_b_start=h_in + nV*Q_dz/m_flow, use_Ts_start=false, m_flow_a_start=m_flow) "The steam between the rods";
    SI.Length z_x=z[1] + x*(z[end] - z[1]) "Present place";
    SI.Temperature T_vapor=Modelica.Math.Vectors.interpolate(linspace(z[1], z[end], nV), channel.mediums.T, z_x) "Steam temperature";
    SI.HeatFlux q_rod=Modelica.Math.Vectors.interpolate(z, q_rods, z_x) "Heat flux of a rod";
    SI.CoefficientOfHeatTransfer alpha=Modelica.Math.Vectors.interpolate(linspace(z[1], z[end], nV), channel.heatTransfer.alphas[:, 1], z_x) "Heat transfer coefficient";
    SI.Temperature T_rod=T_vapor + q_rod/alpha "Surface temperature of a rod";
    SI.Temperature T_rod_measured=Modelica.Math.Vectors.interpolate(z, Ts_rod, z_x) "Measured surface temperature";
    SI.Temperature T_vapor_report=Modelica.Math.Vectors.interpolate(z, Ts_vapor, z_x) "Steam temperature of the report";
  equation
    connect(source.ports[1], channel.port_a);
    connect(channel.port_b, sink.ports[1]);
  end Bundle;
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-6), Documentation(info="<html>
<p>The water has boiled down to a level inside an electrically heated bundle of 64 rods, and only steam cools the rods above it. Each instance is one steady state of the experiment. After 500 s the place <code>x</code> moves up along the dry part, so <code>T_rod</code> and <code>T_rod_measured</code> over time are the temperature profiles over the height.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>One channel with the average steam flow. It starts at the lowest level with the steam temperature of the report.</li>
<li>The heat transfer is the standard choice for one phase, <code>Nus_SinglePhase_2Region</code>. It has no radiation from the rods to the steam and no effect of the spacer grids. Both are strong here.</li>
<li>The heat loss is spread evenly over the length.</li>
</ul>
<h4>References</h4>
<p>NUREG/CR-2456 (ORNL-5848), Oak Ridge National Laboratory, 1982: conditions and measured values from Appendix B.</p>
</html>"));
end RodBundle_SteamCooling;
