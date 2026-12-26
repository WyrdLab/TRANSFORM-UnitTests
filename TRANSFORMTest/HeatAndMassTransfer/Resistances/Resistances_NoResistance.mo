within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model Resistances_NoResistance "Heat and mass resistances of 0 in a row with others, from the start and reached during the run"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions;
  package Res = TRANSFORM.HeatAndMassTransfer.Resistances;
  parameter SI.Time t_0=50 "Time at which the contact becomes perfect";
  // Heat: a perfect joint, a contact that becomes perfect, a layer without thickness, and convection
  BC.Heat.Temperature hot(use_port=true, T_ext=420 + 0.1*time);
  Res.Heat.Specified_Resistance joint(R_val=0);
  Res.Heat.Contact contact(surfaceArea=0.2, Rc_pp=0.04*max(0, 1 - time/t_0));
  Res.Heat.Cylinder layer(L=0.3, lambda=2, r_in=0.1 + 0.2, r_out=0.3) "No thickness, r_in larger than r_out by the rounding of 0.1 + 0.2";
  Res.Heat.Convection film(surfaceArea=0.5, alpha=12);
  BC.Heat.Temperature cold(use_port=true, T_ext=310 - 0.2*time);
  // Two substances: no resistance for the first, then none for the second
  BC.Mass.Concentration high(nC=2, use_port=true, C_ext={5 + 0.03*time,2 - 0.01*time});
  Res.Mass.Specified_Resistance joint_m(nC=2, R_val={0,3});
  Res.Mass.Specified_Resistance rest_m(nC=2, R_val={1.5,0});
  BC.Mass.Concentration low(nC=2, C={1,7});
  // Layers whose outer radius goes from 5e-7 below the inner one to 5e-7 above it
  import Modelica.Constants.pi;
  Real x_r=1 + 1e-6*(time/(2*t_0) - 0.5) "Outer over inner radius";
  Res.Heat.Cylinder tube_h(L=0.4, lambda=3, r_in=0.7, r_out=0.7*x_r);
  Res.Heat.Sphere ball_h(lambda=5, r_in=0.6, r_out=0.6*x_r);
  Res.Mass.Cylinder tube_m(nC=2, L=0.3, D_ab={1e-9,4e-9}, r_in=0.8, r_out=0.8*x_r);
  Res.Mass.Sphere ball_m(nC=2, D_ab={2e-9,5e-9}, r_in=0.9, r_out=0.9*x_r);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={film.port_a.Q_flow,joint.port_b.T,film.port_a.T,rest_m.port_a.n_flow[1],joint_m.port_b.C[1],
        rest_m.port_a.n_flow[2],2e6*pi*(tube_h.L*tube_h.lambda*tube_h.R + 4*ball_h.r_in*ball_h.lambda*ball_h.R),2e6*pi*(tube_m.L*tube_m.D_ab[2]*tube_m.R[2] + 4*ball_m.r_in*ball_m.D_ab[2]*ball_m.R[2])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hot.port, joint.port_a);
  connect(joint.port_b, contact.port_a);
  connect(contact.port_b, layer.port_a);
  connect(layer.port_b, film.port_a);
  connect(film.port_b, cold.port);
  connect(hot.port, tube_h.port_a);
  connect(hot.port, ball_h.port_a);
  connect(high.port, tube_m.port_a);
  connect(high.port, ball_m.port_a);
  connect(high.port, joint_m.port_a);
  connect(joint_m.port_b, rest_m.port_a);
  connect(rest_m.port_b, low.port);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for resistances of 0 in <code>HeatAndMassTransfer.Resistances</code>: a temperature or concentration passes through unchanged and
the other resistances in the row set the flow.</p>
<p>x[1]: heat flow rate through a perfect joint, a contact whose resistance falls from 0.2 K/W to 0 at 50 s, a cylindrical layer without thickness, and convection of 1/6 K/W, from a wall that warms up from 420 K to a fluid that
cools from 310 K. x[2], x[3]: temperatures before and after the contact. x[4], x[5]: molar flow rate and concentration behind the joint of a
substance without resistance there. x[6]: molar flow rate of another one with a resistance there and none behind it.
x[7], x[8]: resistances to heat and to substance of a cylindrical and a spherical layer without dimensions, times 1e6. The outer radius rises from just below the inner one, where they are 0, to just above it.</p>
<p>Status: validated (reference: resistances in a row, by hand).</p>
</html>"));
end Resistances_NoResistance;
