within TRANSFORMTest.Nuclear.ReactorKinetics;
model DecayHeat_LumpedGroups "Decay heat of the lumped fission products after long operation and after a fission pulse"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q0=3e7 "Fission power before the shutdown";
  parameter SI.Energy w_f=200e6*1.6022e-19 "Energy per fission";
  parameter Real F0(unit="1/s")=Q0/w_f "Fissions per second before the shutdown";
  parameter Real N0=1e20 "Fissions of the pulse";
  constant SI.Energy MeV=1.602176634e-13;
  // Decay power in MeV/s per fission after a pulse: sum(a*exp(-l*t)); after long operation at one fission per second: sum(a/l*exp(-l*t))
  // Parameters of ANSI/ANS-5.1-1979 for thermal fission, from Los Alamos report LA-7452-MS, Tables XI and XII
  constant Real aU[23]={6.5057e-1,5.1264e-1,2.4384e-1,1.3850e-1,5.5440e-2,2.2225e-2,3.3088e-3,9.3015e-4,8.0943e-4,1.9567e-4,3.2535e-5,7.5595e-6,
      2.5232e-6,4.9948e-7,1.8531e-7,2.6608e-8,2.2398e-9,8.1641e-12,8.7797e-11,2.5131e-14,3.2176e-16,4.5038e-17,7.4791e-17};
  constant Real lU[23](each unit="1/s")={2.2138e1,5.1587e-1,1.9594e-1,1.0314e-1,3.3656e-2,1.1681e-2,3.5870e-3,1.3930e-3,6.2630e-4,1.8906e-4,5.4988e-5,2.0958e-5,
      1.0010e-5,2.5438e-6,6.6361e-7,1.2290e-7,2.7213e-8,4.3714e-9,7.5780e-10,2.4786e-10,2.2384e-13,2.4600e-14,1.5699e-14};
  constant Real aP[23]={2.083e-1,3.853e-1,2.213e-1,9.460e-2,3.531e-2,2.292e-2,3.946e-3,1.317e-3,7.052e-4,1.432e-4,1.765e-5,7.347e-6,
      1.747e-6,5.481e-7,1.671e-7,2.112e-8,2.996e-9,5.107e-11,5.730e-11,4.138e-14,1.088e-15,2.454e-17,7.557e-17};
  constant Real lP[23](each unit="1/s")={1.002e1,6.433e-1,2.186e-1,1.004e-1,3.728e-2,1.435e-2,4.549e-3,1.328e-3,5.356e-4,1.730e-4,4.881e-5,2.006e-5,
      8.319e-6,2.358e-6,6.450e-7,1.278e-7,2.466e-8,9.378e-9,7.450e-10,2.426e-10,2.210e-13,2.640e-14,1.380e-14};
  model Fuel "Fuel volume after the end of the fissions, without absorption"
    extends RK.Reactivity.FissionProducts_withDecayHeat(
      redeclare record Data = RK.Data.FissionProducts.fissionProducts_cut6_U235_Pu239,
      sigmasA_start=fill(0, 25),
      traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  end Fuel;
  Fuel longU(Q_fission=0, Q_fission_start=Q0, w_f_start=w_f, fissionSources_start={1,0}, fissionTypes_start={{1,0},{1,0}}) "U-235, thermal, long operation";
  Fuel longP(Q_fission=0, Q_fission_start=Q0, w_f_start=w_f, fissionSources_start={0,1}, fissionTypes_start={{1,0},{1,0}}) "Pu-239, thermal, long operation";
  Fuel longFast(Q_fission=0, Q_fission_start=Q0, w_f_start=w_f, fissionSources_start={0.3,0.7}, fissionTypes_start={{0,1},{0,1}})
    "30 % U-235 and 70 % Pu-239, fast, long operation";
  Fuel pulseU(Q_fission=0, mCs_start=N0*pulseU.data.fissionYields[:, 1, 1]) "U-235, thermal, pulse";
  Fuel pulseP(Q_fission=0, mCs_start=N0*pulseP.data.fissionYields[:, 2, 1]) "Pu-239, thermal, pulse";
  Real P_long[2]={(longU.Qs_near + longU.Qs_far)/(F0*MeV),(longP.Qs_near + longP.Qs_far)/(F0*MeV)} "U-235 and Pu-239, MeV per fission";
  Real P_near=longU.Qs_near/(F0*MeV) "Near part of U-235, MeV per fission";
  Real P_fast=(longFast.Qs_near + longFast.Qs_far)/(F0*MeV) "MeV per fission";
  Real P_pulse[2]={(pulseU.Qs_near + pulseU.Qs_far)/(N0*MeV),(pulseP.Qs_near + pulseP.Qs_far)/(N0*MeV)} "U-235 and Pu-239, MeV/s per fission";
  Real deviation[4]={P_long[1]/sum(aU ./ lU .* exp(-lU*time)),P_long[2]/sum(aP ./ lP .* exp(-lP*time)),P_pulse[1]/sum(aU .* exp(-lU*time)),
      P_pulse[2]/sum(aP .* exp(-lP*time))} - ones(4) "Relative deviation from the standard";
  constant SI.Time t_check[4]={1,10,100,1000} "Times after the end of the fissions, too short for the output interval";
  discrete Real worst(start=0, fixed=true) "Largest deviation at the times t_check so far";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={P_long[1],P_long[2],P_near,P_fast,P_pulse[1]*time,P_pulse[2]*time,worst,
        sum(pulseU.mCs)/N0,sum(pulseP.mCs)/N0})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  when {time >= t_check[1],time >= t_check[2],time >= t_check[3],time >= t_check[4]} then
    worst = max(pre(worst), max(abs(deviation)));
  end when;
  annotation (experiment(StopTime=1e6, Interval=1e4, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the decay heat and the number of atoms in <code>fissionProducts_cut6_U235_Pu239</code>, with
<code>FissionProducts_withDecayHeat</code>. The fissions end at time 0: long operation at 30 MW, or one short pulse. The published standard
ANSI/ANS-5.1-1979 gives the decay heat without absorption of neutrons as a sum of 23 exponentials.</p>
<p>x[1], x[2]: decay power of U-235 and Pu-239 after long operation with thermal fission, in MeV per fission. x[3]: near part (electrons) for U-235. x[4]: decay
power of 30 % U-235 and 70 % Pu-239 with fast fission. x[5], x[6]: decay power after a pulse of thermal fissions of U-235 and Pu-239, times the
time, in MeV per fission. x[7]: largest relative deviation of the four thermal cases from the standard 1, 10, 100 and 1000 s after the end of the fissions.
x[8], x[9]: atoms per fission after the pulse in U-235 and Pu-239: the two halves of the nucleus and the tritium, at all times.</p>
<p>Status: validated (reference: ANSI/ANS-5.1-1979 for thermal fission, 8 %, at time 0 1 %; ENDF/B-VIII.0 for the share of the electrons and the ratio of fast to
thermal fission; atoms by hand).</p>
</html>"));
end DecayHeat_LumpedGroups;
