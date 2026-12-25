within TRANSFORMTest.Experiments;
model WaterLoop_VHVC "Water loop with vertical heater, vertical cooler: 18 steady states"
  extends PartialWaterLoop(
    heater_run={0.73,0.73},
    hot_runs=[1.12,1.12; 1.415,0; 0.22,-0.22],
    cooler_run={0.8,-0.8},
    cold_runs=[1.18,-1.18; 1.415,0; 0.35,0.35],
    Qs={105,150,206,255,305,345,405,448,512,552,605,640,740,805,845,922,925,1015},
    Tms=273.15 .+ {29.4,40.43,34.35,44.82,38.82,49.21,43.54,53.32,47.77,57.18,53.73,60.23,63.13,62.4,66.87,65.84,69.03,72.38},
    dTs={2,1.75,3.5,2.74,4,4.37,4.16,4.75,5.065,4.953,4.25,4.64,5.47,5.22,5.49,6.23,5.68,6.47});
  annotation (experiment(StopTime=72000, Interval=100, Tolerance=1e-6));
end WaterLoop_VHVC;
