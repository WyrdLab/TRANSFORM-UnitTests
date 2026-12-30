# Properties of gases, salts and liquid metals

This page covers fluid data in `TRANSFORM.Media` that are checked against published values: the thermal
conductivity of helium-xenon mixtures, constants and relations of some molten salts and liquid metals, the
property functions of heat transfer fluids, and functions of the base packages `PartialLinearFluid`, `PartialSimpleMedium_other` and
`TableBased` in `Interfaces.Fluids`, the heat stored by the liquids with constant properties, and the
states of the refrigerant R134a.

## Helium-xenon mixtures

`IdealGases.Common.Functions.thermalConductivity_HeXe` is the first-order kinetic theory of a binary mixture of
monatomic gases (Hirschfelder), times a factor for the higher orders (Singh), as set out in
NASA/CR-2006-214394. With $M$ in g/mol, $\sigma$ in angstrom and $T^* = T/(\varepsilon/k)$, for helium (1), xenon (2) and
the unlike pair (12):

$$\lambda_i = 0.083224\, \frac{\sqrt{T/M_i}}{\sigma_i^2\, \Omega(T_i^*)}, \qquad M_{12} = \frac{2 M_1 M_2}{M_1 + M_2}, \quad \sigma_{12} = \frac{\sigma_1 + \sigma_2}{2}, \quad \varepsilon_{12} = \sqrt{\varepsilon_1 \varepsilon_2}$$

$$\lambda = f\, \frac{1 + Z}{X + Y}, \qquad X = \frac{x_1^2}{\lambda_1} + \frac{2 x_1 x_2}{\lambda_{12}} + \frac{x_2^2}{\lambda_2}$$

$Y$ and $Z$ are the sums given in the report. The data are $\sigma$ = 2.576 and 4.055 angstrom and
$\varepsilon/k$ = 10.22 and 229 K. $\Omega$ is the relation of Neufeld; the tabulated ratios of collision integrals are replaced by
$A^* = 1.0805 + 0.0126 \ln T_{12}^*$ and $B^* = 1.095$, and Singh's table at 800 K by
$f = 1.00735 - 0.0823 x_1 + 0.1128 x_1/(x_1 + 0.2876)$, all within 0.6 %.

| Compared with | Range | Difference |
| --- | --- | --- |
| NASA/CR-2006-214394, Tables 4 to 6 | 20.183, 39.94 and 83.8 g/mol, 400 to 1200 K | within 0.4 % |
| Kestin et al., J. Phys. Chem. Ref. Data 13 (1984), Tables 15 to 17 | 25, 50 and 75 mol % helium, 300 to 1273 K | -3.7 to +1.5 % |
| the same | 2273 and 3273 K | -5 to -10 % |

The viscosity of the mixture is that of the Modelica Standard Library; for the same three mixtures from 400 to 1200 K it is within 5 %
of the first-order kinetic theory with the same data.

## Salts and liquid metals

| Fluid | Property | Value or relation (T in K, t in °C) | Source |
| --- | --- | --- | --- |
| NaF-ZrF4 (59.5-40.5) | heat capacity | 0.28 cal/(g K) = 1172 J/(kg K) | ORNL/TM-2006/69, Table 4 |
| NaF-NaBF4 (8-92) | viscosity, conductivity | $8.77 \cdot 10^{-5} \exp(2240/T)$ at 813 K; 0.40 W/(m K) at 621 °C | ORNL/TM-2006/69, Fig. 11 and Table 5 |
| NaCl-KCl-MgCl2 (30-20-50), option 1 | density | $2226 - 0.778\, t$ | BNL-627, 420 to 610 °C |
| KCl-MgCl2 (67-33) | conductivity | 0.40 W/(m K), constant: an estimate for 700 °C from the values of the pure salts; older measurements at 730-760 K are higher, 0.61-0.63 within 20 % | ORNL/TM-2006/69, Table 6 |
| Lead-lithium eutectic (15.7 % Li in atoms) | conductivity | $1.95 + 0.0195\, T$ at 743 K | Zinkle (1998) after Schulz, stated for Pb-17Li from 508 to 625 K: extrapolated |
| Lithium (`Utilities`) | density | $278.5 - 0.04657\, T + 274.6 (1 - T/3500)^{0.467}$ | Zinkle (1998) after Ohse, 455 to 1500 K |
| | heat capacity | $4754 - 0.925\, T + 2.91 \cdot 10^{-4}\, T^2$ | the same |
| | conductivity | $22.28 + 0.05\, T - 1.243 \cdot 10^{-5}\, T^2$ | the same |
| | viscosity | $\ln \eta = -4.164 - 0.6374 \ln T + 292.1/T$ | the same |
| Lithium | velocity of sound | 4554 m/s at the melting point | arXiv:1801.04879 |
| Lithium (`lithiumConstants`) | critical point | 3503 K, 38.42 MPa, 110.4 kg/m³ | IAEA-THPH, Table 3.10 |
| Sodium (`sodiumConstants`) | critical point; pressure at the triple point | 2503.7 K, 25.64 MPa, 219 kg/m³; $\ln p = 11.9463 - 12633.73/T - 0.4672 \ln T$ (MPa) | Fink and Leibowitz, ANL/RE-95/2 |

