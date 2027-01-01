within TRANSFORMTest.Experiments;
model PalladiumMembrane_Deuterium "Deuterium passes through thin hot palladium: three membranes, up to 13 pressures each (Kizu et al., 2001)"
  extends TRANSFORM.Icons.Example;
  import Modelica.Constants.R;
  model Membrane "One membrane between the supply and a pumped chamber, with two laws for the uptake of deuterium, and with a limited speed at the surface"
    parameter SI.Temperature T "Temperature of the membrane";
    parameter SI.Length L "Thickness of the membrane";
    parameter SI.Area A=1.8e-4 "Area of the membrane";
    parameter SI.Length w=1 "Width of the modeled plane; only the area counts";
    parameter SI.VolumeFlowRate V_flow=0.1 "Pumping speed of the chamber behind the membrane";
    parameter SI.Temperature T_gas=300 "Temperature of the gas in the chamber";
    parameter SI.Pressure ps[:] "Measured: pressure of deuterium before the membrane";
    parameter Real Js[size(ps, 1)](each unit="mol/(m2.s)") "Measured: deuterium gas through the membrane";
    parameter Real n=0.9297 "Exponent of the pressure in the fitted law of earlier calculations";
    parameter SI.DiffusionCoefficient D0=2.636e-4 "Diffusion coefficient of earlier calculations, at infinite temperature";
    parameter SI.Temperature T_D=1315.8 "Its activation energy over the gas constant";
    parameter Real K_fit=1.511e23/6.02214076e23*exp(-5918/T) "Atoms in the metal at 1 Pa in the fitted law, mol/m3";
    parameter Real Phi=2.20e-7/sqrt(2)*exp(-1885/T) "Permeability of clean palladium for deuterium gas, mol/(m.s.Pa^0.5)";
    parameter Real K_clean=2*Phi/(D0*exp(-T_D/T)) "Atoms in the metal at 1 Pa in clean palladium, mol/m3";
    parameter Real kd(unit="mol/(m2.s.Pa)") "Deuterium gas that a clean surface takes up, set from the pressures below 0.01 Pa";
    Integer i=max(1, min(size(ps, 1) - 1, 1 + integer(time))) "Interval between two measured pressures";
    SI.Pressure p=exp(log(ps[i]) + (time - (i - 1))*(log(ps[i + 1]) - log(ps[i]))) "Pressure before the membrane, through all measured values";
    Real J_measured(unit="mol/(m2.s)")=exp(log(Js[i]) + (time - (i - 1))*(log(Js[i + 1]) - log(Js[i]))) "Measured flow";
    Real J_fitted(unit="mol/(m2.s)")=wall[1].portM_a1.n_flow[1]/2/A "Deuterium gas, fitted law";
    Real J_clean(unit="mol/(m2.s)")=wall[2].portM_a1.n_flow[1]/2/A "Deuterium gas, equilibrium at clean surfaces";
    Real J_surface(unit="mol/(m2.s)")=wall[3].portM_a1.n_flow[1]/2/A "Deuterium gas, clean palladium and a limited speed at the surfaces";
    SI.Pressure p_behind[3]=before_pump_C.*R*T_gas "Pressure behind the membrane";
    SI.Concentration before_pump_C[3]={pump[j].port_a.C[1] for j in 1:3} "Deuterium gas behind the membrane";
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration supply[3](each use_port=true);
    TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface inside[2](
      Ka={{1/(R*T_gas)},{1/(R*T_gas)}}, Kb={{K_fit},{K_clean}}, nb={{1/n},{2}}) "Surface before the membrane";
    TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface outside[2](
      Ka={{1/(R*T_gas)},{1/(R*T_gas)}}, Kb={{K_fit},{K_clean}}, nb={{1/n},{2}}) "Surface behind the membrane";
    TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface_finiteRate slow[2](
      each surfaceArea=A, each ks={2*kd}, each Ka={1/(R*T_gas)}, each Kb={K_clean}, each nb={2}) "Both surfaces with a limited speed; two atoms in each molecule";
    TRANSFORM.HeatAndMassTransfer.DiscretizedModels.HMTransfer_1D wall[3](
      each energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      each T_a1_start=T,
      redeclare each package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
      redeclare each model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=5, length_x=L, length_y=A/w, length_z=w),
      redeclare each model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.ArrheniusEquation (
          use_RecordData=false, D_ab0=D0, Ea=T_D*R)) "Palladium";
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature heater[3,2](each T=T);
    TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Convection pump[3](each surfaceArea=1, each alphaM={2*V_flow}) "Two atoms in each molecule";
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration vacuum[3];
  equation
    for j in 1:2 loop
      connect(supply[j].port, inside[j].port_a);
      connect(inside[j].port_b, wall[j].portM_a1);
      connect(wall[j].portM_b1, outside[j].port_b);
      connect(outside[j].port_a, pump[j].port_a);
    end for;
    connect(supply[3].port, slow[1].port_a);
    connect(slow[1].port_b, wall[3].portM_a1);
    connect(wall[3].portM_b1, slow[2].port_b);
    connect(slow[2].port_a, pump[3].port_a);
    for j in 1:3 loop
      supply[j].C_ext[1] = p/(R*T_gas);
      connect(pump[j].port_b, vacuum[j].port);
      connect(heater[j, 1].port, wall[j].port_a1);
      connect(heater[j, 2].port, wall[j].port_b1);
    end for;
  end Membrane;
  Membrane thick_825(
    T=825, L=5e-05, kd=3.49e-4,
    ps={0.0002519,0.0006025,0.0013,0.00266,0.007205,0.01443,0.0269,0.06524,0.1213,0.3029,0.7867,1.631,3.346},
    Js={4.167e-08,1.008e-07,2.205e-07,4.469e-07,1.261e-06,2.358e-06,3.912e-06,9.024e-06,1.511e-05,3.059e-05,6.729e-05,0.0001094,0.0001994}) "50 micrometer, 825 K" annotation (Placement(transformation(extent={{-20,40},{0,60}})));
  Membrane thin_825(
    T=825, L=2.5e-05, kd=8.15e-4,
    ps={0.0002417,0.0005541,0.002559,0.007158,0.01334,0.02715,0.0645,0.1224,0.3056,0.792,1.609,3.355,3.355},
    Js={1.22e-07,2.27e-07,8.547e-07,2.426e-06,4.412e-06,8.404e-06,1.786e-05,3.214e-05,5.57e-05,0.0001185,0.0002082,0.000364,0.000364}) "25 micrometer, 825 K" annotation (Placement(transformation(extent={{-20,0},{0,20}})));
  Membrane thin_865(
    T=865, L=2.5e-05, kd=9.12e-4,
    ps={0.001237,0.002576,0.007222,0.01323,0.02701,0.06522,0.1211,0.3039,0.7867,1.61,3.351,3.351,3.351},
    Js={5.005e-07,1.326e-06,2.817e-06,5.201e-06,1.104e-05,2.194e-05,3.814e-05,6.694e-05,0.0001555,0.0002603,0.0004598,0.0004598,0.0004598}) "25 micrometer, 865 K" annotation (Placement(transformation(extent={{-20,-40},{0,-20}})));
  annotation (Documentation(info="<html>
<p>Deuterium gas at low pressure stands before a thin hot palladium membrane and is pumped away behind it. At the times 0, 1, 2 ... the pressure is one of the measured pressures; in between it rises steadily. The model calculates the deuterium that passes for two laws of uptake at the surfaces:</p>
<ul>
<li><code>J_fitted</code>: the amount in the metal is proportional to the pressure to the power 0.9297, with the data that earlier calculations of this experiment used.</li>
<li><code>J_clean</code>: Sieverts' law, power 0.5, with the permeability measured for clean palladium. Only the product of diffusion coefficient and solubility counts in a steady state, so the diffusion coefficient is the same.</li>
<li><code>J_surface</code>: clean palladium as before, but the surfaces take up and release deuterium at a limited speed (<code>SolubilityInterface_finiteRate</code>). The speed was set for each
membrane from the three to five pressures below 0.01 Pa; the flow at the higher pressures, up to 3.4 Pa, is a prediction for the same membrane. The two membranes at 825 K need speeds that differ by a factor of 2.3.</li>
</ul>
<h4>References</h4>
<ul>
<li>K. Kizu, A. Pisarev, T. Tanabe. Co-permeation of deuterium and hydrogen through Pd. <i>Journal of Nuclear Materials</i> 289 (2001) 291-302.</li>
<li>J. Ambrosek, G. R. Longhurst. <i>Verification and Validation of TMAP7</i>. INEEL/EXT-04-01657, Idaho National Laboratory, 2008.</li>
<li>S. A. Steward. <i>Review of Hydrogen Isotope Permeability Through Materials</i>. UCRL-53441, Lawrence Livermore National Laboratory, 1983.</li>
</ul>
</html>"), experiment(StopTime=12, Interval=0.05, Tolerance=1e-6));
end PalladiumMembrane_Deuterium;
