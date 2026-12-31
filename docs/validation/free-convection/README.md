# Free convection at surfaces and in gas layers

`TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.FreeConvection`, its functions in `Functions.SinglePhase.FreeConvection`, and `TRANSFORM.HeatAndMassTransfer.Resistances.Heat.GasLayer`.

$$Ra = \frac{g\, \beta\, |T_{wall} - T_{fluid}|\, L^3 \rho^2}{\mu^2}\, Pr, \qquad \alpha = Nu\, \frac{\lambda}{L}, \qquad R_{layer} = \frac{L}{Nu\, \lambda\, A}$$

with the properties at the mean of the two temperatures. $L$ is the height of a vertical surface, the area over the perimeter of a horizontal one, the diameter of a cylinder or sphere, and the thickness of a layer. The equations for $Nu$ are on the
[page of the classes](https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html).

![Nusselt number over Rayleigh number](nusselt.png)

*Lines: the functions. Circles: the reference values, calculated outside Modelica.*

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Functions` | Nusselt numbers for $Ra$ = 10 to 8e8: vertical plate, horizontal cylinder and sphere in a gas, horizontal plate in water with the hot side up and down, horizontal layers of a gas and of water, vertical layers of a gas 20 and 5 times as high as thick | logarithm of the Nusselt number within 1e-4; layers within 0.2 % and 0.01 % |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FreeConvection_Surfaces` | `FreeConvection` in `ConvectionMedia`: a glass door and a steam pipe in air while they cool; a surface that faces up, one that faces down and a sphere in argon, 50 K warmer and colder than the gas in turn; water of 0.5 °C above a surface that is up to 0.4 K warmer and colder: there the colder water is the lighter one | within 1.5 % of the correlations with the properties of CoolProp; the door and the pipe start at examples 9.2 and 9.4 of Incropera and DeWitt, 1060 and 325 W |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.GasLayer_Orientations` | `GasLayer`: horizontal and vertical layer of argon of 50 mm, one of 4 mm that stays at rest and a vertical one only 0.25 m high, with a difference of 60 to -60 K; the temperature difference for a given heat flow that rises through both joints of the correlation | within 1.5 % |
| `TRANSFORM.HeatAndMassTransfer.Examples.PoolBelowCoverGas` | temperatures of a sodium pool, of the argon above it and of the roof, and the pressure of the argon | regression-locked only |

The reference for the vertical plate, the cylinder, the stable plate and the horizontal layers is the Python package `ht`. The package has 5803 for the 5830 of the source in the horizontal layers, up to 0.15 % of the Nusselt number, 0.01707 where *A Heat Transfer Textbook*, equation (8.35), has 0.0107 in the turbulent part of the unstable plate, and it adds
a turbulent part to the sphere that the published equation for $Ra$ up to 1e11 does not have. For these two the reference is the published equation. For the vertical layers it is the equation of ISO 15099, whose second and third law are multiplied by 1.0055 and 0.9990 so that the three laws meet: with the published factors a given heat flow of 23.25 W in the test had no solution.

No measurement has been compared yet.

## References

- Churchill, S. W. and Chu, H. H. S. International Journal of Heat and Mass Transfer 18, 1975, 1323-1329 (vertical plate) and 1049-1053 (horizontal cylinder).
- Raithby, G. D. and Hollands, K. G. T. *Natural Convection*, in: Handbook of Heat Transfer, 3rd edition, 1998 (horizontal plate).
- Lienhard, J. H. IV and Lienhard, J. H. V. *A Heat Transfer Textbook*, 5th edition, 2020 (horizontal plate).
- Churchill, S. W. *Free Convection around Immersed Bodies*, in: Heat Exchanger Design Handbook, 1983 (sphere).
- Hollands, K. G. T., Raithby, G. D. and Konicek, L. International Journal of Heat and Mass Transfer 18, 1975, 879-884 (horizontal layer).
- ISO 15099:2003, section 5.3.3 (vertical layer).
- Incropera, F. P. and DeWitt, D. P. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007 (examples 9.2 and 9.4).
