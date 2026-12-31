# Heat transfer models at the wall of pipes and tube banks

Models of `Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface` that a pipe or a heat
exchanger uses for the heat flow between fluid and wall. Chen's boiling coefficient has its own page
([heat-transfer-correlations](../heat-transfer-correlations/README.md)).

## Heat flow

With the coefficient $\alpha$, the area $A$ and the added resistance $R$ (`R_add`) of one segment:

$$\dot Q = CF\, \frac{\alpha A}{1 + \alpha A R}\, (T_{wall} - T_{fluid})$$

It is zero for a coefficient of zero, with or without an added resistance.

## Given coefficients, Dittus-Boelter and Sieder-Tate

With a coefficient or a Nusselt number that the user gives, $\alpha = \mathrm{Nu}\, \lambda/D$, or 4.36 (`Nu_Laminar`) in laminar flow and in turbulent flow

$$Nu = 0.023\, Re^{0.8} Pr^{0.4} \quad \text{(Dittus and Boelter)}, \qquad Nu = 0.027\, Re^{0.8} Pr^{1/3} \left(\frac{\mu}{\mu_{wall}}\right)^{0.14} \quad \text{(Sieder and Tate)}$$

with the factors and exponents as inputs and the size of the Reynolds number in both flow directions. In the `Ideal` models the wall has the temperature of the fluid.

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

## Boiling, dryout and condensation in a channel

In all region models the change from the liquid coefficient $\alpha_l$ to the boiling coefficient $\alpha_b$ takes place in liquid just below saturation, at thermodynamic qualities
$x_{th}$ of -0.04 to 0. With the half width $w$ = `HT_width[1]` = 0.02 and the middle $x_0$ = `HT_smooth[1]` = $-w$:

$$\alpha = \alpha_l + (\alpha_b - \alpha_l)\,\frac{1}{2}\left[1 + \tanh\left(\tan\frac{\pi(x_{th} - x_0)}{2w}\right)\right], \qquad |x_{th} - x_0| < w$$

Colder liquid has the liquid coefficient, and from the first vapor on the boiling coefficient acts in full. The first derivative is continuous at both ends. Liquid in between stands for
the first boiling at a hot wall; the heat flow is still calculated with the temperature of the liquid. This is a smooth join, not a correlation for subcooled boiling: a hot wall in
colder liquid is calculated too hot. The change does not use the void fraction, because at low pressure that rises too fast: at 1 bar 0.04 is a quality of 3e-5, or 0.014 K of heating.

Above $x_{th}$ = 0 `Var_smooth` of the pipe models is the void fraction, so a `HT_smooth[1]` of 0 changes from $x_{th}$ = -0.02 to a void fraction of 0.02. `Alphas_TwoPhase_3Region_CHFtransition`
has no `HT_smooth`, and `HeatAndMassTransfer`'s `Alphas_TwoPhase_5Region` has the fixed range -0.04 to 0. In the models
`Alphas_TwoPhase_5Region` the coefficients of boiling and of condensation are at least the laminar one of the liquid, for condensation at least that of saturated liquid, so heat still flows when the flow stops.

`Alphas_TwoPhase_3Region`, `_4Region` and `_5Region` leave boiling at the steam quality at
dryout, `x_CHF`, within `dx_CHF` = 0.1. The default of `x_CHF` is Kon'kov's quality
([heat-transfer-correlations](../heat-transfer-correlations/README.md)) for 500 kW/m², at most 0.9. The models with one surface in `DistributedPipe_1D` use the same rule. `x_CHF` acts as at most
1 - `dx_CHF`, so that boiling has ended at a quality of 1.

On a wall colder than saturation vapor condenses, whatever the quality is. The default of `alphas_Condensation` is Shah's correlation of 1979 for tubes (`alpha_Shah_Condensation`), with the
properties of saturated liquid, the reduced pressure $p_r$ and the quality $x$ held between 1e-4 and 0.99:

