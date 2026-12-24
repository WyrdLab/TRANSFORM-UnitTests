within TRANSFORMTest.Fluid.FittingsAndResistances;
model Tees_Losses
  "A wye with the losses of Crane and a tee with a resistance per leg, dividing and then combining flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  Modelica.Blocks.Sources.Ramp m_flow_run(height=5, duration=1, offset=-3) "Into the straight leg"
    annotation (Placement(transformation(extent={{20,-60},{40,-40}})));
  Modelica.Blocks.Sources.Ramp m_flow_branch(height=1.5, duration=1, offset=-1) "Into the branch"
    annotation (Placement(transformation(extent={{20,60},{40,80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT combined[2](
    redeclare each package Medium = Medium, each p=2e6, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T run[2](
    redeclare each package Medium = Medium, each use_m_flow_in=true, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T branch[2](
    redeclare each package Medium = Medium, each use_m_flow_in=true, each T=360, each nPorts=1)
    annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.TeeJunctionVolumeLoss wye(
    redeclare package Medium = Medium,
    V=1e-5,
    d_run=0.04,
    d_branch=0.03,
    angle=Modelica.Units.Conversions.from_deg(50),
    p_start=2e6,
    T_start=300) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.TeeJunctionVolume_withResistances tee(
    redeclare package Medium = Medium,
    V=1e-5,
    p_start=2e6,
    T_start=300,
    redeclare TRANSFORM.Fluid.FittingsAndResistances.MiterBend resistance_1(dimension=0.04, angle=Modelica.Units.Conversions.from_deg(30)),
    redeclare TRANSFORM.Fluid.FittingsAndResistances.Orifice resistance_2(dimension=0.04, diameter_orifice=0.03),
    redeclare TRANSFORM.Fluid.FittingsAndResistances.MiterBend resistance_3(dimension=0.025, angle=Modelica.Units.Conversions.from_deg(45)))
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  SI.Pressure dp_run=wye.port_1.p - wye.port_2.p "Wye, combined to straight leg";
  SI.Pressure dp_branch=wye.port_1.p - wye.port_3.p "Wye, combined leg to branch";
  SI.Pressure dp_run_tee=tee.port_1.p - tee.port_2.p "Tee, combined to straight leg";
  SI.Pressure dp_branch_tee=tee.port_1.p - tee.port_3.p "Tee, combined leg to branch";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={dp_run,dp_branch,dp_run_tee,dp_branch_tee,wye.K_run,wye.K_branch,wye.medium.T,tee.volume.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:2 loop
    connect(m_flow_run.y, run[i].m_flow_in);
    connect(m_flow_branch.y, branch[i].m_flow_in);
  end for;
  connect(combined[1].ports[1], wye.port_1);
  connect(run[1].ports[1], wye.port_2);
  connect(branch[1].ports[1], wye.port_3);
  connect(combined[2].ports[1], tee.port_1);
  connect(run[2].ports[1], tee.port_2);
  connect(branch[2].ports[1], tee.port_3);
  annotation (experiment(StopTime=1.5, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TeeJunctionVolumeLoss</code> (straight legs of 40 mm, branch of 30 mm at 50 deg) and
<code>TeeJunctionVolume_withResistances</code> (mitered bends of 30 and 45 deg in the combined leg and the branch, an orifice in the straight leg), both with
water at 20 bar. The flow divides at first, 4 kg/s at 300 K, and combines at the end: 2 kg/s at 300 K from the straight leg and 0.5 kg/s at 360 K from the branch. The
three flows pass through zero at different times.</p>
<p>x[1], x[2]: pressure of the combined leg less that of the straight leg and of the branch, wye. x[3], x[4]: the same for the tee. x[5], x[6]: loss
coefficients of the wye. x[7], x[8]: temperature of the mixture, wye and tee.</p>
<p>Status: validated (reference: equations of Crane, Technical Paper No. 410, of Rennels and Hudson, and of Idelchik with the water properties
of IAPWS, and the heat balance of the mixture, calculated outside Modelica).</p>
</html>"));
end Tees_Losses;
