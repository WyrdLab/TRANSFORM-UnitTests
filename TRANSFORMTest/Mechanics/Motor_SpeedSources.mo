within TRANSFORMTest.Mechanics;
model Motor_SpeedSources "DC motor with a falling voltage and a load, and shafts turned at a set speed"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.Mechanics.SimpleMotor motor(
    Rm=2,
    Lm=0.05,
    kT=0.6,
    Jm=0.02,
    dm=0.01,
    J(phi(start=0, fixed=true), w(start=0, fixed=true)),
    L(i(start=0, fixed=true)))
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  Modelica.Blocks.Sources.Ramp voltage(
    height=-32,
    duration=t_end,
    offset=24) "Armature voltage"
    annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  Modelica.Mechanics.Rotational.Components.Inertia flywheel(J=0.03) "Load on the motor"
    annotation (Placement(transformation(extent={{0,40},{20,60}})));
  Modelica.Mechanics.Rotational.Sources.ConstantTorque brake(tau_constant=-1.5) "Load on the motor"
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Mechanics.Rotational.Sources.VariableSpeed fixedSpeed(w_fixed=120)
    annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  Modelica.Mechanics.Rotational.Components.Damper friction_1(d=0.4, phi_rel(start=0, fixed=true)) "Load at a constant speed"
    annotation (Placement(transformation(extent={{0,0},{20,20}})));
  TRANSFORM.Mechanics.Rotational.Sources.VariableSpeed variableSpeed(use_port=true)
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  Modelica.Blocks.Sources.RealExpression speed(y=50 - 80*(time/t_end)^2) "Speed of the second shaft"
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  Modelica.Mechanics.Rotational.Components.Inertia rotor(J=0.5, phi(start=0, fixed=true)) "Load at a changing speed"
    annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  Modelica.Mechanics.Rotational.Components.Damper friction_2(d=0.4) "Load at a changing speed"
    annotation (Placement(transformation(extent={{40,-40},{60,-20}})));
  Modelica.Mechanics.Rotational.Components.Fixed housing
    annotation (Placement(transformation(extent={{70,-20},{90,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={motor.n,motor.L.i,motor.flange_b.tau,-fixedSpeed.flange.tau*(1 + time/t_end),-variableSpeed.flange.tau,
        rotor.phi})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(voltage.y, motor.inPort);
  connect(motor.flange_b, flywheel.flange_a);
  connect(flywheel.flange_b, brake.flange);
  connect(fixedSpeed.flange, friction_1.flange_a);
  connect(friction_1.flange_b, housing.flange);
  connect(speed.y, variableSpeed.w_ext);
  connect(variableSpeed.flange, rotor.flange_a);
  connect(rotor.flange_b, friction_2.flange_a);
  connect(friction_2.flange_b, housing.flange);
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Mechanics.SimpleMotor</code> and <code>Rotational.Sources.VariableSpeed</code>.</p>
<p>A motor starts from rest with a flywheel and a constant braking torque while its voltage falls from 24 to -8 V, so that it turns
back in the end. x[1], x[2]: speed in rpm and armature current. x[3]: torque at the shaft end, negative when the motor drives the load.</p>
<p>x[4]: torque that a source with a constant speed gives to a viscous damper, multiplied by a factor that rises from 1 to 2. x[5], x[6]: torque
of a source whose speed goes from 50 to -30 rad/s, into a rotor with a damper, and the angle of the shaft.</p>
<p>Status: validated (reference: the two linear differential equations of the motor, solved outside Modelica; torque balance by hand).</p>
</html>"));
end Motor_SpeedSources;
