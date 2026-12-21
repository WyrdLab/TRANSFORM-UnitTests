# Steady trace substance balances in solids and fission products

The solid parts with trace substances (`HeatAndMassTransfer.DiscritizedModels.HMTransfer_1D/2D/3D`,
`HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass` and `UnitVolume_wTraceMass_withMedia`) and the fission
product balances (`Nuclear.ReactorKinetics.Reactivity.FissionProducts` and
`Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped.Isotopes_sparseMatrix`, through
`PartialIsotopes`) choose their balance with `traceDynamics`. In the walls `traceDynamics` follows
`energyDynamics` by default.

## Equations

For each volume with amount $N$ (moles or atoms) of a substance and net inflow or generation $\dot N$:

| `traceDynamics` | Balance |
| --- | --- |
| `DynamicFreeInitial`, `FixedInitial`, `SteadyStateInitial` | $\frac{dN}{dt} = \dot N$ |
| `SteadyState` | $0 = \dot N$ |

In both cases the scaled amount `nCs_scaled` (`mCs_scaled`) is $N/C_\mathrm{nominal}$ (in the walls with
`use_nCs_scaled = false` and a dynamic balance, it is 0).

In a steady wall the concentration follows Fick's law between the faces. In a steady fission-product
balance, production equals loss for each isotope. For the Te-135 → I-135 → Xe-135 chain at fission rate $F$
and flux $\phi$:

$N_\mathrm{I} = \frac{(\gamma_\mathrm{Te}+\gamma_\mathrm{I}) F}{\lambda_\mathrm{I}}$

$N_\mathrm{Xe} = \frac{(\gamma_\mathrm{Te}+\gamma_\mathrm{I}+\gamma_\mathrm{Xe}) F}{\lambda_\mathrm{Xe} + \sigma_\mathrm{Xe}\phi}$

With `use_noGen`, `Isotopes_sparseMatrix` holds the isotopes of `i_noGen` (by default the fuel) constant: with
a dynamic balance their generation is zero, and with a steady balance their amount is `mCs_start`.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels.SteadyTrace_Balances` | plane walls of 4 volumes in 1-D, 2-D (only `energyDynamics` steady) and 3-D between $C_a$ = 1 → 2 mol/m³ and 0; the two solid volumes fed 0.5 → 1 mol/s and drained through $R$ = 1 s/m³ to 2 mol/m³ | the wall concentrations lie on the straight line $C_a(1 - x/L)$ (port a1 holds volume 1's state, so the volumes are at $x/L$ = 0, 0.375, 0.625, 0.875); the volumes are at $2 + \dot N R$; the scaled amounts of one volume of each class sum to $\sum C V / C_\mathrm{nominal}$; all within 1e-6 at 0, 5 and 10 s |
| `TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_Steady` | `FissionProducts` and `Isotopes_sparseMatrix` (U-235 held by `use_noGen`) with the Te-I-Xe data, power ramped 1 → 0.5 MW | I-135 and Xe-135 equal the steady chain above (Stacey, *Nuclear Reactor Physics*, chapter 6), and the scaled Xe-135 amount of `FissionProducts` is $N_\mathrm{Xe}/C_\mathrm{nominal}$, within a relative 1e-6 at 0, 50 and 100 s |

Not covered by a test: the scaled amount of `Isotopes_sparseMatrix`, which is protected; more than one substance, `use_nCs_scaled = true`, and a steady wall inside
`Fluid.Pipes.GenericPipe_wWall_wTraceMass` or `HeatExchangers.GenericDistributed_HX_withMass`.

![Left: the steady wall concentrations against Fick's law; right: steady Xe-135 against the steady chain](figure.svg)