$$\alpha_c = 0.023 \left(\frac{G D}{\mu_l}\right)^{0.8} Pr_l^{0.4}\, \frac{\lambda_l}{D} \left[(1-x)^{0.8} + \frac{3.8\, x^{0.76} (1-x)^{0.04}}{p_r^{0.38}}\right]$$

It belongs to $T_{sat} - T_w$. Its data cover $p_r$ = 0.002 to 0.44 (water up to about 97 bar), 7 to 40 mm and vapor at 3 to 300 m/s. Superheated vapor adds its own part of the heat with the vapor
coefficient $\alpha_v$, so that the coefficient for $T - T_w$ is (`alpha_CondensingWall`)

$$\alpha = \frac{\alpha_c\,(T_{sat} - T_w) + \alpha_v\,(T - T_{sat})}{T - T_w}$$

The change from the coefficient of a warm wall to this one takes place while the wall is 0 to 2 K below saturation, with the smooth step above; from 0.96 to 1 times the critical pressure condensation
fades out. In liquid below saturation it changes to the liquid coefficient over the same range as boiling. How the models compare with measurements:
[steam that condenses in a tube](../experiments/condensing-tube/README.md).

After dryout all of them use `alphas_PostCHF`, and from there they change to the vapor coefficient at a thermodynamic quality of 1 to 1.2, with `alphas_PostCHF` held at its value for a quality of 1. Beyond a
quality of 1 the heat balance leaves no water, but next to a hot wall the steam is hotter than at equilibrium, so drops are left: at 44 to 134 bar the rods of a bundle still show the coefficient after
dryout there ([rod bundle after dryout](../experiments/rod-bundle-film-boiling/README.md)). A pipe that
contains only dry steam has no drops, and has the steam coefficient. It passes from one place to the other while the wall is 0 to 2 K colder than the fluid (a colder wall condenses vapor anyway), and while the lower quality of the first and the last segment,
`x_low`, goes from 0.9 to 1. `x_low = 0` keeps the drops where the boiling is in another component. Above the critical pressure the steam coefficient acts. The default of `alphas_PostCHF` is the correlation of Groeneveld and
Delorme, which accounts for steam that is hotter than the drops. With the mass flux $G$, the quality at equilibrium $x$, the homogeneous void fraction $a$, saturated steam (index $v$) and steam at the mean of
wall and saturation temperature (index $f$):

$$q = 0.008348\, \frac{\lambda_f}{D}\left[\frac{G D}{\mu_f}\left(x_a + \frac{\rho_a}{\rho_l}(1 - x_a)\right)\right]^{0.8774} Pr_f^{0.6112}\,(T_w - T_a), \qquad x_a = \frac{x\, h_{fg}}{h_a - h_l}$$

$$h_a = h_v + h_{fg}\, e^{-\tan\psi}\, e^{-(3a)^{-4}}, \qquad \psi = 0.13864\, Pr_v^{0.2031} \left(\frac{G D x}{\mu_v a}\right)^{0.20006} \left(\frac{q D c_{p,v}}{\lambda_v h_{fg}}\right)^{-0.09232} (1.3072 - 1.0833 x + 0.8455 x^2)$$

$T_a$ and $\rho_a$ are the temperature and the density of steam of the enthalpy $h_a$, and the coefficient is $q/(T_w - T_{sat})$. The function solves for $q$. It takes $T_a$ and $\rho_a$ from steam at saturation, at the wall
and halfway between. The wall counts as at least 2 K above saturation and at most `T_wall_max` (1073 K), the quality as at least 0.05. In the 5 region models the coefficient is at least the laminar one of steam.

While the quality is below 1, the vapor coefficient is that of Dittus and Boelter with the properties of saturated vapor and the velocity of the homogeneous mixture (the form of Dougall and Rohsenow). It
is also the coefficient after dryout in `Alphas_TwoPhase_3Region_CHFtransition`:

