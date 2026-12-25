within TRANSFORMTest.Experiments;
model WaterLoop_HHHC "Water loop with horizontal heater, horizontal cooler: 6 steady states"
  extends PartialWaterLoop(
    heater_run={0.62,0},
    hot_runs=[0.41,0; 2.2,2.2; 0.31,0],
    cooler_run={0.8,0},
    cold_runs=[0.305,0; 2.2,-2.2; 0.385,0],
    Qs={55,105,208,257,302,308},
    Tms=273.15 .+ {29.76,30.88,34.7,41.4,39.44,42.1},
    dTs={0.57,1.8,2.08,2.8,2.91,1.87});
  annotation (experiment(StopTime=24000, Interval=100, Tolerance=1e-6));
end WaterLoop_HHHC;
