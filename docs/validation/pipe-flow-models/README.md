# Pipe flow models: friction and static head between volumes

The flow models of `TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D` give the
pressure difference between two neighbouring volumes $i$ and $i+1$ of a pipe (`Fluid.Pipes`) as
friction plus static head:

$$p_i - p_{i+1} = \Delta p_{fric}(\dot m_i;\ \rho,\ \mu) + g\,\Delta z_i\,\rho$$

with $\Delta z_i$ the rise in height from volume $i$ to $i+1$ (`dheights`) and $\Delta p_{fric}$ the
model's friction correlation over the two half volumes. This page covers which density $\rho$ and
viscosity $\mu$ enter, set by the parameter `useUpstreamScheme` (Advanced tab) of
`SinglePhase_Developed_2Region_NumStable` (the pipes' default), `SinglePhase_ReynoldsRelation_NumStable`,
`SinglePhase_Turbulent_MSL`, `TwoPhase_Developed_2Region_NumStable` and
`TwoPhase_Developed_2Region_NumStable_alternate`.

## Upstream properties (`useUpstreamScheme = true`, the default)

Friction and static head use the density and viscosity of the volume the fluid comes from. Because
these switch when the flow reverses, the pressure difference jumps at zero flow by
$g\,\Delta z_i\,(\rho_i - \rho_{i+1})$ when the two volumes differ. The `_staticHead` functions of
the correlations join the two directions smoothly over a small flow band near zero.

## Mean properties (`useUpstreamScheme = false`)

Friction and static head use the mean of the two volumes, whatever the flow direction:

$$\bar\rho_i = \tfrac12(\rho_i + \rho_{i+1}), \qquad \bar\mu_i = \tfrac12(\mu_i + \mu_{i+1})$$

$$p_i - p_{i+1} = \Delta p_{fric}(\dot m_i;\ \bar\rho_i,\ \bar\mu_i) + g\,\Delta z_i\,\bar\rho_i$$

The pressure difference is then a smooth function of the flow through zero, with no switch and no
band; use it for natural circulation and for low or reversing flow with a static head. In the two-phase
models the mean also applies to the saturated liquid and vapour densities and viscosities and, in
`TwoPhase_Developed_2Region_NumStable_alternate`, to the quality passed to the two-phase multiplier.
The simplified branch of the start-up homotopy is the same in both settings. `allowFlowReversal` does
not change the choice.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORM.Fluid.Examples.NaturalCirculation` | a closed water loop (riser and downcomer of 10 volumes, mean properties, expansion tank) heated in the riser, then left to stagnate, then heated in the downcomer so the flow reverses, then left to stagnate again. Tracks the riser bottom pressure, the downcomer bottom temperature, the tank level and the loop flow | the loop flow passes through zero three times without a solver stop, in Dymola and OpenModelica, which agree (figure) |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_NaturalCirculation` | the same loop with 40 volumes per pipe and the mean-property setting given in the test itself. Tracks the loop flow, the riser top and downcomer bottom temperatures and the riser bottom pressure | runs to 1000 s through both stagnations and the reversal; loop flow 0.0230 kg/s with the riser heated (300 s), -0.0226 kg/s with the downcomer heated (700 s); Dymola and OpenModelica agree within a normalised RMS difference of 1.6e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.UpstreamScheme_TwoPhaseForced` | `TwoPhase_Developed_2Region_NumStable` with mean properties in two heated vertical pipes (2 m, 1 cm, 10 and 20 volumes), water at 70 bar entering 19 K subcooled; the heat ramps to 15 kW, so the upper part boils, then the flow falls from 0.05 to 0.02 kg/s. Tracks the inlet pressure and outlet density of each pipe | pressure drop over the pipe 15.2 kPa subcooled (100 s), 5.9 kPa at the end; outlet density falls from 775 to 208 kg/m³ with boiling and to 79 kg/m³ at the low flow; the 10- and 20-volume pipes differ by at most 0.34 kPa and 1.0 kg/m³; Dymola and OpenModelica agree within 8e-5 |

All three are regression-locked: no outside reference. Not covered by a test: the mean-property
setting of `SinglePhase_ReynoldsRelation_NumStable`, `SinglePhase_Turbulent_MSL` and
`TwoPhase_Developed_2Region_NumStable_alternate`, the momentum balance with dynamic momentum
(`from_dp = false`), reversing two-phase flow.

![Loop mass flow of NaturalCirculation with mean properties, Dymola and OpenModelica](figure.svg)