$$\alpha = 0.023 \left[\frac{G D}{\mu_v}\left(x + (1 - x)\frac{\rho_v}{\rho_l}\right)\right]^{0.8} Pr_v^{0.4}\, \frac{\lambda_v}{D}$$

How far these values are from references (all calculated with the equations of the models and the properties of CoolProp):

| Case | Reference | Model over reference |
| --- | --- | --- |
| Default after dryout, 8 mm, 500 to 3000 kg/(m² s), quality 0.4 to 0.8, wall 100 to 600 K above saturation | look-up table for film boiling, 2001 | mean 1.4 at 1 to 5 bar, 0.9 at 10 to 34 bar, 1.0 at 50 to 90 bar, 1.1 at 130 to 170 bar |
| Saturated vapor at the velocity of the mixture, the same conditions | look-up table for film boiling, 2001 | mean 2.2 at 1 to 5 bar, 1.6 at 10 to 34 bar, 2.0 at 50 to 90 bar, 3.7 at 130 to 170 bar |
| Groeneveld's formula (`alpha_Groeneveld`), the same conditions | the same | mean 1.9 at 10 to 34 bar, 1.1 at 50 to 90 bar, 1.4 at 130 to 170 bar; 7.4 at 1 to 5 bar, far below the range of its correlation |

The value of saturated vapor is too high because the vapor between the droplets is hotter than saturation.

## Groeneveld's formula

`alpha_Groeneveld` can be given as `alphas_PostCHF`. With the Prandtl number $Pr_{v,w}$ of vapor at the wall temperature it is

$$\alpha = 0.00327 \left(\frac{G D}{\mu_v} \frac{x}{a}\right)^{0.9} Pr_{v,w}^{1.32}\, Y^{-1.5}\, \frac{\lambda_v}{D}, \qquad Y = 1 - 0.1 \left[\left(\frac{\rho_l}{\rho_v} - 1\right)(1 - x)\right]^{0.4}$$

The exponent of the source is 0.901, which gives a coefficient about 1 % higher. The formula is for 34 to 215 bar; below that it
is an extrapolation, and $Y$, which falls below 0 at low pressure, is held at 0.25 (reached at about 10 bar). At 5 bar the coefficient then reaches 2 to 3 times that
of dry steam at the same mass flux, at a quality around 0.5.

## Critical heat flux from the look-up table

In `Alphas_TwoPhase_3Region_CHFtransition` each surface of a segment has the vapor coefficient above when its own heat flux is above the critical heat flux of the 2006 look-up table at the
pressure, mass flux and quality of the fluid, and the boiling coefficient below it. Superheated vapor has the vapor coefficient at every heat flux, with a smooth change at qualities of 1 to 1.04. The change from liquid to boiling is that of the other
region models. A surface without area has no heat flux.

## Bubbles and droplets with a time constant

