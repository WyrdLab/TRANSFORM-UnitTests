within TRANSFORMTest.Experiments;
model WaterLoop_VHHC "Water loop with vertical heater, horizontal cooler: 19 steady states"
  extends PartialWaterLoop(
    heater_run={0.73,0.73},
    hot_runs=[1.12,1.12; 0.31,0],
    cooler_run={0.8,0},
    cold_runs=[0.305,0; 2.2,-2.2; 1.415,0; 0.35,0.35],
    Qs={100,150,198,250,308,350,428,453,506,572,595,639,710,730,802,847,900,952,1010},
    Tms=273.15 .+ {28.1,38.29,32.36,44.39,40.53,46.205,45.5,49.73,47.9,52.62,51.56,55.35,56.6,59.1,58.35,61.49,61.36,63.48,64.6},
    dTs={1.67,2.02,1.32,2.7,3.3,3.08,4.1,3.12,3.98,3.72,3.87,3.86,3.9,3.54,4.7,4.61,4.75,4.39,4.59});
  annotation (experiment(StopTime=76000, Interval=100, Tolerance=1e-6));
end WaterLoop_VHHC;