The acentric factors of lithium and sodium follow from the vapor pressure relations of the same two sources at 0.7 times the critical
temperature of the record. The dipole moment of a single atom is zero.

## Property functions compared with tables

The functions `cp_T`, `d_T`, `eta_T` and `lambda_T` of these fluids, calculated outside Modelica and compared with tables. The range is the one
in which the difference holds; the help page of each function says what happens outside it.

| Fluid | Compared with | Range | cp | density | viscosity | conductivity |
| --- | --- | --- | --- | --- | --- | --- |
| DOWTHERM A | Dow, form 176-01472 | 15 to 305 °C | 0.3 % | 1.1 % | 3 %, up to 405 °C | 0.1 % |
| Therminol 66 | Solutia, 1998 | 30 to 345 °C | 0.1 % | 0.1 % | 5 % | 0.8 % |
| NaK (22-78 % by mass) | IAEA-THPH, Table 3.20 | 283 to 783 K | 0.9 % | 0.5 % | 10 % | 0.2 % |
| Sodium | Fink and Leibowitz, ANL/RE-95/2 | 500 to 1200 K | 3.4 % | 0.3 % | 2.8 % | 3.9 % |
| Water at 15.5 MPa | IAPWS | 340 to 560 K; density and viscosity 300 to 600 K | 1.4 % | 0.2 % | 0.1 % | 0.4 % |
| Ethylene glycol with 50 % water | MEGlobal product guide, Figure 17 (density) and Figure 7 (viscosity) | -18 to 121 °C | see below | 0.05 % | 0.7 % | see below |

Heat capacity and conductivity of the glycol mixture are the equations of the MEGlobal product guide for 50 % by mass; the density, also by mass, is $\rho = 1074.6944 - 0.46739166\, t - 0.00177469\, t^2$ in kg/m³ with $t$ in °C.
The viscosity is $\eta = 10^{-3} \exp(-3.47509 + 691.856/(T - 148.398))$ Pa s, fitted to the supplier's data from 0 to 250 °F. CoolProp
gives the same within 2.4 % from -18 to 38 °C and up to 5.4 % more from 66 to 93 °C.

The functions of the salts repeat the relations of their sources, which their help pages name. Not compared with their source are the heat
capacity and conductivity of option 1 of NaCl-KCl-MgCl2.

## Linear liquids

With constant $c_p$, $\beta$ and $\kappa$ and the density $\rho_0$ at the reference state:

$$s = s_0 + c_p \frac{T - T_0}{T} - (p - p_0)\frac{\beta}{\rho_0}, \qquad T(p, s) = \frac{c_p T_0}{c_p - s + s_0 - (p - p_0)\beta/\rho_0}, \qquad c_v = c_p - \frac{T \beta^2 \rho_0}{\kappa \rho^2}$$

With `constantJacobian = true`, $c_v$ is taken at $T_0$ and $\rho_0$. `heatCapacity_cp` and `heatCapacity_cv` of `PartialMedium` are short names of the functions for $c_p$ and $c_v$. The temperature follows from the enthalpy by

$$T(p, h) = T_0 + \frac{1}{c_p}\left(h - h_0 - (p - p_0)\frac{1 - \beta T_0}{\rho_0}\right)$$

The density is $\rho = \rho_0 (1 + \kappa (p - p_0) - \beta (T - T_0))$ and $u = h - p/\rho$, so the derivatives are

$$\left(\frac{\partial \rho}{\partial T}\right)_p = -\beta \rho_0, \qquad \left(\frac{\partial \rho}{\partial p}\right)_T = \kappa \rho_0, \qquad \left(\frac{\partial \rho}{\partial h}\right)_p = -\frac{\beta \rho_0}{c_p}, \qquad \left(\frac{\partial \rho}{\partial p}\right)_h = \kappa \rho_0 + \frac{\beta (1 - \beta T_0)}{c_p}$$

The functions for the expansion coefficient and the compressibility return $\beta \rho_0/\rho$ and $\kappa \rho_0/\rho$. The velocity of sound and the isentropic exponent are

