within TRANSFORMTest.Media.Fluids;
model HeliumXenon_Conductivity "Thermal conductivity of helium-xenon mixtures and of the pure gases, viscosity of a mixture"
  extends TRANSFORM.Icons.Example;
  package Gas20 = TRANSFORM.Media.IdealGases.MixtureGases.HeXe (reference_X={0.1731067,0.8268933}) "20.183 g/mol";
  package Gas40 = TRANSFORM.Media.IdealGases.MixtureGases.HeXe (reference_X={0.07192192,0.92807808}) "39.94 g/mol";
  package Gas84 = TRANSFORM.Media.IdealGases.MixtureGases.HeXe (reference_X={0.017821,0.982179}) "83.8 g/mol";
  package Gas = TRANSFORM.Media.IdealGases.MixtureGases.HeXe (fixedX=false);
  parameter SI.Pressure p=2e5 "Pressure";
  SI.Temperature T=400 + 800*time "Temperature of the mixtures";
  SI.Temperature T_pure=300 + 200*time "Temperature of the pure gases";
  SI.ThermalConductivity lambda_20=Gas20.thermalConductivity(Gas20.setState_pTX(p, T, Gas20.reference_X));
  SI.ThermalConductivity lambda_40=Gas40.thermalConductivity(Gas40.setState_pTX(p, T, Gas40.reference_X));
  SI.ThermalConductivity lambda_84=Gas84.thermalConductivity(Gas84.setState_pTX(p, T, Gas84.reference_X));
  SI.ThermalConductivity lambda_He=Gas.thermalConductivity(Gas.setState_pTX(p, T_pure, {1,0}));
  SI.ThermalConductivity lambda_Xe=Gas.thermalConductivity(Gas.setState_pTX(p, T_pure, {0,1}));
  SI.DynamicViscosity eta_40=Gas40.dynamicViscosity(Gas40.setState_pTX(p, T, Gas40.reference_X));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={lambda_20,lambda_40,lambda_84,lambda_He,lambda_Xe,TRANSFORM.Media.IdealGases.Common.FluidData.Xe.criticalPressure,
        eta_40})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the thermal conductivity of <code>TRANSFORM.Media.IdealGases.MixtureGases.HeXe</code> at 2 bar.</p>
<p>x[1] to x[3]: mixtures of 20.183, 39.94 and 83.8 g/mol from 400 to 1200 K. x[4], x[5]: pure helium and pure xenon from 300 to 500 K. x[6]:
critical pressure of xenon. x[7]: viscosity of the mixture of 39.94 g/mol.</p>
<p>Status: validated (reference: Tables 4 to 6 of NASA/CR-2006-214394 for the mixtures, CoolProp for the pure gases and the critical pressure,
first-order kinetic theory by hand for the viscosity).</p>
</html>"));
end HeliumXenon_Conductivity;