The `ConstantTimeDelay` models of `Fluid.Volumes.ClosureModels.MassTransfer` move the vapor out of a liquid region,
$x m/\tau$, and the liquid out of a vapor region, $(1 - x) m/\tau$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.TubeBank_Grimison` | five tube banks, three of them with pitches outside the tables, in a geometry with another characteristic dimension; both models; forward and reversed flow | matches the equations written out outside Modelica within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.TubeBank_BriggsYoung` | two staggered banks of tubes with round fins, the narrowest gap in the row and on the diagonal; coefficient on the fins and for the outside of the tubes without fins; forward and reversed flow, air at rest (held at a Reynolds number of 50), and a second segment | matches the correlation of Briggs and Young with the efficiency of a ring fin, calculated outside Modelica, within 1e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.TubeBank_StartAtRest` | water across plain tubes and air across finned ones, at rest beside a hot wall and then with flow | the run comes to its end; at rest both correlations have the value for a Reynolds number of 50 in the narrowest gap, within 1e-5; the functions alone match for negative flow and in the levelled range, within 1e-6; with full flow the outlet temperatures match the balances of the volumes, solved outside Modelica with CoolProp properties, within 0.02 K (water) and 0.1 K (air) |
| `TRANSFORM.HeatExchangers.Examples.AirWater_FinnedTubes` | an air cooler with these tubes, six rows | regression-locked only |
| `TRANSFORMTest.Fluid.ClosureRelations.WallHeat_ZeroFlow` | heat flow with an added resistance, and Gnielinski's correlation, while the flow stops and reverses | matches within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.McCarthyWolf_HotWall` | air at 300 and 350 K with walls of 320 to 1200 K, two segments and two surfaces, three parallel pipes; both models; 30 m/s forward, through zero, to 30 m/s backward | Nusselt numbers up to 120 and heat flows from -763 to 4487 W match the formula by hand within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.McCarthyWolf_Coefficients` | the function `Nu_McCarthyWolf` in `HeatAndMassTransfer.ClosureRelations`: Reynolds numbers 1e4 to 2e5, wall at one to four times the gas temperature, coefficients of the source and others | the formula by hand within 1e-5 |
| `TRANSFORMTest.Fluid.ClosureRelations.PostCHF_FourRegions` | where the four regions change with a given quality at dryout, with a hot and a cold wall; default coefficient after dryout with a wall 250 K above saturation and at 1150 K at 70 bar, and a wall 20 K below it, where steam condenses; Groeneveld's formula for downward flow and with the properties of water at 5 bar; walls just below and just above saturation at 190 bar; status of the function | changes within 1e-4; coefficients within the limits of the test (up to 3 %) with the steam properties of CoolProp |
| `TRANSFORMTest.Fluid.ClosureRelations.Dryout_Regions` | the 3, 4 and 5 region models with default coefficients from a quality of 0.05 to 1.25, in a pipe where the steam becomes dry: 70 bar with a hot and a cold wall, 10 bar with reversed flow, the models with one surface at 1 and 155 bar, and the end of boiling at high quality: `x_CHF` = 0.95, `dx_CHF` = 0.15 with a cold wall, and the limit of 0.9 at a low mass flux | matches the equations written out outside Modelica within 1.8 %, at 155 bar within 3.4 % (steam properties of CoolProp) |
| `TRANSFORMTest.Fluid.ClosureRelations.DryVapor_Regions` | the same models at 60 bar from a quality of 1 to 1.25: pipes fed with dry steam and with wet steam, an inlet from wet to dry, a wall from 3 K colder to 1 K hotter than the steam, a pipe wet in the middle only; vapor at 250 bar; the wall model of `HeatAndMassTransfer` with dry and with wet steam | matches the equations written out outside Modelica within 1.6 % (steam properties of CoolProp) |
| `Dryout_Regions` | the 4 region model after dryout at 70, 100 and 150 bar, against the look-up table for film boiling | 1.09, 1.01 and 1.16 times the table |
| `TRANSFORMTest.Fluid.ClosureRelations.Dryout_OwnCoefficient` | the first six cases of the test above with `alphas_PostCHF` given: saturated vapor with 3 and 5 regions, Groeneveld's formula with 4 | matches the equations written out outside Modelica within 2 %, for Groeneveld's formula and at 155 bar within 5 % |
| `TRANSFORMTest.Fluid.ClosureRelations.Dryout_Limits` | region models with the default after dryout from a quality of 0.7 to 0.88: 167.5 bar with a wall 20 K colder than the fluid; a wall at 1000 K with `T_wall_max` = 800 K at 70 bar, in a pipe and at a wall alone; laminar vapor at 8 kg/(m² s); a wall 200 K hotter at 155 bar | matches the equations written out outside Modelica within 1.5 % (steam properties of CoolProp) |
| `TRANSFORMTest.Fluid.ClosureRelations.Dryout_ColdWall` | the six region models with a value after dryout: steam of quality 0.8 at a wall 20 K below saturation while the pressure falls from 171 to 168 bar; a wall 6 K below saturation from 215 to 217 bar, where condensation fades out | Shah's correlation written out outside Modelica within 3.5 % (properties of CoolProp); the second case is compared with stored values only |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.WallAtBoilingPoint_R134a` | R134a at 8 bar (`TRANSFORM.Media.Fluids.R134a.R134a_ph`) with a wall from 3 K below to 3 K above saturation: vapor in a pipe with the viscosity at the wall (Sieder and Tate); boiling and condensation with given coefficients; vapor in a baffled shell with the Prandtl number at the wall, and its friction loss; the film of a mixture | matches the published equations with the properties of CoolProp within 1 %; the film temperature within 1e-3 K; the given coefficients and the friction loss within 1e-3 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.FilmBoiling_GroeneveldDelorme` | the function alone: water at 5, 70 and 160 bar with a wall 20 to 500 K above saturation, a quality of -0.1 to 1.1, a flow that stops and reverses, a wall 50 K below to 50 K above saturation; R134a at 10 bar | matches the published equations, solved outside Modelica with the properties of CoolProp, within 3 % |
| `Dryout_Regions` | condensation at 10 bar, 300 kg/(m² s), 20 mm and a quality of 0.7, against Shah's correlation | the same within 0.2 % |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Tube` | the two functions of condensation alone: Shah's correlation at 10 bar with reversed flow and at 155 bar, a wall that cools through saturation in saturated and superheated vapor and near the critical pressure; `Alphas_TwoPhase_3Region_CHFtransition` at 70 bar with a wall 12 K below saturation | the functions match the equations by hand within 1e-5, the model within 0.5 % (properties of CoolProp) |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Regions` | region models at a cold wall: R134a at 8 bar with default coefficients, wall 10 K below saturation; water at 70 bar without flow in the three models with 5 regions, wall 30 K below; the change from liquid to condensation with given coefficients; superheated steam at 400 kg/(m² s) | matches the equations written out outside Modelica: R134a within 2.4 %, no flow and superheated steam within 1.4 %, given coefficients within 1e-4 (properties of CoolProp) |
| `TRANSFORMTest.Fluid.Pipes.Condensing_ConstantInputs` | superheated steam at 70 bar that becomes water in a cooled pipe of 10 volumes with 4 regions, constant inputs | outlet flow equals inlet flow within 1e-5; wall temperatures within 0.2 K of the heat balance by hand |
| `TRANSFORMTest.Experiments.CondensingTube_Steam` ([page](../experiments/condensing-tube/README.md)) | steam at 0.3 to 1.9 bar that condenses in a tube of 7.4 mm, ten runs, with 4 and 5 regions | heat flux within 35 % of the measurement at four places of five runs |
| `TRANSFORMTest.Fluid.ClosureRelations.BoilingStart_Regions` | the 3, 4 and 5 region models with default coefficients from liquid at a thermodynamic quality of -0.05 to a void fraction of 0.05, with walls 3 to 20 K above saturation: 10 bar with reversed flow and two walls, 70 bar, 1 bar with laminar and 10 bar with turbulent liquid in the 5 region model, and the models with one surface at 2 and 155 bar | matches the equations written out outside Modelica within 0.9 %, at 155 bar within 4 % (steam properties of CoolProp) |
| `TRANSFORMTest.Fluid.ClosureRelations.BoilingStart_LiquidAtRest` | the three models `Alphas_TwoPhase_5Region` without flow, from a quality of -0.05 to 0.01, at 1, 20 and 60 bar with the wall 3 to 9 K below saturation: no convection and no boiling | keeps the laminar coefficient, 4.36 $\lambda/D$ or 3.66 $\lambda/D$ in the model of `HeatAndMassTransfer`, within 0.6 % (conductivity of CoolProp) |
| `TRANSFORMTest.Fluid.ClosureRelations.CriticalHeatFlux_EachSurface` | `Alphas_TwoPhase_3Region_CHFtransition` at 70 bar, 2000 kg/(m² s) and a quality of 0.7 and 0.8: a wall 1.2 K above saturation, below the critical heat flux of 267 and 197 kW/m², beside one 100 K above it, in changed order and with different areas, and a hot wall alone; a wall beside a surface without area; superheated steam beside a wall 40 K above saturation; the start of boiling at 1 bar | each wall has the boiling or the vapor coefficient of its own heat flux, within 0.8 % of the equations, in superheated steam within 1.5 %; the start of boiling within 1e-3 |
| `TRANSFORMTest.Fluid.ClosureRelations.BubbleTransport_TimeDelay` | both time-constant models from subcooled water to superheated steam | within 4e-4 |
| `TRANSFORMTest.Fluid.ClosureRelations.WallHeat_OneSurface` | `Alphas`, `Nus`, `Nus_SinglePhase_2Region` and `Ideal` of `DistributedPipe_1D` and `Lumped.Ideal`: air at 2 bar in three parallel pipes, turbulent, at rest and backward, with a warm and a cool wall | heat flows and Nusselt numbers by hand within 1e-5: a given coefficient or Nusselt number, 4.36 or 3.66 at rest, Dittus-Boelter in turbulent flow, and conduction through a plate outside an ideal wall |
| `TRANSFORMTest.Fluid.ClosureRelations.WallHeat_TurbulentCorrelations` | `Nus_DittusBoelter_Simple`, and `Nu_DittusBoelter`, `Nu_SiederTate` and `Nu_Laminar` in `Nus_SinglePhase_2Region_modelBased`: water at 20 and 25 bar with walls from 40 K cooler to 100 K warmer, forward, at rest and backward | Nusselt numbers and heat flows by the equations with IAPWS-IF97 properties within 4e-3; most of the difference is the conductivity of water, for which the two programs use different formulas |
| `TRANSFORMTest.Fluid.ClosureRelations.WallState_GasMixture` | hydrogen in nitrogen, 2 and 20 % by mass, in a medium whose default is 50 %, with a wall 0.01 and 100 K warmer: the viscosity at the wall for `Nu_SiederTate` | within 5 % (2 % hydrogen) and 8 % (20 %) of the formula of Wilke with tabulated viscosities; the Nusselt number at the first wall within 5 % of the equation with tabulated properties, that at the second is regression-locked only |