$$a = \left(\kappa \rho_0 - \frac{T}{c_p}\left(\frac{\beta \rho_0}{\rho}\right)^2\right)^{-1/2}, \qquad \gamma = \frac{\rho\, a^2}{p}$$

`LinearWaterHot_pT` has $\kappa$ = 1.79e-9 1/Pa, that of water at 550 K and 15.5 MPa.

## Liquids with constant properties

Sodium, FLiBe, NaF-NaBF4, lead-lithium and lithium in `ConstantPropertyLiquid...` are built on `PartialSimpleMedium` of the Modelica Standard Library:

$$\rho = \mathrm{const}, \qquad h = c_p (T - T_0), \qquad u = c_v (T - T_0), \qquad c_v = c_p$$

A liquid of constant density has equal heat capacities, so a volume $V$ with heat $Q$ and inflow follows $\rho V c_p\, dT/dt = Q + \dot m c_p (T_{in} - T)$.

## Liquids defined by tables

`TableBased` fits polynomials to tables of the density and the heat capacity. Then

$$h(p, T) = h_0 + \int_{T_0}^{T} c_p\, dT + \frac{p - p_0}{\rho}\left(1 + \frac{T}{\rho}\frac{d\rho}{dT}\right), \qquad s(T) = s_0 + \int_{T_0}^{T} \frac{c_p}{T}\, dT$$

The term with $p$ belongs to $h$ only with `enthalpyOfT = false`; by default $h$ depends on $T$ alone. The internal energy is $h(p_0, T) - p_0/\rho$, a function of $T$ alone, unless `singleState = false`; then it is $h - p/\rho$. The function `h_pT` leaves the bracket out unless `densityOfT = true`. For the entropy the polynomial $c_p$ is divided by $T = t - t_z$, where $t$ is the temperature of the tables and $t_z$ is 0, or
-273.15 for tables in degrees Celsius:

$$c_p(t) = (t - t_z)\, q(t) + r, \qquad s = s_0 + \int_{t_0}^{t} q\, dt + r \ln\frac{T}{T_0}$$

The molar mass is a constant of the medium; a single substance has no independent mass fraction. Engine oil has no molar mass, as its composition is not set.

## Liquids with straight lines

`PartialSimpleMedium_other` gives each property as $a T + b$, with the time derivative $a\, dT/dt$. With $c_p = a T + b$ and $c_0 = a T_0 + b$:

$$h = \frac{a}{2}(T^2 - T_0^2) + b (T - T_0), \qquad s = a (T - T_0) + b \ln\frac{T}{T_0}, \qquad u = h, \qquad T(h) = T_0 + \frac{2 h}{c_0 + \sqrt{c_0^2 + 2 a h}}$$

$T(s)$ is found by iteration. The expansion coefficient is $-a_\rho/\rho$, with the slope $a_\rho$ of the density. The terms with $p/\rho$ are left out of $h$ and of $u$: the volumes leave out the work $p\, dV/dt$ for a liquid whose
state does not depend on the pressure, so a volume that is filled with liquid of its own temperature keeps that temperature.

## Collected properties

`Media.BaseProperties1Phase` and `BaseProperties2Phase` collect the properties of a state. The second one also has those of the saturated liquid ($l$) and vapor ($v$) at the same pressure, the quality
$x = (h - h_l)/(h_v - h_l)$, the void fraction $\alpha$ of the chosen model and the density $\alpha \rho_v + (1 - \alpha) \rho_l$. With the slip ratio $S$

$$\alpha = \frac{x\,\rho_l}{x\,\rho_l + S\,(1 - x)\,\rho_v}$$

## Water, carbon dioxide, helium, nitrogen and hydrogen

`Water_ph`, `CarbonDioxide_ph`, `Helium_ph`, `Nitrogen_ph`, `Hydrogen_ph` and `ParaHydrogen_ph` read temperature, density, entropy, viscosity and thermal conductivity from tables over pressure and specific enthalpy. The tables are cubic splines through values of CoolProp; the help of each package names its equations. There is one table on each side of the boiling line, below the critical pressure $p_c$ and above it. Carbon dioxide has one more for gas below 5.3 bar, which ends 0.2 to 0.5 K above the temperature at which solid forms. With the enthalpy $h_e(p)$ of the boiling line (above $p_c$ that at the critical entropy), $h_f(p)$ at the far end and a constant $a$ between 2.5 and 9 for each side, the coordinates are

$$u = \left|\ln\frac{p}{p_c}\right|^{1/3}, \qquad x = \frac{1}{a}\ln\left(1 + (e^a - 1)\,\frac{h - h_e(p)}{h_f(p) - h_e(p)}\right)$$

