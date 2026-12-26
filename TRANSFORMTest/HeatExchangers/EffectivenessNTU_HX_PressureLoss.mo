within TRANSFORMTest.HeatExchangers;
model EffectivenessNTU_HX_PressureLoss "Outlet temperature of wet steam that loses pressure in EffectivenessNTU_HX"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Time t_ref=1 "Unit of time";
  TRANSFORM.HeatExchangers.EffectivenessNTU_HX hx[2](
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    each UA=3000,
    each cp_1=1e10,
    each R_1=1.5e5,
    each R_2=2e4) "Steam from port a to port b, and from port b to port a" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam_in[2](
    redeclare package Medium = Medium,
    each m_flow=2,
    each h=2.7e6,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam_out[2](
    redeclare package Medium = Medium,
    each use_p_in=true,
    p_in={5e5 - 2e5*time/t_ref,6e5 - 2e5*time/t_ref},
    each h=2.7e6,
    each nPorts=1) annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_in[2](
    redeclare package Medium = Medium,
    each m_flow=3,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out[2](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.HeatExchangers.EffectivenessNTU_HX hx2[2](
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    each UA=3500,
    each cp_2=1e10,
    each R_1=1e4,
    each R_2=1.2e5) "The same with the steam on side 2" annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam_in2[2](
    redeclare package Medium = Medium,
    each m_flow=2.5,
    each h=2.7e6,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-100},{40,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam_out2[2](
    redeclare package Medium = Medium,
    each use_p_in=true,
    p_in={4.5e5 - 1.5e5*time/t_ref,7e5 - 2.5e5*time/t_ref},
    each h=2.7e6,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-100},{-40,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_in2[2](
    redeclare package Medium = Medium,
    each m_flow=4,
    each T=310,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out2[2](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=310,
    each nPorts=1) annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x=cat(1, hx.T_out_1, hx2.T_out_2))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam_in[1].ports[1], hx[1].port_a1);
  connect(hx[1].port_b1, steam_out[1].ports[1]);
  connect(steam_in[2].ports[1], hx[2].port_b1);
  connect(hx[2].port_a1, steam_out[2].ports[1]);
  connect(water_in.ports[1], hx.port_a2);
  connect(hx.port_b2, water_out.ports[1]);
  connect(steam_in2[1].ports[1], hx2[1].port_a2);
  connect(hx2[1].port_b2, steam_out2[1].ports[1]);
  connect(steam_in2[2].ports[1], hx2[2].port_b2);
  connect(hx2[2].port_a2, steam_out2[2].ports[1]);
  connect(water_in2.ports[1], hx2.port_a1);
  connect(hx2.port_b1, water_out2.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the outlet temperature of <code>TRANSFORM.HeatExchangers.EffectivenessNTU_HX</code>: 2 kg/s of wet steam lose 3 bar and leave
wet, at a pressure that falls from 5 to 3 bar.</p>
<p>x[1]: outlet temperature of the steam. x[2]: the same with the steam in reversed flow, leaving at 6 to 4 bar.
x[3], x[4]: the same for 2.5 kg/s of steam on side 2, leaving at 4.5 to 3 bar, and in reversed flow at 7 to 4.5 bar.</p>
<p>Status: validated (reference: saturation temperature at the outlet pressure, IAPWS-IF97 region 4, calculated outside Modelica).</p>
</html>"));
end EffectivenessNTU_HX_PressureLoss;
