# Boiling, condensation, critical heat flux and liquid metal correlations

This page covers functions of `TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions`:
Chen's boiling coefficient (`TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow`), the EPRI correlation for the
critical heat flux (`TwoPhase.CHF.EPRI_flux`, `EPRI_quality`), the critical quality of Biasi
(`TwoPhase.CHF.Biasi_quality`) and of Kon'kov (`TwoPhase.CHF.Konkov_quality`), film condensation on a plate
(`TwoPhase.Condensation.alpha_NusseltTheory_Condensation`), and the Nusselt number of liquid metal in a
tube (`SinglePhase.InternalFlow.Nu_LiquidMetal_Developed_Circular`) and along rod bundles
(`SinglePhase.ExternalFlow.LiquidMetal`). It also covers the film state of the heat transfer
`Models` and the regions of `Models.Alphas_TwoPhase_5Region`. The two-phase region models of
`Fluid.ClosureRelations.HeatTransfer.Models` and `Models.Alphas_TwoPhase_5Region` use Chen's coefficient
where the fluid boils.

## Chen: boiling in a tube

The coefficient is the sum of convection and nucleate boiling. With the Reynolds number of the liquid
$Re_l = G(1-x)D/\mu_l$:

$$\alpha = 0.023\, Re_l^{0.8} Pr_l^{0.4} \frac{\lambda_l}{D}\, F + 0.00122\, \frac{\lambda_l^{0.79} c_{p,l}^{0.45} \rho_l^{0.49}}{\sigma^{0.5} \mu_l^{0.29} h_{lv}^{0.24} \rho_v^{0.24}}\, \Delta T_{sat}^{0.24}\, \Delta p_{sat}^{0.75}\, S$$

$$\frac{1}{X_{tt}} = \left(\frac{x}{1-x}\right)^{0.9} \left(\frac{\rho_l}{\rho_v}\right)^{0.5} \left(\frac{\mu_v}{\mu_l}\right)^{0.1}, \qquad F = \begin{cases} 1 & 1/X_{tt} \le 0.1 \\ 2.35\,(1/X_{tt} + 0.213)^{0.736} & 1/X_{tt} > 0.1 \end{cases}, \qquad S = \frac{1}{1 + 2.53 \cdot 10^{-6} (Re_l F^{1.25})^{1.17}}$$

- $\Delta T_{sat}$ is the wall temperature minus the saturation temperature, $\Delta p_{sat}$ the difference
  of the saturation pressures at these temperatures.
- Chen writes the second term with the factor $g_c^{0.25}$ for pounds of force and mass; in SI units it is 1.
- The function joins the two branches of $F$ smoothly, and holds the quality in $1/X_{tt}$ at 0.98 near dry steam.

## EPRI: critical heat flux in rod bundles

With the reduced pressure $p_r$, the mass flux $G$ in 10^6 lb/(ft² h) and heat fluxes in 10^6 Btu/(ft² h):

$$q_{crit} = \frac{A F_A - x_{in}}{C F_C F_g F_{nu} + (x - x_{in})/q}, \qquad A = P_1 p_r^{P_2} G^{P_5 + P_7 p_r}, \qquad C = P_3 p_r^{P_4} G^{P_6 + P_8 p_r}$$

- Cold wall (`cwall`): $F_A = G^{0.1}$, $F_C = 1.183\, G^{0.1}$. Grid: $F_g = 1.3 - 0.3 K_g$. Nonuniform heat flux
  (`nu`): $F_{nu} = 1 + (1 - Y)/(1 + G)$, where $Y$ is the average heat flux from the inlet to the point over the
  local one (`q_avg/q_flux`). A factor that is off is 1.
- `EPRI_quality` is the quality at which $q_{crit} = q$: $x_{crit} = A F_A - q\, C F_C F_g F_{nu}$.
- Inputs and outputs are in SI units; the functions convert. Reversed flow counts by its size, and a flow below 1 kg/(m² s) as 1 kg/(m² s).
- The correlation needs $x \ge x_{in}$. Below that the denominator can pass through zero, and the result is negative or very large.