so that no spline crosses the boiling line and the points lie close together at it and at the critical point. The derivatives of density are those of the splines. A mixture follows from the two sides of the boiling line. States from other pairs of variables are found with Newton's method. The time derivatives of temperature, density and entropy use the splines, those of the other properties a small difference in pressure and enthalpy.

The table of water starts at -1 °C at all pressures, so that 0 °C lies inside; at low pressure the liquid is there a little below its freezing point. It begins at 620 Pa and the medium at 1000 Pa: in the last interval of the pressure the splines are not exact enough for the compressibility of cold water. Near that end the compressibility of cold liquid stays the least exact value: the rounding of the stored numbers shows in it, because it is a small difference of large terms. The speed of sound of cold liquid is up to 10 % off at 0.01 bar, 2 % above 0.03 bar and 0.13 % above 1 bar (the slope of density over pressure 23 %, 4 % and 0.3 %), while the density itself is right to 1e-8. For the other five fluids the speed of sound is within 1 % of CoolProp away from the critical point, and within 3 % in cold liquid at the critical pressure and for helium at its freezing line. Its source is the scientific formulation of water, IAPWS-95. `Modelica.Media.Water.StandardWater` has the industrial formulation, IAPWS-IF97. Both, calculated outside Modelica at the same pressure and temperature:

| Region | Largest difference in density | Specific enthalpy | Heat capacity | 99 % of the states |
| --- | --- | --- | --- | --- |
| Liquid below 220.64 bar | 0.012 % | 0.24 kJ/kg | 0.4 % | 0.002 %, 0.23 kJ/kg, 0.11 % |
| Steam up to 1073 K, below 220.64 bar | 0.03 % | 0.40 kJ/kg | 0.5 % | 0.010 %, 0.32 kJ/kg, 0.10 % |
| Steam, 1073 to 2273 K, up to 100 bar | 0.003 % | 0.16 kJ/kg | 0.07 % | 0.002 %, 0.13 kJ/kg, 0.06 % |
| 220.64 to 1000 bar, up to 1073 K | 0.24 % | 1.9 kJ/kg | 4.9 % | 0.037 %, 0.40 kJ/kg, 0.36 % |
| Near the critical point: 188 to 254 bar and 617 to 677 K, left out above | 1.9 % | 11 kJ/kg | 5.2 % | 0.72 %, 4.1 kJ/kg, 4.1 % |

The grid has 320 pressures from 0.01 bar on and 330 temperatures up to 1073 K, with 60 more above. The conductivity of `StandardWater` comes from an older formula; for steam at 70 bar it lies about 2 % below that of the tables at 610 to 660 K.

The tables themselves, read with the C code of the library at 62 000 states between 0.01 and 1000 bar, differ from CoolProp by at most 0.0014 K, 0.0007 % in density, 0.05 % in viscosity, 0.12 % in conductivity (0.3 % near the critical point) and 0.03 % in heat capacity.

Where boiling starts and ends, the slopes of temperature and density over the enthalpy jump. A solver can stay at such a kink for thousands of steps when a volume moves slowly along it. The kink is rounded: with $u = h - h_e$ and $S = (u + w)^2/(4w)$, a property for $|u| < w$ is

$$y(h) = y_1(h_e + u - S) + y_2(h_e + S) - y(h_e)$$

with $y_1$ on the side of smaller enthalpy and $y_2$ on the other. The derivatives are exactly those of the value. The change is largest at the kink, where one side is taken $w/4$ further. Where boiling ends $w$ is 10 J/kg. Where it starts, a little heat makes much vapor at low pressure, so $w$ follows from the largest relative change of the density, $\varepsilon$ = 0.0005:

$$\frac{1}{w} = \frac{1}{10\ \mathrm{J/kg}} + \frac{v_v - v_l}{4\,\varepsilon\,v_l\,(h_v - h_l)}$$

For water this is 9 J/kg at 40 bar, 2 J/kg at 1 bar and 0.04 J/kg at 0.01 bar. The temperature changes by 0.0014 K at most. Within 0.005 % of the critical pressure the properties are straight lines in the pressure between both sides.

Two parts of the equations for helium are calculated when the tables are made. Between 100 and 110 K the viscosity goes over linearly from the formula for low temperatures to that for high ones (NIST Technical Note 1334). Next to the critical point, where $W = (\Delta T/0.2)^2 + (\Delta\rho/0.25)^2 < 1$ with the relative distances $\Delta T$ and $\Delta\rho$ from it, the conductivity of Hands and Arp uses the compressibility of the scaled equation of state

$$x = \frac{\Delta T}{\Delta\rho^{1/\beta}}, \qquad h(x) = E_1\left(1 + \frac{x}{x_0}\right)\left[1 + E_2\left(1 + \frac{x}{x_0}\right)^{2\beta}\right]^{(\gamma - 1)/(2\beta)}$$

