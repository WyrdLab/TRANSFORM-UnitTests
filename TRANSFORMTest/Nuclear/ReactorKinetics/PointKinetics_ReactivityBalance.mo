within TRANSFORMTest.Nuclear.ReactorKinetics;
model PointKinetics_ReactivityBalance "Power at which a reactor settles without shutdown, against the balance with integral coefficients A, B and C"
  extends TRANSFORM.Icons.Example;
  parameter Real alphas[3](each unit="1/K")={-6e-6,3e-6,-9e-6} "Feedback of fuel, coolant and inlet";
  parameter SI.TemperatureDifference dT_f=150 "Fuel above coolant at nominal power";
  parameter SI.TemperatureDifference dT_c=150 "Rise of the coolant at nominal power and flow";
  parameter SI.Temperature T_in=628 "Inlet temperature at the start";
  constant Integer n=3 "Loss of flow, warmer inlet, added reactivity";
  parameter Real m_end[n]={0.4,1,1} "Flow over nominal flow at the end";
  parameter SI.TemperatureDifference dT_in[n]={0,30,0} "Rise of the inlet temperature";
  parameter Real rho[n]={0,0,0.0008} "Added reactivity";
  Real s=if time < 10 then 0 else 1 - exp(-(time - 10)/20) "Progress of the change";
  Real m[n]=1 .+ (m_end .- 1)*s "Flow over nominal flow";
  SI.Temperature T_i[n]=T_in .+ dT_in*s;
  SI.Temperature T_f[n](each start=T_in + dT_c/2 + dT_f, each fixed=true) "Fuel";
  SI.Temperature T_c[n](each start=T_in + dT_c/2, each fixed=true) "Coolant";
  TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased kinetics[n](
    each Q_nominal=1e8,
    rho_input=rho*s,
    each nFeedback=3,
    each alphas_feedback=alphas,
    vals_feedback={{T_f[i],T_c[i],T_i[i]} for i in 1:n},
    each vals_feedback_reference={T_in + dT_c/2 + dT_f,T_in + dT_c/2,T_in},
    each energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  Real P[n]=kinetics.Q_fission ./ kinetics.Q_nominal "Power over nominal power";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=n, x=P)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:n loop
    5*der(T_f[i]) = P[i]*dT_f - (T_f[i] - T_c[i]);
    der(T_c[i]) = (T_f[i] - T_c[i])*dT_c/2/dT_f - m[i]*(T_c[i] - T_i[i]);
  end for;
  annotation (experiment(StopTime=3000, Interval=5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the feedbacks of <code>PointKinetics_L1_powerBased</code>: a small core with one fuel and one coolant temperature and three feedbacks. After a change that no rod
answers, the power P, the flow m and the inlet temperature settle where</p>
<p><code>0 = A*(P - 1) + B*(P/m - 1) + C*dT_in + rho</code>, with <code>A = alpha_f*dT_f</code>, <code>B = (alpha_f + alpha_c)*dT_c/2</code> and <code>C = alpha_f + alpha_c + alpha_in</code>.</p>
<p>x: power over nominal power after the flow falls to 40 %, after the inlet warms by 30 K, and after reactivity is added.</p>
<p>Status: validated at the end (reference: the balance above, solved by hand).</p>
</html>"));
end PointKinetics_ReactivityBalance;