## Groeneveld look-up table: correction factors 7 and 8

The table ends at a quality of 1, where the critical heat flux is 0. Above it the value stays 0.

Correction factors 7 and 8 of the Groeneveld look-up table, with the void fraction $\alpha$ of the homogeneous model:

$$K_7 = 1 - e^{-\sqrt{T_1/3}}, \qquad T_1 = \left(\frac{1-x}{1-\alpha}\right)^2 \frac{f_L G^2}{g D \rho_l (\rho_l - \rho_v) \sqrt{\alpha}}, \qquad \frac{1-x}{1-\alpha} = \frac{x \rho_l + (1-x) \rho_v}{\rho_v}$$

The last form has a value at $x = 1$. Without steam $K_7 = 1$. For $-400 < G < 0$ kg/(m² s) and $x \ge 0$ the critical heat flux is interpolated between the
table and pool boiling:

$$q = \frac{|G|}{400}\, q_{table}(|G|, x) + \left(1 - \frac{|G|}{400}\right) q_{table}(0, 0)\,(1 - \alpha)\, C_1$$

with $C_1 = 1$ below $\alpha = 0.8$ and $(0.8 + 0.2 \rho_l/\rho_v)/(\alpha + (1-\alpha) \rho_l/\rho_v)$ above. IAEA-TECDOC-1203 names the "table value for upward flow" without its mass flux;
the slides of Idaho National Laboratory (see References) write the factor out as a ratio to the table value it multiplies, which is the one at $|G|$. For subcooled water the
table is not changed, so there is a step at $x = 0$ (24 % at 7 MPa and -100 kg/(m² s)), where the sources are silent.

## Biasi: critical quality in a round tube

With the pressure $p$ in bar and all else in SI units, $n = 0.4$ from a diameter of 10 mm and $n = 0.6$ below, and

$$F = 0.7249 + 0.099\, p\, e^{-0.032 p}, \qquad H = -1.159 + 0.149\, p\, e^{-0.019 p} + \frac{8.99\, p}{10 + p^2}$$

the critical heat flux is the larger of

$$q_1 = 15.048 \cdot 10^7 (100 D)^{-n} G^{-0.6} H (1 - x), \qquad q_2 = 2.764 \cdot 10^7 (100 D)^{-n} G^{-1/6} \left(1.468\, F\, G^{-1/6} - x\right)$$

where $q_1$ decides at high and $q_2$ at low quality. `Biasi_quality` solves each together with the heat balance of a
uniformly heated tube, $x = 4 q L_B/(G D h_{lv})$, and gives the larger quality, but below 300 kg/(m² s) that of $q_1$ alone. Reversed flow counts by its
size, and a flow below 1 kg/(m² s) as 1 kg/(m² s).

## Kon'kov: quality at dryout in a round tube

With the heat flux $q$ in kW/m², the pressure $p$ in bar and all else in SI units, the liquid film dries out at the quality $x$ where

$$q = C\, x^{-8} G^{-2.664} (1000 D)^{-0.56} e^{b p}$$

| Pressure | $C$ | $b$ |
| --- | --- | --- |
| 4.9 to 29.4 bar | 1.8447e8 | 0.1372 |
| 29.4 to 98 bar | 2.0048e10 | -0.0204 |
| 98 to 196 bar | 1.1853e12 | -0.0636 |

`Konkov_quality` solves this for $x$ and takes the lowest of the three laws. The source prints -0.00636 for the last $b$: with it the
quality at 98 bar would jump by a factor of two, with -0.0636 the laws meet within 2 %.

Against the 7949 measured dryout points of the data collection NUREG/KM-0011 inside the range of the correlation (round tubes, water, 4.9 to 196 bar,
200 to 5000 kg/(m² s), 4.5 to 25 mm, below 1200 kW/m², quality above 0.2, length above 50 diameters), with the upper limit of 0.9 of the region models:

| Heat flux used | Mean error of the quality | Scatter |
| --- | --- | --- |
| the measured one | -0.026 | 0.084 |
| 500 kW/m² for all, the default | -0.011 | 0.092 |

## Film condensation on a vertical plate

