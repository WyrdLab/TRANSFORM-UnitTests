# Radiation in the lumped heat transfer models

The heat transfer models in `TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped` give the heat flow from
the walls to the fluid of one volume. With `use_RadHT = true`, `Alphas`, `Nus` and `Nus_SinglePhase_2Region` add
thermal radiation to the convection.

## Equations

For each surface with area $A$, wall temperature $T_w$ and emissivity $\varepsilon$, and the fluid at $T_f$:

$$Q = CF\, \alpha A (T_w - T_f) + \varepsilon \sigma A (T_w^4 - T_f^4)$$

with the Stefan-Boltzmann constant $\sigma$. The correction factor $CF$ acts on the convection only. The radiation part has one emissivity per surface and no view factor: each
surface exchanges heat with the fluid only, not with the other surfaces. The heat flow at the ports is that of all
`nParallel` components.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.LumpedRadiation` | `Alphas` with the fluid at 600 K and walls from 250 K to 1500 K; three surfaces with different temperatures, areas, emissivities and correction factors; seven parallel components | the radiation of each surface and the total at one port match the equation above within 1e-5 |
| `Fluid.ClosureRelations.HeatTransfer.Models.Examples.Lumped.check_Alphas_FL` | convection and radiation to water and steam at 1 bar | regression-locked |

Not covered by a test: `Nus` and `Nus_SinglePhase_2Region` with radiation; they take it from the same base class.

![Radiation heat flow rate of the three surfaces against the wall temperature, with the reference points](figure.svg)