With them, conductivity and viscosity agree with the NIST Chemistry WebBook within 0.001 % at 1129 states, 59 of them in this region. Below the critical temperature and up to 0.06 K above it the WebBook gives no conductivity there.

## R134a

`R134a_ph` solves the equation of state of Tillner-Roth and Baehr, $p(\rho, T)$, for the density with Newton's method. Below the critical temperature the equation has further solutions between liquid and vapor, which are no states of the fluid. For a liquid
the pressure rises ever faster with density, so an iteration that starts at a density above the one sought comes down to it and cannot pass into that range. The time derivatives follow from the derivatives of the equation of state, $\dot\rho = (\dot p - p_T \dot T)/p_\rho$ and $\dot h = h_\rho \dot\rho + h_T \dot T$. A state is liquid for $T \le T_{sat}(p)$ and vapor above. The enthalpy of the liquid is kept 0.01 J/kg
below that of the saturated liquid and that of the vapor 0.01 J/kg above that of the saturated vapor, so that a state at the boiling point counts as one phase.

## Vapor pressure and diffusion

The vapor pressure of Therminol 66 is $1000 \exp(17.6371 - 9094.51/(\vartheta + 340))$ Pa with $\vartheta$ in °C. `PowerLawTemperature` gives a diffusion coefficient $D = D_0 T^n$; its data for tritium
fluoride in FLiBe are $D_0$ = 6.4854e-26 m²/s and $n$ = 5.7227 (Stempien, 2015, eq. 2.15).

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Media.Fluids.HeliumXenon_Conductivity` | conductivity of three mixtures from 400 to 1200 K and of the pure gases at 300 and 500 K; critical pressure of xenon; viscosity of a mixture | mixtures within 0.3 % of the NASA tables, pure gases within 2 % of CoolProp |
| `TRANSFORMTest.Media.Fluids.Salts_Sources` | enthalpy of NaF-ZrF4, conductivity of lead-lithium, viscosity and conductivity of NaF-NaBF4, density of NaCl-KCl-MgCl2 | within 0.25 % of the sources above |
| `TRANSFORMTest.Media.Fluids.KClMgCl2_Conductivity` | conductivity and Prandtl number of KCl-MgCl2 from 500 to 800 °C | equal to the source; Prandtl number within 1e-4 by hand |
| `TRANSFORMTest.Media.Fluids.LiquidMetals_Sources` | density, heat capacity, viscosity and conductivity of lithium at 523 and 723 K; velocity of sound, molar mass and constants | lithium within 1.3 % of a second source, IAEA-THPH, Table 3.13 |
| `TRANSFORMTest.Media.Fluids.LinearFluid_EntropyAndCv` | sodium and FLiNaK from 600 to 1000 K at 50 bar: temperature to entropy and back, and $c_v$ | round trip within 1e-6, $c_v$ within 1e-5 of the equation by hand |
| `TRANSFORMTest.Media.Fluids.LinearFluid_TemperatureFunctions` | sodium and FLiNaK at 50 bar: temperature from enthalpy and from entropy | within 1e-5 of the equations by hand |
| `TRANSFORMTest.Media.Fluids.LinearFluid_DensityDerivatives` | FLiNaK at 200 bar from 700 to 1100 K: the four derivatives of the density and the internal energy; a tank that is heated and filled at constant pressure | within 1e-5 of differences of the density equation and of $h - p/\rho$; tank within 1e-4 of the energy balance by hand |
| `TRANSFORMTest.Media.Fluids.LinearFluid_VelocityOfSound` | FLiNaK at 200 bar from 700 to 1100 K: expansion coefficient, compressibility, velocity of sound, $c_v$ and isentropic exponent | within 1e-5 of differences of the density equation and the thermodynamic relations |
| `TRANSFORMTest.Media.Fluids.ConstantLiquids_StoredHeat` | heated volumes of sodium, FLiBe, NaF-NaBF4 and lead-lithium with constant properties, and a volume of FLiBe that cooler FLiBe flows through | within 1e-5 of the energy balance by hand |
| `TRANSFORMTest.Media.Fluids.ConstantLiquids_DefaultStart` | volumes of three of these liquids that set no start temperature start at 950, 813 and 743 K, where the constants are taken | within 1e-5 by hand |
| `TRANSFORMTest.Media.Fluids.HeatCapacity_ShortNames` | `heatCapacity_cp` and `heatCapacity_cv` for sodium from 500 to 1000 K and FLiNaK from 1100 down to 800 K at 30 bar | within 1e-6 of the equations by hand |
| `TRANSFORMTest.Media.Fluids.SimpleMedium_LinearProperties` | nine property functions of `PartialSimpleMedium_other` | within 1e-5 of the straight lines by hand |
| `TRANSFORMTest.Media.Fluids.TableBased_States` | states from temperature, enthalpy and entropy, and the enthalpy, of a liquid with cp = 1000 + 2 T and density 1300 - T; density, enthalpy and its time derivative for Therminol 66 from 100 to 300 °C | within 1e-5 by hand; Therminol 66 within 0.2 % of the supplier's data |
| `TRANSFORMTest.Media.Fluids.TableBased_PressureEnthalpy` | the same liquid with `enthalpyOfT = false` at 300 bar: enthalpy, internal energy at the reference pressure and at that of the state, temperature from the enthalpy; a stirred volume at 5 bar that warmer liquid flows through | properties within 1e-6 by hand; temperature of the volume within 0.004 K of the balances with $u = h - p/\rho$ |
| `TRANSFORMTest.Media.Fluids.TableBased_Entropy` | tables in degrees Celsius: entropy rise of Therminol 66; entropy, its time derivative and temperature from entropy with a heat capacity of the third degree; `invertTemp` | within 1e-5 of a numerical integral; Therminol 66 within 0.2 % of the integral of the supplier's equation |
| `TRANSFORMTest.Media.Fluids.SimpleMedium_Derivatives` | 1 m³ of sodium at 600 K heated with 1 W/kg for 1000 s; the seven functions for time derivatives; the derivatives of heat capacity and conductivity that the tool finds | temperature rise of 0.774 K within 1e-4 of the energy balance by hand |
| `TRANSFORMTest.Media.Fluids.SimpleMedium_States` | enthalpy, entropy, internal energy and the way back to the temperature, for sodium and for a liquid with cp = 1000 + 2 T | within 1e-5 by hand |
| `TRANSFORMTest.Media.Fluids.EthyleneGlycol_Density` | density from -18 to 121 °C, from the function and from the medium with its straight line | function within 0.05 % of the supplier's data; medium within 0.3 % up to 38 °C and 2 % at 121 °C |
| `TRANSFORMTest.Media.Fluids.EthyleneGlycol_Viscosity` | viscosity from -18 to 121 °C | within 0.8 % of the supplier's data |
| `TRANSFORMTest.Media.Fluids.LinearMedia_Sources` | density and Prandtl number of 16 linear liquids over 60 K, and of four other sodium and Therminol 66 media | density within 0.5 % of the sources (glycol 0.8 %; hot water 0.5 % at 550 K and 4.5 % at 580 K, not compared at 610 K, where its straight line is 12.3 % high), Prandtl number within 1 % (solar salt 5.5 % at 450 °C and 3 % above 480 °C, constant sodium 5 %); for glycol, sodium and water the Prandtl number is only locked against change |
| `TRANSFORMTest.Media.Fluids.OilViscosity_Tables` | viscosity of `LinearDOWTHERM_A_95C` from 15 to 405 °C, `TableBasedTherminol66` from 0 to 380 °C and `EngineOilUnused` from 260 to 400 K, `Lithium_Incompressible` from 455 to 1500 K and `Sodium_Incompressible` from 400 to 1500 K | within 3.5 %, 3.5 % and 1.5 % of the tables of the suppliers and of Bejan |
| `TRANSFORMTest.Media.Fluids.HotWater_Properties` | density and viscosity of water at 15.5 MPa from 300 to 600 K; density of `LinearWaterHot_pT` at 550 K from 10 to 22 MPa | within 0.2 % and 0.1 % of IAPWS; within 0.05 % |
| `TRANSFORMTest.Media.Fluids.Water_States` | Water: density of steam at 1 bar to 2250 K, density from liquid to steam at 10 bar, density and velocity of sound at 250 bar, viscosity and conductivity at 500 bar, an ideal turbine from 100 to 0.05 bar, density of liquid from 0 to 20 °C | CoolProp: densities, velocity of sound and enthalpy within 0.002 %, viscosity 0.1 %, conductivity 0.02 %; liquid 0.0001 % |
| `TRANSFORMTest.Media.Fluids.Water_StandardWater` | Water at 1, 155 and 300 bar from liquid to steam, minus `Modelica.Media.Water.StandardWater` at the same pressure and enthalpy | at the times compared: temperature within 0.2 K, density 0.05 %, entropy 0.3 J/(kg K), viscosity 0.5 %, conductivity 2.5 % |
| `TRANSFORMTest.Media.Fluids.Water_HeatedAndCooled` | Water of 20, 322 and 600 kg/m³ in closed vessels, heated from a mixture and cooled back to it: all liquid evaporates, the critical point is passed, the vapor disappears | CoolProp from density and energy: pressure within 0.03 %, temperature 0.003 % |
| `TRANSFORMTest.Media.Fluids.Water_Derivatives` | Water: the time derivatives of temperature, entropy, enthalpy from pressure and temperature, a mixture from density and temperature, density of saturated steam, viscosity and conductivity, integrated again | CoolProp, within 0.002 % |
| `TRANSFORMTest.Media.Fluids.Water_SaturationAndLimits` | Water: surface tension, boiling pressure and density of boiling liquid from 280 to 640 K; both ends of the range | IAPWS R1-76 and CoolProp, within 0.002 % |
| `TRANSFORMTest.Media.Fluids.Water_Edges` | Water: derivative of the density across the start of boiling at 40 bar; density across the critical pressure and pressure and enthalpy of cold liquid across its density maximum, from their integrated time derivatives; pressure of liquid below 273.35 K from its density; isentropic exponent and heat capacity of a mixture; pressure in a closed vessel with cold liquid; density of just boiling liquid at 1 to 10 kPa, from its temperature and back from density and temperature; pressure at 517 bar and 755 K from density and temperature | CoolProp, and for the start of boiling the straight line between its two slopes: density within 0.002 %, derivative 0.01 kg/m³ per kJ/kg, pressures 0.1 bar at 105 and 517 bar, 0.25 kPa at 4 to 100 kPa and 5 Pa in the vessel; density in the vacuum 0.1 % |
| `TRANSFORMTest.Media.Fluids.Water_HighPressure` | Water: density from pressure and temperature 10 mK above, 5 mK below and 1 K above saturation from 165 to 205 bar, at 350 °C from 170 to 970 bar, at 185 bar from liquid to steam and at 725 bar from 625 to 865 K | CoolProp, within 0.05 % |
| `TRANSFORMTest.Fluid.Pipes.Boiling_WaterFromTables` | Water at 70 bar in a heated pipe from liquid to steam and in a cooled one from steam to liquid | the same pipes with `StandardWater`: outlets within 0.2 K, walls 0.5 K, 5 K at the hot end (880 K) |
| `TRANSFORMTest.Media.Fluids.CarbonDioxide_States` | Carbon dioxide: density of gas at 1 bar from 196 K on, density at 40 bar from liquid to vapor, density and velocity of sound at 80 bar from 295 to 325 K, viscosity at 250 bar, an ideal compressor from 80 bar and 306 K to 250 bar | CoolProp, within 0.001 % for the first two densities and the enthalpy and 0.01 % for the others |
| `TRANSFORMTest.Media.Fluids.CarbonDioxide_Derivatives` | Carbon dioxide: the time derivatives of temperature, entropy, enthalpy from pressure and temperature, saturation values, viscosity, conductivity and velocity of sound, integrated again | CoolProp, within 0.001 %; the conductivity and the velocity of sound within 0.01 % |
| `TRANSFORMTest.Media.Fluids.CarbonDioxide_HeatedVessel` | Carbon dioxide of 600 kg/m³ in a closed vessel, heated from a mixture at 250 K to 315 K: pressure, temperature, density and entropy | CoolProp from density and energy, within 0.01 %; the density stays within 0.001 % |
| `TRANSFORMTest.Media.Fluids.Helium_States` | Helium: density of gas at 1 bar, density from liquid to vapor at 1.5 bar, density and velocity of sound above the critical pressure, viscosity and conductivity at 100 bar, an ideal compressor from 1.2 bar and 5 K to 6 bar; viscosity from 95 to 115 K; conductivity at 5.4 K from 2 to 4 bar | CoolProp: densities, velocity of sound and enthalpy within 0.001 %, viscosity 0.2 %, conductivity 0.001 %; the last two NIST Chemistry WebBook, within 0.2 % and 0.005 % |
| `TRANSFORMTest.Media.Fluids.Nitrogen_States` | Nitrogen: density of gas at 1 bar, density from liquid to vapor at 10 bar, density and velocity of sound above the critical pressure, viscosity and conductivity at 100 bar, an ideal compressor from 1 to 10 bar | CoolProp: densities, velocity of sound and enthalpy within 0.001 %, viscosity 0.001 %, conductivity 0.1 % |
| `TRANSFORMTest.Media.Fluids.Hydrogen_States` | Hydrogen: density of gas at 1 bar, density from liquid to vapor at 5 bar, density and velocity of sound above the critical pressure, viscosity and conductivity at 100 bar, an ideal compressor from 20 to 400 bar | CoolProp: densities, velocity of sound and enthalpy within 0.001 %, viscosity 0.001 %, conductivity 0.01 % |
| `TRANSFORMTest.Media.Fluids.ParaHydrogen_States` | Parahydrogen: density of gas at 1 bar, density from liquid to vapor at 5 bar, density and velocity of sound above the critical pressure, viscosity and conductivity at 100 bar, an ideal pump from 1.2 to 100 bar | CoolProp: densities, velocity of sound and enthalpy within 0.001 %, viscosity 0.001 %, conductivity 0.01 % |
| `TRANSFORMTest.Media.Fluids.Cryogens_HeatedVessel` | the four fluids in closed vessels, heated from a mixture to above the critical point: pressure and temperature | CoolProp from density and energy, within 0.002 % |
| `TRANSFORMTest.Media.Fluids.Cryogens_Derivatives` | time derivatives of pressure and enthalpy from density and temperature (carbon dioxide gas, helium above its critical pressure, a mixture of nitrogen) and of the slopes of hydrogen's saturation densities, integrated again | CoolProp, within 0.001 % |
| `TRANSFORMTest.Media.Fluids.Cryogens_Saturation` | the four fluids from the cold to near the critical point: surface tension, density of an ideal gas at the boiling pressure over that of the liquid | CoolProp, within 0.04 % |
| `TRANSFORMTest.Media.Fluids.FluidTables_Edges` | liquid carbon dioxide at 5.3 bar, the lowest pressure with liquid, from density and temperature; a surface tension with negative terms up to the critical temperature | CoolProp, within 0.0005 kJ/kg; the correlation calculated by hand |
| `TRANSFORMTest.Media.Fluids.Cryogens_Limits` | the four fluids from 2 to 400 bar: lowest specific enthalpy, mean heat capacity from 300 K to the highest | CoolProp at the temperature of the cold end, within 0.02 % |
| `TRANSFORMTest.Media.Fluids.R134a_PressureTemperature` | R134a from pressure and temperature: density, enthalpy and heat capacity at 8 bar through the boiling point; density of liquid at 39.5 bar up to 1 K below it; density of liquid through the critical pressure; heat capacity exactly at the boiling point; time derivatives of density and enthalpy for a changing pressure and temperature | within 1e-5 of CoolProp, the time derivatives within 1e-4 of its differences |
| `TRANSFORMTest.Media.Fluids.R134a_StoredPhase` | R134a of 8 bar from pressure and enthalpy, 200 to 450 kJ/kg: the stored phase by default and with `smoothModel = true` | 1 for liquid and vapor and 2 between the enthalpies of saturated liquid and vapor (243.6 and 415.5 kJ/kg, CoolProp); 0, not known, with `smoothModel = true`; the same density |
| `TRANSFORMTest.Media.Fluids.R134a_EntropyAndCriticalPoint` | R134a: liquid of 35 bar from its entropy, an ideal compressor from 2 bar and 268 K to 4 to 12 bar, the derivatives of density by enthalpy and by pressure at 40.57 bar, and the time derivatives of the outlet enthalpy and of the entropy | Temperature, enthalpy and derivatives of CoolProp |
| `TRANSFORMTest.Media.Fluids.MolarMasses` | molar masses of seven mixtures | within 0.2 % of the sums over the composition |
| `TRANSFORMTest.Media.Fluids.TableBased_MolarMass` | `molarMass` of sodium, lithium and Therminol 66, molar mass and gas constant in `BaseProperties`, `massFraction` of sodium, lithium and engine oil | standard atomic masses within 2e-4, the supplier's 252 g/mol |
| `TRANSFORMTest.Media.BaseProperties_Water` | `BaseProperties1Phase` for water at 150 bar and 320 to 520 K; `BaseProperties2Phase` for water at 70 bar from liquid to steam with a slip ratio of 2.5 | CoolProp and the equations above: enthalpy, density, quality and void fraction within 1e-5, heat capacity 5e-5, temperature 1e-4, viscosity 0.5 %, conductivity 1 %; viscosity at 70 bar, also of mixtures, within 1e-3 of the IAPWS equation of 1985, written out outside Modelica |
| `TRANSFORMTest.Media.Saturation_PowerLaw` | saturated water from 5 to 125 bar; vapor pressure of Therminol 66 from 150 to 350 °C; `PowerLawTemperature` with its data and with own coefficients | water: CoolProp within 1e-6, heat capacity 5e-4, viscosity 1 %, conductivity 2 %; Therminol 66 within 1.5 % of the supplier's table; diffusion by hand within 1e-6 |

Not covered by a test: the acentric factors, the message for a wrong `option` of NaCl-KCl-MgCl2 (it stops the run), and the comparison of the property functions with tables above.
