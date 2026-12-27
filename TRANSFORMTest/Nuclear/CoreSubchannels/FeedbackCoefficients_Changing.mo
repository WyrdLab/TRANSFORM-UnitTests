within TRANSFORMTest.Nuclear.CoreSubchannels;
model FeedbackCoefficients_Changing "Reactivity feedback with coefficients that change during the run"
  extends TRANSFORM.Icons.Example;
  import CC = TRANSFORM.Nuclear.CoreSubchannels;
  import CS = TRANSFORM.Media.Solids.CustomSolids;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  model Channel = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
      crossArea=5e-4,
      perimeter=0.12,
      length=1.5,
      nPins=3);
  model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region;
  parameter SI.Temperature Tref_fuel=280 "Fuel temperature without feedback, below all in the run";
  parameter SI.Temperature Tref_coolant=300 "Coolant temperature without feedback, below all in the run";
  TRANSFORM.Units.TempFeedbackCoeff a_fuel[2]={-2e-5,-3e-5}*(1 + time/50) "Coefficients of the fuel, three times as large at the end";
  TRANSFORM.Units.TempFeedbackCoeff a_coolant[2]={-1e-4,-5e-5}*(1 - time/200) "Coefficients of the coolant, half as large at the end";
  CC.Regions_1 core1(
    redeclare package Medium = Medium,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare model Geometry = Channel (rs_outer={0.0045}),
    redeclare model HeatTransfer = HeatTransfer,
    alpha_fuel=a_fuel[1],
    alpha_coolant=a_coolant[1],
    nParallel=50,
    Q_nominal=2e6,
    specifyPower=true,
    p_a_start=2e5,
    T_a_start=320,
    m_flow_a_start=20,
    Teffref_fuel=Tref_fuel,
    Teffref_coolant=Tref_coolant,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  CC.Regions_3 core3(
    redeclare package Medium = Medium,
    redeclare package Material_1 = CS.Lambda_10_d_7990_cp_500,
    redeclare package Material_2 = CS.Lambda_0_33_d_1200_cp_500,
    redeclare package Material_3 = CS.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Channel (rs_outer={0.0038,0.004,0.0045}),
    redeclare model HeatTransfer = HeatTransfer,
    alpha_fuel=a_fuel[2],
    alpha_coolant=a_coolant[2],
    nParallel=50,
    Q_nominal=1e6,
    specifyPower=true,
    p_a_start=2e5,
    T_a_start=320,
    m_flow_a_start=20,
    Teffref_fuel=Tref_fuel,
    Teffref_coolant=Tref_coolant,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  Modelica.Fluid.Sources.MassFlowSource_T inlet[2](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each m_flow=20,
    each T=320);
  Modelica.Fluid.Sources.Boundary_pT outlet[2](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each p=1.9e5,
    each T=320);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x=1e5*{core1.kinetics.rhos_feedback[1]/(core1.fuelModel.region_1.solutionMethod.T_effective - Tref_fuel),core1.kinetics.rhos_feedback[2]/(core1.coolantSubchannel.summary.T_effective - Tref_coolant),
        core3.kinetics.rhos_feedback[1]/(core3.fuelModel.region_1.solutionMethod.T_effective - Tref_fuel),core3.kinetics.rhos_feedback[2]/(core3.coolantSubchannel.summary.T_effective - Tref_coolant)},
    x_reference={-2*(1 + time/50),-10*(1 - time/200),-3*(1 + time/50),-5*(1 - time/200)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet[1].ports[1], core1.port_a);
  connect(inlet[2].ports[1], core3.port_a);
  connect(core1.port_b, outlet[1].ports[1]);
  connect(core3.port_b, outlet[2].ports[1]);
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the inputs <code>alpha_fuel</code> and <code>alpha_coolant</code> of <code>CoreSubchannels.Regions_1</code> and <code>Regions_3</code>, given as
functions of time, as they would follow burnup or temperature. The power is given, so the feedback does not act back on it.</p>
<p>x[1], x[2]: reactivity from fuel and coolant over the temperature above the reference (1e-5/K) with <code>Regions_1</code>. x[3], x[4]: the same with
<code>Regions_3</code>.</p>
<p>Status: validated (reference: the given coefficients, by hand).</p>
</html>"));
end FeedbackCoefficients_Changing;
