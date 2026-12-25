# Mass transfer from a flow to the wall

The models in `TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models` give the mass transfer coefficient
$\alpha_M$ of each segment $i$ and substance $j$ for `Resistances.Mass.ConvectionMedia`, from a Sherwood number:

$$\alpha_{M,ij} = \mathrm{Sh}_{ij}\, \frac{D_j}{d}, \qquad \dot n_{ij} = \alpha_{M,ij}\, A_i\, (C_{w,ij} - C_{ij}), \qquad
\mathrm{Sc}_j = \frac{\mu}{\rho D_j}$$

$D_j$ is the diffusion coefficient, $d$ the diameter and $A_i = \pi d\, l_i$ the wall of the segment.

`Shs_SinglePhase_Overall` has a laminar (Sieder-Tate) and a turbulent (Dittus-Boelter) value for a pipe of length $L$:

$$\mathrm{Sh}_{lam} = \max\left(1.86 \left(\mathrm{Re}\, \mathrm{Sc}\, \frac{d}{L}\right)^{1/3},\ 3.66\right), \qquad
\mathrm{Sh}_{turb} = 0.023\, \mathrm{Re}^{0.8}\, \mathrm{Sc}^{0.4}$$

Below Re = 2300 the first holds, above 4000 the second, with the size of the Reynolds number in both flow directions.
Between them the model joins the two smoothly. `Shs` takes the Sherwood number from the user.

The limit 3.66 is the value of a long round pipe with a uniform concentration at the wall. It holds below $\mathrm{Re}\, \mathrm{Sc}\, d/L \approx 7.6$, at
rest too. A smooth maximum with two continuous derivatives joins it to the equation of Sieder and Tate; it adds less than 0.1 % where both are within 0.02 of each
other, and nothing elsewhere. The classes `Shs_SinglePhase_Overall` and `Shs_SinglePhase_2Region` for pipes in `Fluid.ClosureRelations.MassTransfer.Models` use the same
function.

In a pipe, `AlphasM` takes $\alpha_M$ and `Shs` the Sherwood number from the user, and with `Ideal` the wall has the concentration of the fluid. The concentration of the
fluid is $C = \rho\, c/M$ for $c$ kg of a substance with the molar mass $M$ in 1 kg of fluid.

## Functions

The Sherwood numbers are functions in `ClosureRelations.MassTransfer.Functions.SinglePhase`. Two of them are in no model of the library;
both are equations of Whitaker for heat transfer with the Schmidt number in place of the Prandtl number:

- `Sh_Transition_Local_Developed_Circular_Whitaker`, developed flow in a pipe at Reynolds numbers of 2030 to 10000:
  $\mathrm{Sh} = 0.015\, \mathrm{Re}^{0.83}\, \mathrm{Sc}^{0.42}$ (the coefficients were not compared with the original paper)
- `Sh_Overall_Local_Developed_Sphere_Stempien`, a packed bed of spheres of diameter $d$ with the void fraction $\varepsilon$ and the
  superficial velocity $v$ at Reynolds numbers of 22 to 8000:

$$\mathrm{Sh} = \left(0.5\, \mathrm{Re}^{1/2} + 0.2\, \mathrm{Re}^{2/3}\right) \mathrm{Sc}^{1/3}, \qquad
\mathrm{Re} = \frac{\rho v d}{\mu (1 - \varepsilon)}, \qquad \mathrm{Sh} = \frac{\alpha_M d}{D}\, \frac{\varepsilon}{1 - \varepsilon}$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.MassTransfer.Sherwood_Regions` | water with two substances in a pipe of three segments, laminar, in transition and turbulent with backward flow; a pipe with as many segments as substances; given Sherwood numbers with a length of their own | the equations above, calculated outside Modelica, within 1e-6; the value between the two regions is only kept from changing |
| `TRANSFORMTest.HeatAndMassTransfer.MassTransfer.Sherwood_LongPipe` | laminar flow at $\mathrm{Re}\, \mathrm{Sc}\, d/L$ of 0.1, 1, 8 and 100 that falls to zero and is reversed, in the function and in the three models that use it | the equation of Sieder and Tate, and 3.66 where it gives less, calculated outside Modelica, within 1e-6; within 1e-3 where the two meet |
| `TRANSFORMTest.HeatAndMassTransfer.MassTransfer.Sherwood_BedAndTransition` | the two functions of Whitaker's equations: a bed of 4 mm spheres in water with a solute, Reynolds numbers 33 to 6667, with the mass transfer coefficient that follows; a pipe at Reynolds numbers 2100 to 10000; Schmidt numbers 500, 1 and 2 | the equations above, calculated outside Modelica, within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.WallMass_GivenCoefficients` | the pipe models `AlphasM`, `Shs` and `Ideal` for one surface and `AlphasM` for several, where only one of two substances passes: water with two substances of 20 and 50 g/mol, three parallel pipes, walls richer and poorer than the water | molar and mass flow rates by hand within 1e-6 |

## References

- Incropera, F. P. and DeWitt, D. P. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007, chapter 8 (Sieder-Tate, and 3.66 where it gives less).
- Whitaker, S. *Forced convection heat transfer correlations for flow in pipes, past flat plates, single cylinders, single spheres, and for flow in packed beds and tube bundles*. AIChE Journal 18, 361-371, 1972. https://doi.org/10.1002/aic.690180219
- Sassanis, V., Gamet, L., Rolland, M., Ma, R. and Pozzobon, V. Chemical Engineering Journal 417, 128009, 2021. https://doi.org/10.1016/j.cej.2020.128009 (table 3: Whitaker's equation for a packed bed, with its definitions).
- Stempien, J. D. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727 (source of the forms with the Schmidt number).
