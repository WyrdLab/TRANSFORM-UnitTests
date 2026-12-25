within TRANSFORMTest.Experiments;
model WaterLoop_HHVC "Water loop with horizontal heater, vertical cooler: 6 steady states"
  extends PartialWaterLoop(
    heater_run={0.62,0},
    hot_runs=[0.41,0; 2.2,2.2; 1.415,0; 0.22,-0.22],
    cooler_run={0.8,-0.8},
    cold_runs=[1.18,-1.18; 0.385,0],
    Qs={105,215,295,414,537,585},
    Tms=273.15 .+ {29.75,34.71,40.81,46.14,49.1,54.81},
    dTs={1.44,1.9,2.41,2.78,3.05,2.88});
  annotation (experiment(StopTime=24000, Interval=100, Tolerance=1e-6));
end WaterLoop_HHVC;
