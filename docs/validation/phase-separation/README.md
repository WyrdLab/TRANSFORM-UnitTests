# Phase separation: bubbles and droplets

Mass transfer between the liquid and the vapor region of a volume, by bubbles that rise out of the liquid
and droplets that fall out of the vapor. `v_Stokes` and the two droplet models exist twice, in
`Fluid.ClosureRelations.MassTransfer` and in `Fluid.Volumes.ClosureModels.MassTransfer`, with the same equations.

## Equations

Rise velocity of a bubble of diameter $d$ in its liquid, where buoyancy and drag balance (Stokes' law):

$$v = \frac{g\, d^2 (\rho_l - \rho_v)}{18\, \mu_l}$$

It holds for creeping flow, $\rho_l v d/\mu_l < 1$. A larger bubble rises more slowly than the law gives; the bubble of
the test at 70 bar, with 4.3, is a check of the equation only.

Droplets, spread evenly in the volume $V$, fall at the velocity $v_{drop}$ through the height $L$. With the
quality $x$ and the density $\rho$ of the mixture, the liquid leaves at the rate

$$\dot m = (1 - x)\, \rho\, V \frac{v_{drop}}{L}$$

that is velocity times area times liquid fraction times density (NUREG/CR-4449, p. 28).

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.PhaseSeparation_BubblesAndDrops` | both `v_Stokes` functions for a steam bubble of 0.05 mm in saturated water at 1 and 70 bar; both droplet models for 3 m³ of steam at 5 bar whose enthalpy rises from 1.5 to 2 MJ/kg, with two fall heights and two velocities | 4.61 and 10.5 mm/s, and between 0.27 and 2.89 kg/s, as by hand with the steam properties of CoolProp, within 1e-3 |

Not covered by a test: bubbles outside the range of Stokes' law, among them the default diameter of
1 mm of the bubble models, and the bubble models' own rate.
