# Validation pages

One page per part of TRANSFORM: what it computes, the equations it uses, and the tests that check it,
with figures. A page describes the current method only; how a method changed, and why, is in the
library's CHANGELOG and pull requests.

Each page cites the tests that check it by name. When the code changes, those tests show whether the
page still holds.

| Page | Library classes | Tests |
| --- | --- | --- |
| [Boiler drum trace substances](boiler-drum-trace/README.md) | mass and trace substances between the regions of `Fluid.Volumes.BoilerDrum` | `TRANSFORMTest.Fluid.Volumes.BoilerDrum_TraceCondensation` |
| [Check valve and stop valve](check-stop-valves/README.md) | `Fluid.Valves.CheckValve`, `Fluid.Valves.StopValve` | `TRANSFORMTest.Fluid.Valves.CheckStopValve_Reversal` |
| [Compressor energy balance](compressor-energy-balance/README.md) | `Fluid.Machines.BaseClasses.PartialCompressor` | `TRANSFORMTest.Fluid.Machines.Compressor_EnergyBalance` |
| [Face areas of the sphere and cylinder geometries](geometry-face-areas/README.md) | `HeatAndMassTransfer.ClosureRelations.Geometry.Models` (spheres, cylinders) | `TRANSFORMTest.HeatAndMassTransfer.Geometry.*` |
| [Four-quadrant pump (Pump_FourQuadrant)](pump-four-quadrant/README.md) | `Fluid.Machines.Pump_FourQuadrant`, `BaseClasses.PumpCharacteristics.FourQuadrant` | `TRANSFORMTest.Fluid.Machines.Pump_FourQuadrant_*`, `Fluid.Machines.Examples.Pump_FourQuadrant_Trip` |
| [Gravity (SystemTF)](gravity/README.md) | `Fluid.SystemTF` and the pipes, volumes, tanks and fittings that take their gravity from it | `TRANSFORMTest.Fluid.Gravity.*` |
| [Homologous pump curves (TurboPump)](turbopump-homologous/README.md) | `Fluid.Machines.TurboPump`, `TurboPump_homologouscurves`, `PumpCharacteristics.HomologousSets`, `NondimensionalCurves` | `TRANSFORMTest.Fluid.Machines.TurboPump_*`, `Fluid.Machines.Examples.PumpTests.*Homologous` |
| [Minor losses and buoyancy of the fittings](fitting-losses/README.md) | `Fluid.FittingsAndResistances.PipeLoss`, `Entrance`, `Exit`, `Buoyancy_withFriction`, `Buoyancy_specifyFriction` | `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_MinorLoss`, `TRANSFORMTest.Fluid.FittingsAndResistances.Buoyancy_Reversal` |
| [Nominal loss](nominal-loss/README.md) | `Fluid.FittingsAndResistances.NominalLoss` | `TRANSFORMTest.Fluid.FittingsAndResistances.NominalLoss_Reversal` |
| [Parallel components (nParallel)](parallel-components/README.md) | `nParallel` of `Fluid.Pipes.GenericPipe_MultiTransferSurface`, `GenericPipe_withWallAndInsulation`, `GenericPipe_withWallx2`, `HeatAndMassTransfer.DiscritizedModels.Conduction_*`, `HMTransfer_*`, `HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass_withMedia`, and the generation models they use | `TRANSFORMTest.HeatAndMassTransfer.nParallel_Generation`, `TRANSFORMTest.Fluid.Pipes.nParallel_SourcesAndWalls` |
| [PID controllers (LimPID)](pid-controllers/README.md) | `Controls.LimPID`, `LimPIDold`, `LimPID_Hysteresis`, `LimPID_HysteresisTimer` | `TRANSFORMTest.Controls.LimPID_DerivativeOfMeasurement`, `Controls.Examples.LimPID_Test`, `LimPID_withReset_Test` |
| [Pressurizer spray](pressurizer-spray/README.md) | the spray port of `Fluid.Volumes.Pressurizer` and `Pressurizer_withWall` | `TRANSFORMTest.Fluid.Volumes.Pressurizer_Spray` |
| [Pipe energy balance: pressure work and dissipation](pipe-energy-work/README.md) | `Wb_flows` of `Fluid.Pipes.GenericPipe_MultiTransferSurface` and `GenericPipe` | `TRANSFORMTest.Fluid.Pipes.MinorLoss_Heat` |
| [Pipe flow models: friction and static head between volumes](pipe-flow-models/README.md) | `Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D`: `SinglePhase_Developed_2Region_NumStable`, `SinglePhase_ReynoldsRelation_NumStable`, `SinglePhase_Turbulent_MSL`, `TwoPhase_Developed_2Region_NumStable`, `TwoPhase_Developed_2Region_NumStable_alternate` (`useUpstreamScheme`) | `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_NaturalCirculation`, `UpstreamScheme_TwoPhaseForced`, `Fluid.Examples.NaturalCirculation` |
| [Pump energy balance at zero flow and zero speed](pump-energy-balance/README.md) | `Fluid.Machines.TurboPump`, `TurboPump_homologouscurves`, `Pump_Controlled`, `Pump_Mechanical`, `BaseClasses.PartialPump_Simple`, `Pump`, `Pump_wShaft`, `BaseClasses.PartialPump` | `TRANSFORMTest.Fluid.Machines.TurboPump_Trip*`, `TurboPump_LockedRotor`, `Pump_DeadHead`, `Pump_Controlled_ZeroFlow`, `Pump_Controlled_NoNominal`, `Pump_Controlled_Storage`, `Pump_ZeroFlow`, `Pump_wShaft_Trip`, `Pump_SpeedToZero` |
| [Pump options: heat port, trace-substance port, extra fluid ports, stored composition](pump-options/README.md) | `Fluid.Machines.TurboPump`, `TurboPump_homologouscurves`, `Pump_Controlled`, `Pump_Mechanical`, `Pump_FourQuadrant`, `BaseClasses.PartialPump_Simple` | `TRANSFORMTest.Fluid.Machines.Pump_Options_*` |
| [Check valve of the spline pump flow curves](pump-flow-curve-check-valve/README.md) | `Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve`, `PerformanceCurve_table` | `TRANSFORMTest.Fluid.Machines.Pump_Controlled_CheckValve` |
| [Pump power curves](pump-power-curves/README.md) | `Power.PerformanceCurve` of `Fluid.ClosureRelations.PumpCharacteristics.Models` and `Fluid.Machines.BaseClasses.PumpCharacteristics`, `Power.PartialPowerChar` of both, `BaseClasses.PartialPump` | `TRANSFORMTest.Fluid.Machines.PumpCurve_Options`, `Pump_PowerCurveOptions`, `Pump_SpeedAffinity`, `Pump_DiameterAffinity` |
| [Quadratic curves and pump efficiency curves](pump-efficiency-curves/README.md) | `Math.quadraticCurve`, the `QuadraticCurve` and `QuadraticCurve_table` efficiency characteristics of `Fluid.ClosureRelations.PumpCharacteristics.Models` and `Fluid.Machines.BaseClasses.PumpCharacteristics`/`TurbineCharacteristics`, `BaseClasses.PartialPump`, `PartialPump_nom`, `Fluid.ClosureRelations.PumpCharacteristics.Models.Power.power_quadraticCurve` | `TRANSFORMTest.Fluid.Machines.QuadraticCurve_Ends`, `PumpEfficiency_CurveEnds`, `PumpPower_QuadraticEnds`, `PumpCurve_Options` |
| [Trace substances in volumes, pipes, tanks and pumps](trace-substances/README.md) | `Fluid.Volumes`, `Fluid.Pipes.GenericPipe*`, `Fluid.Machines.Pump`, `BaseClasses.PartialPump_Simple`, `Fluid.FittingsAndResistances.TeeJunctionVolume*`: the trace balance and its accuracy | `TRANSFORMTest.Fluid.TraceSubstances.*` |
| [Turbine energy balance (PartialTurbine)](turbine-energy-balance/README.md) | `Fluid.Machines.BaseClasses.PartialTurbine`, `Turbine_SinglePhase_Stodola` | `TRANSFORMTest.Fluid.Machines.Turbine_MechanicalEfficiency`, `StodolaTurbines_Nominal` |
| [Reynolds relation friction](reynolds-relation/README.md) | `Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation`, `Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable` | `TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_RoundTrip`, `ReynoldsRelation_Pipe` |

Interactive figures are plain HTML files beside each page (`index.html`): open one in a browser from a
local checkout. GitHub shows their source, not the figure.