Not covered by a test: the message for tubes that touch, and the quality at which a real channel changes to the coefficient of dry vapor.

## References

- Grimison, E. D. *Transactions of the ASME* 59, 583-594, 1937. https://doi.org/10.1115/1.4020557
- Groeneveld, D. C. et al. *Nuclear Engineering and Design* 237, 1909-1922, 2007 (look-up table for the critical heat flux). https://doi.org/10.1016/j.nucengdes.2007.02.014
- Groeneveld, D. C. and Delorme, G. G. J. *Nuclear Engineering and Design* 36, 17-26, 1976; equations as in *FRAPTRAN 1.4*, NUREG/CR-7023, Vol. 1, Appendix D, 2011.
- *Thermohydraulic Relationships for Advanced Water Cooled Reactors*. IAEA-TECDOC-1203, 2001 (Groeneveld, eq. 25; Dougall and Rohsenow; look-up table for film boiling).
- Shah, M. M. *Inventions* 7(4), 114, 2022 (his correlation of 1979, eq. 1). https://doi.org/10.3390/inventions7040114
- McCarthy, J. R. and Wolf, H. *The Heat Transfer Characteristics of Gaseous Hydrogen and Helium*. RR-60-12, 1960. https://www.osti.gov/biblio/4842792
- Lienhard, J. H. *A Heat Transfer Textbook*, 6th edition, 2024 (Gnielinski, eq. 7.41 and 7.42; tube banks).
