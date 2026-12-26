# Thermal and diffusion resistances

The models of `HeatAndMassTransfer.Resistances.Heat` and `Resistances.Mass` join two ports by a resistance. They store
nothing.

## Equations

For heat, and for each substance $k$:

$$\dot Q\, R = T_a - T_b, \qquad \dot n_k\, R_k = C_{a,k} - C_{b,k}$$

In this form a resistance of 0 is allowed: both sides then have the same temperature or concentration, and the other
resistances in the row set the flow. Two fixed temperatures with nothing but a resistance of 0 between them have no
solution, and two bodies that both start at a given temperature or concentration cannot start with it: the model
does not translate or stops at the start. Give a small resistance there, or a start value to one of the two bodies only.

| Model | $1/R$ for heat |
| --- | --- |
| `Convection`, `Fin` | $\alpha A$, $\eta \alpha A$ |
| `Radiation` | $\sigma \epsilon A (T_a^2 + T_b^2)(T_a + T_b)$, or $4 \sigma \epsilon A \bar T^3$ with `useExact = false` |
| `Plane` | $\lambda A/L$ |
| `Cylinder`, hollow and solid | $2 \pi L \lambda/\ln(r_2/r_1)$, $4 \pi L \lambda$ |
| `Sphere`, hollow and solid | $4 \pi \lambda/(1/r_1 - 1/r_2)$, $8 \pi \lambda r_2$ |
| `SemiInfinitePlane` | $\lambda A/\sqrt{\pi a t}$ |

`Resistances.Mass` has $D_k$ in place of $\lambda$ and $\alpha_{M,k}$ in place of $\alpha$. The solid cylinder and sphere join the
center to the surface for a source that is the same everywhere inside.

A coefficient, conductivity, emissivity or area of 0 passes nothing. The product with it is held above $2 \cdot 10^{-16}$ for heat and
above $5 \cdot 10^{-32}$ for substances, whose diffusion coefficients in solids go down to about $10^{-20}$ m²/s.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.Resistances`.

| Test | What it checks | Result |
| --- | --- | --- |
| `Resistances_NoResistance` | a joint of 0 K/W, a contact whose resistance falls to 0 during the run, a cylindrical layer without thickness and convection in a row; two substances, each with 0 in one of two resistances | the resistances in a row by hand within 1e-6 |
| `Resistances_NoTransfer` | bodies of 100 J/K that cool through each of the seven heat resistances while its coefficient falls to 0, and two mass resistances whose second coefficient falls to 0 | exponential solutions, and for the radiation the integral of $1/(T^4 - T_b^4)$, calculated outside Modelica, within 1e-5; nothing changes once the coefficient is 0 |
| `Resistances_SolidAndZeroArea` | solid spheres and cylinders, and a fin without area | compared with its baseline; the formulas are written out in the model |