$$\alpha = 0.943 \left[\frac{g\, \rho_l (\rho_l - \rho_v)\, h'_{lv}\, \lambda_l^3}{\mu_l\, L\, (T_{sat} - T_{wall})}\right]^{1/4}, \qquad h'_{lv} = h_{lv} + 0.68\, c_{p,l} (T_{sat} - T_{wall})$$

The coefficient belongs to $T_{sat} - T_{wall}$, also for superheated vapor.

## Film state and regions of the heat transfer models

- The models take properties at the film state: the pressure and the composition of the fluid, at the mean of its
  temperature and that of the wall.
- If that mean is on the other side of saturation than the fluid, the film temperature is on the fluid's side of saturation, as far from it as the mean, but between 0.1 and 1.05 K. Against a film at saturation itself the
  coefficient of water is lower by up to 1.7 % (vapor, 70 bar), 4.9 % (150 bar) and 20 % (200 bar), and for liquid by up to 13 % at 200 bar. A mixture
  counts as vapor from a quality of 0.5 (in `Alphas_TwoPhase_5Region`, from the quality where the change to vapor begins).
- The limit fades out towards the critical pressure with the density ratio of liquid to vapor 1.05 K below and above saturation, from 2.4 (water: about 215 bar) to
  2.2 (about 219 bar). In between the density of the film still jumps, at a wall temperature that depends on the pressure; at higher pressure the film takes the mean
  temperature and the jump is where that passes saturation.
- `Alphas_TwoPhase_5Region` changes from liquid to boiling at qualities of -0.04 to 0 and from boiling to vapor at `x_CHF`, within `dx_CHF` = 0.1. The
  default of `x_CHF` is Kon'kov's quality for 500 kW/m², at most 0.9. On a wall colder than saturation vapor condenses ([condensation in a channel](../wall-heat-transfer-models/README.md#boiling-dryout-and-condensation-in-a-channel)). `x_CHF` acts as at most 1 - `dx_CHF`,
  so that boiling has ended at a quality of 1.

## Liquid metals

With the Peclet number $Pe = Re\,Pr$ and the pitch-to-diameter ratio $P/D$:

| Case | Nusselt number |
| --- | --- |
| Tube, constant wall temperature (Seban and Shimazaki) | $5 + 0.025\, Pe^{0.8}$ |
| Tube, constant heat flux (Lyon) | $7 + 0.025\, Pe^{0.8}$ |
| Rod bundle (Graber and Rieger) | $0.25 + 6.2\, P/D + (0.032\, P/D - 0.007)\, Pe^{0.8 - 0.024 P/D}$ |
| Rod bundle (Borishanskii, `Nu_Borishanskii`), the second term above $Pe$ = 200 | $24.15\, \log_{10}(-8.12 + 12.76\, P/D - 3.65\, (P/D)^2) + 0.0174\, (1 - e^{-6 (P/D - 1)}) (Pe - 200)^{0.9}$ |
| Rod bundle (Kazimi and Carelli, `Nu_FFTF`) | $4 + 0.16\, (P/D)^5 + 0.33\, (P/D)^{3.8} (Pe/100)^{0.86}$ |
| Rod bundle (Schad, `Nu_modifiedSchad`), $Pe$ at least 150 | $4.496\, (-16.15 + 24.96\, P/D - 8.55\, (P/D)^2) (Pe/150)^{0.3}$ |

In a pipe the rod bundle equations are the choices `Nu_LiquidMetal_Borishanskii`, `Nu_LiquidMetal_GraberRieger`, `Nu_LiquidMetal_FFTF` and `Nu_LiquidMetal_modifiedSchad` of
`Nus_SinglePhase_2Region_modelBased`; `Nu_PowerLaw` is $A\,Re^{\alpha} Pr^{\beta} + D$ with numbers of your own.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Chen_Boiling` | $F$, $S$ and the coefficient at steam qualities of 0 to 0.95 with fixed properties, also with reversed flow and a wall below saturation, and the coefficient of `Models.Alphas_TwoPhase_5Region` with water at 70 bar | matches the equations written out outside Modelica within 1e-4, and within 1 % for the model, whose water properties differ slightly from those of the reference (CoolProp) |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.EPRI_CriticalHeatFlux` | critical heat flux and quality with all factors off and on, 0.5 to 2 MW/m², and with all factors off down to 0.05 MW/m² | matches the correlation written out outside Modelica within 1e-5 |
| the same | 11 measured critical powers of a bundle of 2 x 2 rods at 12 to 13 MPa | at the measured power the critical heat flux is 1.10 times the local one, average of the tests |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.LiquidMetal_Nusselt` | the three liquid metal equations at Peclet numbers of 150 to 4000 | matches the equations written out outside Modelica within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.LiquidMetal_RodBundles` | `Nu_Borishanskii`, `Nu_FFTF` and `Nu_modifiedSchad` at Peclet numbers of 50 to 1000 and pitch-to-diameter ratios of 1.12 to 1.42 | matches the equations written out outside Modelica within 1e-6 |
| `TRANSFORMTest.Fluid.ClosureRelations.LiquidMetal_RodBundleModels` | the four rod bundle equations and a power law with a constant, picked in `Nus_SinglePhase_2Region_modelBased`, with sodium from rest to 5 m/s forward and 3 m/s backward | matches the equations written out outside Modelica within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Obsolete_Copies` | two older models of `Fluid.Pipes_Obsolete`: `Overall_Evaporation_smoothed` (liquid, boiling and vapor) and `GraberRieger` | matches the equations written out outside Modelica within 1 % and 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalQuality` | `Biasi_quality` for boiling lengths of 0.2 to 2.2 m where the low quality branch decides (70 and 120 bar, 3000 and 5000 kg/(m² s)) and of 1 to 11 m where the high quality branch decides, also below 300 kg/(m² s), where it holds alone; `Alphas_TwoPhase_5Region` with constant coefficients, also after dryout, its start of boiling and `x_CHF` of 0.3 and 0.9 | matches the published flux solved with the heat balance outside Modelica within 1e-3; the coefficient given for each region |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalQuality_Limits` | `Biasi_quality` for diameters of 2.1 to 13 mm and for a flow of 2000 to -2000 kg/(m² s); `EPRI_quality` and `EPRI_flux` without flow; `alpha_Groeneveld` (film boiling) from no steam to a quality of 0.2 | matches the published correlations written out outside Modelica, for Biasi solved with the heat balance, within 2e-4 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalHeatFlux_AboveSaturation` | `Groeneveld2006LUT` from a quality of 0.7 to 1.2, without factors, with the factors 1 and 6, and with factor 8 at -100 kg/(m² s) | the values of the look-up table at 0.7, 0.8, 0.9 and 1, read outside Modelica, times the factors, within 1e-6, and 0 above 1 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.DryoutQuality_Konkov` | `Konkov_quality` from 5 to 195 bar with 200 kW/m² and with the default heat flux, reversed flow | matches the correlation written out outside Modelica within 1e-4 |
| the same | 20 measured dryout points drawn at random from the 7949 above | mean error -0.027, root mean square 0.095 in quality |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Saturation` | water at 70 bar: heated liquid, cooled vapor and mixtures with a quality of 0.3 and 0.7 while the wall passes saturation, and water at 240 bar; `Alphas_TwoPhase_5Region` with a hot wall up to a quality of 0.95, and up to 1.1 with a cold wall and with the limit of 0.9; water from 200 to 220.5 bar; a mixture with a quality of 0.9 and a wall 0 to 0.03 K above saturation; R134a, liquid heated and vapor cooled past saturation and `Alphas_TwoPhase_5Region` with a given boiling coefficient | density of the film within 1e-3 of CoolProp, coefficients within 1.2 % of the equations written out outside Modelica; with R134a and the default after dryout within 3 % |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalHeatFlux_CorrectionFactors` | the factors 1 to 6 on the critical heat flux of the Groeneveld look-up table, for a hydraulic diameter of 1 to 31 mm, a mass flux of 3000 to -1500 kg/(m² s) and a steam quality of 0 to 0.8, beyond both ends of the diameter range and with a heated length below five diameters; the factors 5 and 6 also with the heater off | matches Table 3.3 of IAEA-TECDOC-1203 by hand within 1e-5; the value 1 below 2 mm is a choice of the library, the source gives none there. |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.CriticalHeatFlux_DownwardFlow` | factor 7 (orientation) for -200 kg/(m² s) in 15 mm and qualities of 0 to 1; the critical heat flux with factor 8 (slow downward flow) at 7 MPa and a quality of 0.1 for -500 to 500 kg/(m² s), and at 10 MPa and -100 kg/(m² s) for qualities of -0.2 to 1, without and with factor 7 | matches the equations above by hand, with the printed values of the look-up table, within 1e-5: factor 7 from 1 (no steam) over 0.173 at a quality of 0.1 to 0.698 at 1; 3.82 MW/m² at -300, 1.71 at -100 and 1.27 at -50 kg/(m² s) |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Condensation_Superheat` | film condensation of steam at 1 atm with 0 to 100 K of superheat, and with a wall 10 to 30 K below saturation | matches the equation written out outside Modelica within 1e-6 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Film_Composition` | film state of a hydrogen-nitrogen mixture whose composition changes, of humid air, and of water, each in two segments of different pressure, temperature and composition | densities of the gases match the ideal gas law within 1e-4; heat capacities and densities of water match CoolProp within 1e-3 |

The bundle is calculated as one channel with average conditions, which shows that the units are right, not how
accurate the correlation is. Not covered by a test: the sign of $1 - Y$ in $F_{nu}$ against the original EPRI
report, the join near dry steam, and the film near the critical pressure.

![Top: boiling coefficient against steam quality with its two parts; middle: predicted against measured critical rod power; bottom: Nusselt numbers of liquid metal against the Peclet number, with the reference points](figure.svg)

## References

- International Atomic Energy Agency. *Thermohydraulic Relationships for Advanced Water Cooled Reactors*. IAEA-TECDOC-1203, 2001 (Table 3.3, correction factors of the look-up table).
- Choi, Y.-J. *Update on RELAP5-3D CHF Geometry Correction Factors*. Idaho National Laboratory, 2016 (factors 7 and 8).
- NUREG/CR-2134, U.S. Nuclear Regulatory Commission (Biasi with the exponent below 10 mm, equation 4-52).
- Jauregui Chavez, V., Imke, U. and Sanchez-Espinoza, V. H. *Nuclear Engineering and Design* 388, 2022, 111631 (Biasi, equations 2 to 7).
- Koehler, W. and Hein, D. *Influence of the Wetting State of a Heated Surface on Heat Transfer and Pressure Loss in an Evaporator Tube*. NUREG/IA-0003, 1986 (Kon'kov, equation 3-2).
- U.S. Nuclear Regulatory Commission. NUREG/KM-0011, data file ML22264A009 (measured dryout points).
- Lienhard, J. H. V and Lienhard, J. H. IV. *A Heat Transfer Textbook*, 6th edition. Phlogiston Press, 2024 (condensation, equations 8.61 and 8.62b, with 0.9428 and $h_{lv}[1 + (0.683 - 0.228/Pr) Ja]$: up to 0.2 % less in the test).
- Incropera, F. P. and DeWitt, D. P. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007 (condensation, the form used).
- Chen, J. C. *A Correlation for Boiling Heat Transfer to Saturated Fluids in Convective Flow*. BNL 6672, 1962.
- Ganesan, V., Patel, R., Hartwig, J. and Mudawar, I. *Int. J. Heat Mass Transfer* 179, 2021, 121656 (fits of $F$ and $S$).
- Reddy, D. G. and Fighetti, C. F. *Parametric Study of CHF Data, Volume 2*. EPRI NP-2609, 1983.
- *Critical Heat Flux Phenomena at High Pressure and Low Mass Fluxes*. OSTI 1183661, 2014 (the EPRI correlation as used here, and the measured critical powers, Table 2-4).
- Pfrang, W. and Struwe, D. *Assessment of Correlations for Heat Transfer to the Coolant for Heavy Liquid Metal Cooled Core Designs*. FZKA 7352, 2007.
