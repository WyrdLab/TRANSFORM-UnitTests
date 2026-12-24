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

`ConstantTimeDelay` of `Fluid.ClosureRelations.MassTransfer.Models.Lumped` lets the liquid of a vapor region with the mass $m$
leave within the time constant $\tau$: $\dot m = (1 - x)\, m/\tau$.

Through the surface $A$ between the regions, heat flows from the liquid to the vapor (`Alphas`) and mass from the vapor to the liquid,
by gas kinetic theory (`Interface_GasKineticTheory`) or in proportion to the temperature difference (`Interface_MassTransportCoefficient`):

$$\dot Q = \alpha A (T_l - T_v), \qquad \dot m = f A \sqrt{\frac{M}{2 \pi R T_v}}\, \left(p_v - p_{sat}(T_l)\right), \qquad \dot m = \alpha_M A (T_v - T_l)$$

Bubbles of the diameter $d$ leave a boiling liquid region with the mean void fraction $\alpha$ through its surface $A$ at the rate

$$\dot m = v\, c\, \rho_v A, \qquad c = 1.9\, \alpha \ \ (\alpha \le 0.5), \qquad c = 0.9 + 0.1\, \alpha \ \ (\alpha > 0.5)$$

$c$ is the void fraction at the surface, which is higher than the mean (phase separation model of NUREG/CR-4449, p. 30, with a
distribution parameter of 0.9). Both branches give 0.95 at $\alpha = 0.5$. `Evaporation_PhaseSeparation_Hypothesis` and
`PhaseSeparationHypothesis` use it with $v$ of Stokes' law.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.PhaseSeparation_BubblesAndDrops` | both `v_Stokes` functions for a steam bubble of 0.05 mm in saturated water at 1 and 70 bar; both droplet models for 3 m³ of steam at 5 bar whose enthalpy rises from 1.5 to 2 MJ/kg, with two fall heights and two velocities | 4.61 and 10.5 mm/s, and between 0.27 and 2.89 kg/s, as by hand with the steam properties of CoolProp, within 1e-3 |
| `TRANSFORMTest.Fluid.ClosureRelations.PhaseSeparation_BubbleRelease` | the function `BubbleVelocity` for void fractions from 0 to 1, by hand within 1e-6; both bubble models while the enthalpy of the water rises from just below saturation to a void fraction of 0.74 at 70 bar and 0.81 at 20 bar, with bubbles of 0.05 and 0.03 mm | zero below saturation, then up to 0.933 and 0.129 kg/s, as by hand with the steam properties of CoolProp, within 1e-3 and 3e-3; the viscosity of water at 20 bar differs by 2e-3 |
| `TRANSFORMTest.Fluid.ClosureRelations.PhaseInterface_Transfer` | steam at 10 bar and 465 K over water that warms from 420 to 480 K, surface 2.5 m²; droplets from a region of 30 kg between all liquid and dry steam | heat flow from -16875 to 5625 W, mass flow from 48.5 to -68.0 kg/s with $f$ = 0.04, which turns where the water reaches the saturation temperature, and from 0.338 to -0.113 kg/s with the coefficient; droplets from 6 to 0 kg/s; as by hand with the steam properties of CoolProp, within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.PhaseInterface_GivenCoefficients` | `ConstantHeatTransferCoefficient`, `ConstantMassTransportCoefficient` and `GasKineticTheory` of `Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface`: steam at 8 bar and 460 K over water that warms from 430 to 480 K, the surface grows from 1.5 to 3 m² | the equations above by hand, positive into the liquid, within 1e-6 and 1e-4 (heat flow from 6300 to -8400 W, mass flow by gas kinetic theory from 14.9 to -129 kg/s with $f$ = 0.05) |

CoolProp and the medium of the tests both use IAPWS-IF97, so the comparison checks the models, not the steam properties.

Not covered by a test: bubbles outside the range of Stokes' law, among them the default diameter of
1 mm of the bubble models.

## Sources

- Smith, O. L. et al. *A PWR Hybrid Computer Model for Assessing the Safety Implications of Control Systems*. NUREG/CR-4449, ORNL/TM-9868, 1986. https://www.osti.gov/servlets/purl/5832266
