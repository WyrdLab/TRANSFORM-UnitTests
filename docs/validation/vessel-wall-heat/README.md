# Wall heat of the deaerator and the boiler drum

`TRANSFORM.Fluid.Volumes.Deaerator` and `TRANSFORM.Fluid.Volumes.BoilerDrum` have a wall with one temperature between
the fluid and the outside. This page covers the heat that passes through it.

## Equations

With the wall temperature $T_w$, its heat capacity $C_w$ (`d_wall*cp_wall` times the volume of the wall), the inner area
$A_i$ and the outer area $A_o$, for a cylinder of the length $L$ with shell and flat ends of the thickness $s$
$A_o = 2 \pi r_o (L + 2 s) + 2 \pi r_o^2$:

$$C_w \frac{dT_w}{dt} = -Q_i - Q_o, \qquad Q_o = \alpha_o A_o (T_w - T_{ext})$$

$Q_i$ is the heat flow into the fluid. The deaerator has one fluid temperature $T$; the drum has a liquid and a vapor
temperature, with the parts of the inner area each region wets:

$$Q_i = \alpha_i A_i (T_w - T) \qquad \text{or} \qquad Q_i = \alpha_l A_l (T_w - T_l) + \alpha_v A_v (T_w - T_v)$$

$Q_i$ is part of the energy balance of the fluid, so wall and fluid together lose only what goes to the outside. For a
deaerator with closed ports, which holds a constant mass $m$ of saturated liquid with the internal energy $u$:

$$m \frac{du}{dt} = Q_i$$

With `d_wall` or `cp_wall` at zero, their default, the wall stores no heat. A vessel whose wall exchanges heat then stops at the start with a message when `energyDynamics = FixedInitial`; with a free start the wall has the temperature at which $Q_i + Q_o = 0$, which Dymola starts and OpenModelica may not.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.Deaerator_WallHeat` | a closed deaerator, half full of water at 5 bar, with a wall 0.1 m thick at 480 K and cold air outside, for 10000 s | the temperatures of water and wall and the level match the two balances above, solved with other water properties (IAPWS-95 from CoolProp; with IAPWS-IF97 the wall ends 0.015 K higher), within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_WallLoss` | a closed drum whose wall exchanges heat with the outside only | the wall temperature and the heat loss follow exponential cooling with $\alpha_o A_o / C_w$ within 1e-5, and the liquid keeps its temperature |

Not covered by a test: the heat between the drum's wall and its two regions, and wall heat with flow through the ports.

![Temperature of water and wall of the closed deaerator against time, with the reference points](figure.svg)
