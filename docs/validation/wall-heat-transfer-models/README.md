# Heat transfer models at the wall of pipes and tube banks

Models of `Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface` that a pipe or a heat
exchanger uses for the heat flow between fluid and wall. Chen's boiling coefficient has its own page
([heat-transfer-correlations](../heat-transfer-correlations/README.md)).

## Heat flow

With the coefficient $\alpha$, the area $A$ and the added resistance $R$ (`R_add`) of one segment:

$$\dot Q = CF\, \frac{\alpha A}{1 + \alpha A R}\, (T_{wall} - T_{fluid})$$

It is zero for a coefficient of zero, with or without an added resistance.

## Tube banks in cross flow (Grimison)

$$Nu = \frac{\alpha D}{\lambda} = 1.13\, C_1 C_2 \left(\frac{\rho\, v_{max} D}{\mu}\right)^m Pr^{1/3}$$

- $D$ is the outer diameter of the tubes, whatever the characteristic dimension of the geometry is.
- $v_{max}$ is the velocity in the narrowest gap: $v\, S_T/(S_T - D)$, or for staggered tubes with a narrower diagonal gap
  $v\, S_T/(2(S_D - D))$ with $S_D^2 = S_L^2 + S_T^2/4$.
- $C_1$ and $m$ are interpolated in tables of $S_T/D$ and $S_L/D$; outside, the value at the edge is used, also for
  aligned tubes that touch in the direction of flow (with a warning). $C_2$ corrects for
  fewer than ten rows.

The model with one surface in `DistributedPipe_1D` uses the same equations.

## Gnielinski

$$Nu = \frac{(f/8)(Re - 1000) Pr}{1 + 12.7 \sqrt{f/8}\,(Pr^{2/3} - 1)}, \qquad f = (0.79 \ln Re - 1.64)^{-2}$$

The Reynolds number in it is held at 1000 or more, so that it has a value when the flow stops. `Nus_SinglePhase_2Region_modelBased`
uses the laminar value there.

## McCarthy-Wolf

For a gas whose temperature $T$ is far below that of the wall:

$$Nu = 0.025\, Re^{0.8} Pr^{0.4} \left(\frac{T_{wall}}{T}\right)^{-0.55}$$

with the properties at $T$. `Nus_McCartyWolf_Simple` uses it at every Reynolds number, the model `Nu_McCarthyWolf` in
`Nus_SinglePhase_2Region_modelBased` only for turbulent flow. The factor and the exponents are inputs. The function
`Nu_McCarthyWolf` in `HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions` is the same formula with a factor for the inlet, 1.06 by default.

## Four regions of a boiling channel

`Alphas_TwoPhase_4Region` changes from liquid to boiling, from boiling to post-CHF at a void fraction of 0.96, and
from post-CHF to vapor at 0.98; at each change the coefficient is the mean of the two sides. The post-CHF coefficient is
Groeneveld's, with the mass flux $G$, the quality $x$ and the homogeneous void fraction $\varepsilon$:

$$\alpha = 0.00327 \left(\frac{G D}{\mu_v} \frac{x}{\varepsilon}\right)^{0.9} Pr_{v,w}^{1.32}\, Y^{-1.5}\, \frac{\lambda_v}{D}, \qquad Y = 1 - 0.1 \left[\left(\frac{\rho_l}{\rho_v} - 1\right)(1 - x)\right]^{0.4}$$

$Pr_{v,w}$ is the Prandtl number of vapor at the wall temperature, or that of saturated vapor up to a wall 1 K above saturation, joined smoothly
over the next kelvin; above `T_wall_max`, the limit of the medium's transport data, it stays constant. The exponent
of the source is 0.901, which gives a coefficient about 1 % higher. The correlation is for 34 to 215 bar; below that it
is an extrapolation, and $Y$, which falls below 0 at low pressure, is held at 0.25 (reached at about 10 bar). At 5 bar the coefficient then reaches 2 to 3 times that
of dry steam at the same mass flux, at a quality around 0.5.

## Bubbles and droplets with a time constant

The `ConstantTimeDelay` models of `Fluid.Volumes.ClosureModels.MassTransfer` move the vapor out of a liquid region,
$x m/\tau$, and the liquid out of a vapor region, $(1 - x) m/\tau$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.TubeBank_Grimison` | five tube banks, three of them with pitches outside the tables, in a geometry with another characteristic dimension; both models; forward and reversed flow | matches the equations written out outside Modelica within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.WallHeat_ZeroFlow` | heat flow with an added resistance, and Gnielinski's correlation, while the flow stops and reverses | matches within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.McCarthyWolf_HotWall` | air at 300 and 350 K with walls of 320 to 1200 K, two segments and two surfaces, three parallel pipes; both models; 30 m/s forward, through zero, to 30 m/s backward | Nusselt numbers up to 120 and heat flows from -763 to 4487 W match the formula by hand within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.McCarthyWolf_Coefficients` | the function `Nu_McCarthyWolf` in `HeatAndMassTransfer.ClosureRelations`: Reynolds numbers 1e4 to 2e5, wall at one to four times the gas temperature, coefficients of the source and others | the formula by hand within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.PostCHF_FourRegions` | where the four regions change; post-CHF coefficient with walls above, below and far above saturation at 70 bar, downward flow, and with the properties of water at 5 bar; walls just below and just above saturation at 190 bar; changes of unequal width; status of the function | changes within 1e-5; coefficient within 1.4 % with the steam properties of CoolProp |
| `TRANSFORMTest.Fluid.ClosureRelations.BubbleTransport_TimeDelay` | both time-constant models from subcooled water to superheated steam | within 4e-4 |

Not covered by a test: the message for tubes that touch, and the void fractions at which a real channel changes from boiling to post-CHF and vapor.

## References

- Grimison, E. D. *Transactions of the ASME* 59, 583-594, 1937. https://doi.org/10.1115/1.4020557
- *Thermohydraulic Relationships for Advanced Water Cooled Reactors*. IAEA-TECDOC-1203, 2001 (Groeneveld, eq. 25).
- McCarthy, J. R. and Wolf, H. *The Heat Transfer Characteristics of Gaseous Hydrogen and Helium*. RR-60-12, 1960. https://www.osti.gov/biblio/4842792
- Lienhard, J. H. *A Heat Transfer Textbook*, 6th edition, 2024 (Gnielinski, eq. 7.41 and 7.42; tube banks).
