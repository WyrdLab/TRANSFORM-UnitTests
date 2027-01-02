# Reactor kinetics, fission products and fuel pins

`TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased` balances the precursors itself, `PointKinetics_L1_atomBased_external` leaves
them to the fluid volumes. `Reactivity.FissionProducts` and `Reactivity.FissionProducts_externalBalance_withTritium` give the amounts or
sources of fission products and tritium, and their reactivity. `CoreSubchannels` puts the kinetics together with coolant channels and the pins of
`FuelModels`. The models of `SparseMatrix` do the same with one list of isotopes that contains the fuel.

## Point kinetics

With the fission power $Q$, the reactivity $\rho$, the generation time $\Lambda$ and precursor groups with the fractions $\beta_j$ and decay
constants $\lambda_j$:

$$\frac{dQ}{dt} = \frac{\rho - \beta}{\Lambda}\,Q + \sum_j \lambda_j C_j, \qquad \frac{dC_j}{dt} = \frac{\beta_j}{\Lambda}\,Q - \lambda_j C_j$$

After a step of $\rho$ from a steady state the power is a sum of exponentials,

$$\frac{Q}{Q_0} = \sum_{k=1}^{7} A_k e^{\omega_k t}, \qquad A_k = \frac{\Lambda + \sum_j \frac{\beta_j}{\omega_k + \lambda_j}}{\Lambda + \sum_j \frac{\beta_j \lambda_j}{(\omega_k + \lambda_j)^2}}$$

where the $\omega_k$ are the roots of the inhour equation. Its usual form needs $\beta = \sum_j \beta_j$. The six fractions of the TRACE default
add up to 0.999999 $\beta$, so the reference uses the form

$$\rho = \beta + \omega \Lambda - \sum_j \frac{\beta_j \lambda_j}{\omega + \lambda_j}$$

| $Q/Q_0$ | 1 s | 10 s |
| --- | --- | --- |
| $\rho$ = +0.0025 | 1.978396 | 5.641593 |
| $\rho$ = -0.005 | 0.494811 | 0.289385 |

With fuel that flows, a delayed neutron from the volume $i$ counts with the weight $g_i$. It follows from the worth $I_i$ of a neutron born there (`SF_importance`) and the fission neutrons $S_k$ of each volume, the power of the volume
over its energy per fission neutron:

$$g_i = \frac{I_i \sum_k S_k}{\sum_k I_k S_k}$$

The reactivity of absorbers in the volume counts with the same weight. While the fuel stands still, the weights change nothing for the delayed neutrons: $\sum_i g_i S_i = \sum_i S_i$. The test starts the flow after 5 s. Until then the reactivity is 0: the volumes hold xenon-135, and `rho_input` makes up for it. The core is three mixed volumes (2, 3 and 1.5 s; 20, 50 and 30 % of the power), the rest of the circuit one of 10 s. The reference
counts neutrons with their worth and precursors in atoms:

| $Q/Q_0$ | Worth | 2.5 s | 6 s | 10 s | 40 s |
| --- | --- | --- | --- | --- | --- |
| `PointKinetics_L1_atomBased_external` | 0.4, 1.6, 0.7 | 0.999998 | 0.849775 | 0.434894 | 0.112603 |
| `..._sparseMatrix`, with energy from captures | 3, 8, 2 | 1.000325 | 0.828500 | 0.411332 | 0.112519 |
| the first model with a steady balance, $\rho$ = -0.01 and a neutron source | 2, 8, 3.5 | 0.474476 | 0.413535 | 0.251384 | 0.125252 |

Below critical a neutron source holds the power at $Q = Q_{ext}/(-\rho)$. With a source of 1 mW and $\rho$ = -0.05 this is 20 mW. The reference for the fall to this level, two days there and the
rise with $\rho$ = +0.001 is the matrix exponential of the equations.

With feedbacks $\alpha_f$, $\alpha_c$, $\alpha_{in}$ of fuel, coolant and inlet, a core settles where $\rho = 0$. With the temperature differences $\Delta T_f$ of the fuel above the coolant and $\Delta T_c$ along the coolant at
nominal power, the power $P$ at the flow $F$, both over their nominal values, follows from

$$0 = A\,(P-1) + B\,(P/F - 1) + C\,\Delta T_{in} + \rho_{input}, \qquad A = \alpha_f \Delta T_f, \quad B = (\alpha_f+\alpha_c)\,\Delta T_c/2, \quad C = \alpha_f+\alpha_c+\alpha_{in}$$

| Change | $P$ |
| --- | --- |
| Flow falls to 40 % | 0.76923 |
| Inlet 30 K warmer | 0.68 |
| Reactivity of 0.0008 added | 1.71111 |

## Decay heat of the standard

`decayHeat_94_ANS` holds the 23 terms $\alpha_{kn} e^{-\lambda_{kn} t}$ of ANSI/ANS-5.1 for each isotope $k$. The share of the fission power in the group $kn$ is $x_k (\alpha_{kn}/\lambda_{kn})/w_f$ with the energy $w_f$ of a fission without its decay heat. The terms
for U-235 and Pu-239 are those of LA-7452-MS, Tables XI and XII. Those for U-238 and Pu-241, and the energies of a fission, are those of the reactor code VSOP; for U-238 a second program has the same terms. From 1 to 100 years after a fission the long-lived terms
of the 2014 edition (NRC Regulatory Guide 3.54, Table 1) give 9 % less for U-238 at 1 year, 2.5 % less at 10 and 2 % more at 100, and for Pu-241 within 5 % the same.

The sum over all fission products with the independent yields and decay data of ENDF/B-VIII.0 is an independent check. Heat after one fission times the time, in MeV:

| $t$ | U-235, record | ENDF | U-238, record | ENDF | Pu-239, record | ENDF | Pu-241, record | ENDF |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 s | 0.7123 | 0.7014 | 1.3152 | 1.4024 | 0.5286 | 0.5003 | 0.8502 | 0.8357 |
| 10 s | 1.5121 | 1.3942 | 1.8383 | 1.9720 | 1.1027 | 1.0547 | 1.5160 | 1.4818 |
| 100 s | 1.2947 | 1.2222 | 1.5506 | 1.4044 | 1.0804 | 1.0449 | 1.3074 | 1.2837 |
| 1000 s | 0.9588 | 0.9229 | 0.9273 | 0.9387 | 0.9505 | 0.8912 | 0.9559 | 0.9323 |
| 1e4 s | 0.5897 | 0.5915 | 0.5319 | 0.5221 | 0.4790 | 0.4789 | 0.4798 | 0.4808 |
| 1e5 s | 0.2579 | 0.2613 | 0.2458 | 0.2527 | 0.2496 | 0.2456 | 0.2322 | 0.2277 |
| 1e6 s | 0.1606 | 0.1593 | 0.1592 | 0.1591 | 0.1616 | 0.1557 | 0.1534 | 0.1524 |
| 1e7 s | 0.0983 | 0.0972 | 0.0912 | 0.0877 | 0.0859 | 0.0840 | 0.0805 | 0.0811 |

## Xenon

With the fission rate $F = Q/w_f$ and the neutron flux $\phi = F/(\Sigma_f V)$, where $V$ is the volume of the fuel:

$$\frac{dN_{\mathrm{Te}}}{dt} = \gamma_{\mathrm{Te}} F - \lambda_{\mathrm{Te}} N_{\mathrm{Te}}, \qquad
\frac{dN_{\mathrm{I}}}{dt} = \lambda_{\mathrm{Te}} N_{\mathrm{Te}} - \lambda_{\mathrm{I}} N_{\mathrm{I}}, \qquad
\frac{dN_{\mathrm{Xe}}}{dt} = \gamma_{\mathrm{Xe}} F + \lambda_{\mathrm{I}} N_{\mathrm{I}} - (\lambda_{\mathrm{Xe}} + \sigma_{\mathrm{Xe}} \phi)\,N_{\mathrm{Xe}}$$

The reactivity of an absorber is its absorption over the neutrons from fission, $\rho_i = -\sigma_i N_i/(\bar\nu\,\Sigma_f V)$. In several volumes
that of each volume counts with its share of the power. At constant power the chain is linear; the reference is its matrix exponential. For 800 MW
in 3.12 m³ with $\Sigma_f$ = 10 1/m:

| Time | Power | Xe-135, atoms | Reactivity |
| --- | --- | --- | --- |
| long operation | 100 % | 6.971e21 | -0.02421 |
| 3.9 h after the fall to 50 %, near the maximum | 50 % | 1.0384e22 | -0.03606 |
| 71 h after it | 50 % | 6.386e21 | -0.02218 |
| 8.9 h after shutdown, near the maximum | 0 | 1.4181e22 | -0.04924 |
| 56 h after shutdown | 0 | 1.197e21 | -0.00416 |

The default start is the equilibrium at the start power. A product that neither decays nor absorbs neutrons has none, and starts from 0. That the start values hold without a
fixed initial condition is checked by [`Trace_FreeStart`](../trace-substances/README.md).

In `fissionProducts_cut6_U235_Pu239` a share $b$ = 0.165 of the iodine decays by way of xenon-135m (ENDF/B-VIII.0). Its source gives cumulative yields $Y$, which contain
the decay of the parents, so the record has the direct yields

$$\gamma_{\mathrm{Xem}} = Y_{\mathrm{Xem}} - b\,Y_{\mathrm{I}}, \qquad \gamma_{\mathrm{Xe}} = Y_{\mathrm{Xe}} - Y_{\mathrm{I}} - \gamma_{\mathrm{Xem}}$$

At steady power fission and decay then feed xenon-135 with its cumulative yield:

$$N_{\mathrm{Xem}} = \frac{Y_{\mathrm{Xem}} F}{\lambda_{\mathrm{Xem}}}, \qquad N_{\mathrm{Xe}} = \frac{Y_{\mathrm{Xe}} F}{\lambda_{\mathrm{Xe}} + \sigma_{\mathrm{Xe}} \phi}$$

| Atoms per 100 fissions | $Y_{\mathrm{I}}$ | $Y_{\mathrm{Xem}}$ | $Y_{\mathrm{Xe}}$ |
| --- | --- | --- | --- |
| U-235, thermal | 6.39 | 1.22 | 6.61 |
| Pu-239, thermal | 6.33 | 1.78 | 7.36 |
| U-235, fast | 6.01 | 1.23 | 6.32 |
| Pu-239, fast | 6.24 | 1.97 | 7.5 |

### Single products

`fissionProducts_91_U235_Pu239` holds 91 single products and the 63 decays between them. A nuclide that is not in the list and lies between two products of it is passed over
at once: the share of the decays that reach the next product, and the energy on the way, belong to the decay before it. The yields are direct ones, the cumulative yields $Y$ of
the IAEA table less what arrives from the products of the list; for products that this table leaves out, mostly stable ones, those of ENDF/B-VIII.0.

The test starts with fresh fuel, gives 30 MW for 20 days and then nothing. The reference is the matrix exponential of each chain by itself (I-135, Xe-135m, Xe-135;
Pm-149, Sm-149; Kr-85m, Kr-85; I-133, Xe-133m, Xe-133, Cs-133):

| Atoms, U-235, thermal | 1 day | 20 days | 11 h after shutdown | 5 days after | 20 days after |
| --- | --- | --- | --- | --- | --- |
| Xe-135 | 1.024e21 | 1.231e21 | 1.418e21 | 9.30e17 | 1.3e6 |
| Sm-149 | 1.189e20 | 1.041e22 | 1.077e22 | 1.255e22 | 1.310e22 |

![Top: atoms of xenon-135 around the shutdown at day 20, with the peak. Bottom: atoms of samarium-149 from fresh fuel on. Lines: model; circles: matrix exponential](figure.svg)

The whole record against a calculation with the independent yields and decay data of all 1260 nuclides of ENDF/B-VIII.0, after one year of operation with thermal fission of U-235: xenon-135 within 1.6 %,
samarium-149 within 3.1 %, the difference between the yield tables. Decay heat, as a share of that of all nuclides:

| Time after shutdown | 0 | 1 h | 1 day | 5 days | 20 days | 100 days | 1 year | 5 years |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| All nuclides, MeV per fission | 12.5 | 2.44 | 0.845 | 0.525 | 0.308 | 0.112 | 0.0264 | 0.00313 |
| Share in the record | 7 % | 34 % | 74 % | 85 % | 82 % | 84 % | 97 % | 100 % |

The absorption cross-sections `sigmasA_f` are averages over the spectrum of a fast power reactor (NEA/WPEC-17, Table 5.1) for 51 of the products and over a Maxwell spectrum
of 30 keV for the others. For the 51 products with both, the ratio of the two is 1.02 in the median and between 0.73 and 1.81 for eight in ten.

## Decay heat of the lumped fission products

`fissionProducts_cut6_U235_Pu239` holds tritium, iodine-135, xenon-135 and xenon-135m, and three kinds of lumped products (gases Kr and Xe, noble metals Zn to Se and
Nb to Te, others) with six groups each. A group $j$ of the yield $y_j$ decays once, into a stable atom of its kind, and releases $E_j$. After a pulse and after operation for
the time $T$ at one fission per second its power is

$$p_j(t) = y_j E_j \lambda_j e^{-\lambda_j t}, \qquad P_j(t, T) = y_j E_j \left(1 - e^{-\lambda_j T}\right) e^{-\lambda_j t}$$

The reference is the standard ANSI/ANS-5.1-1979 without neutron absorption. It has the same form with 23 terms,
$f(t) = \sum_i \alpha_i e^{-\lambda_i t}$ and $F(t, T) = \sum_i (\alpha_i/\lambda_i)(1 - e^{-\lambda_i T})\, e^{-\lambda_i t}$, with the parameters for thermal fission of U-235 and Pu-239 in the
report LA-7452-MS (NUREG/CR-0349, 1978), Tables XI and XII.

The groups are a fit in these steps:

1. The heat of every kind of element over time comes from the independent yields and the decay data of ENDF/B-VIII.0 (all products, matrix exponential). This sum
   is between 8 % below and 1 % above the standard from 1 s to 1e6 s after a pulse, and 2 % below it in long operation.
2. The shares of the kinds from this sum, times the standard less the heat of the four single nuclides, are the curves to fit. For fast fission the standard is multiplied by the
   ratio of fast (0.5 MeV) to thermal fission from ENDF/B-VIII.0.
3. The 18 decay constants and the $y_j E_j \ge 0$ make the largest relative deviation of the total from $f(t)$ and from $F(t, T)$, with $T$ of one month, one year and without end, as
   small as possible from 1 s to 1e6 s, with a bound on the deviation of each kind. U-235 and Pu-239 share the decay constants and energies and differ in the yields.
4. $E_j$ is 5.5 MeV for the gases, 7 MeV for the noble metals and 8 MeV for the others, so that no more atoms decay than the fission makes. The stable groups get the rest of the two atoms.
5. The share of the electrons in $E_j$ is fitted to that of the sum in step 1.

Decay heat after the fissions, from the record and from the standard:

| $t$ | U-235, pulse, $t\,p$ in MeV | standard | U-235, long operation, MeV | standard | Pu-239, pulse, $t\,p$ in MeV | standard | Pu-239, long operation, MeV | standard |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 s |  |  | 13.186 | 13.183 |  |  | 10.894 | 10.932 |
| 1 s | 0.7152 | 0.7123 | 12.376 | 12.318 | 0.4926 | 0.5286 | 10.339 | 10.275 |
| 10 s | 1.4298 | 1.5121 | 9.468 | 9.499 | 1.0806 | 1.1027 | 8.265 | 8.249 |
| 100 s | 1.3738 | 1.2947 | 6.120 | 6.204 | 1.0199 | 1.0804 | 5.740 | 5.691 |
| 1000 s | 0.9098 | 0.9588 | 3.741 | 3.801 | 0.9713 | 0.9505 | 3.518 | 3.522 |
| 1e4 s | 0.5543 | 0.5897 | 1.868 | 1.914 | 0.4739 | 0.4790 | 1.744 | 1.733 |
| 1e5 s | 0.2402 | 0.2579 | 0.934 | 0.975 | 0.2428 | 0.2496 | 0.954 | 0.948 |
| 1e6 s | 0.1496 | 0.1606 | 0.518 | 0.557 | 0.1506 | 0.1616 | 0.514 | 0.516 |

Between these times the largest deviation is 7.4 % after a pulse. After operation for a limited time it is larger: up to 9 % until 1e5 s and up to 15 % at 1e6 s, on the high side, after one to
four months and after three to twenty years. At 1e7 s the record is between 41 % too low and 21 % too high, depending on the time of operation. The calorimeter measurements in the same report, after 20,000 s of operation, are met within about 7 % for U-235 from 10 s and for Pu-239 from 20 s to 40,000 s; near 1e5 s the record is 7 to 9 % low.
The standard itself is up to 7 % below those of Pu-239.

## Absorbers beside the fuel

The model gives additional substances, such as boron in the coolant, the neutron flux of the fuel. The reactivity of $N$ atoms is then
$-\sigma N/(\bar\nu\,\Sigma_f V)$ with the volume $V$ of the fuel, and $\sigma N \phi$ of them are lost per second: the volume that holds them does not matter.

## Tritium from lithium and beryllium

A contributor is lost at the rate $(\sigma_A + \sigma_T)\,\phi N$, and $\sigma_T \phi N$ of it becomes tritium. For Li-6 in FLiBe,
$\sigma_T$ = 148.026 b and $\sigma_A$ = 0.006 b, so each lithium atom that is lost makes practically one tritium atom.

Be-9 becomes He-6 with $\sigma_A$ = 0.00363 b, and He-6 decays to Li-6 with a half-life of 0.8 s. With the matrix $b_{jk}$ of the atoms of $j$ per absorption in $k$ (`parentsA`) and $a_{jk}$ per decay of $k$ (`parents`), each substance has the balance

$$\frac{dN_j}{dt} = \sum_k a_{jk} \lambda_k N_k + \phi \sum_k b_{jk} \sigma_{A,k} N_k - \left[\lambda_j + (\sigma_{A,j} + \sigma_{T,j})\,\phi\right] N_j$$

In the long run Li-6 stays near $\sigma_{A,Be} N_{Be}/(\sigma_{A,Li} + \sigma_{T,Li})$, 2.45 atoms per 100,000 of Be-9. The cross-sections are averages for a pebble bed reactor cooled by FLiBe (Stempien, PhD thesis, Massachusetts Institute of
Technology, 2015, Table 2.1).

In `Reactivity.TraceSubstances` the volumes are independent: the flux is $\phi_i = Q_i/(w_f \Sigma_f V_i)$, and the reactivity of a volume, $-\sigma N_i/(\bar\nu\,\Sigma_f V_i)$, is
that of a core that is everywhere like it.

## Isotope lists (SparseMatrix)

The flux follows from the atoms $N_f$ of the fissile isotopes instead of a macroscopic cross-section. With the share $s_i$ of the power in the volume $i$:

$$\phi_i = \frac{s_i Q}{w_f \sigma_f N_{f,i} + \sum_j w_{c,j} \sigma_j N_{ij}}, \qquad \rho_{ij} = -\frac{\phi_i\,\sigma_j N_{ij}}{\sum_m \phi_m\,\nu \sigma_f N_{f,m}}$$

The reactivity is the number of neutrons that an isotope absorbs in a volume per fission neutron of all volumes. With $w_c = 0$ and one fissile isotope it is
$-s_i\,\sigma_j N_{ij}/(\nu\,\sigma_f N_{f,i})$.

The power $Q$ contains the energy $w_{c,j}$ of every neutron that the isotope $j$ absorbs; it is 0 in the data of the library. The decay heat is $\sum_j w_j \lambda_j N_{ij}$, once with the energies that stay near and once with those
of the gamma rays. While power and fuel are constant, the balances are linear, and the reference is their matrix exponential. Fuel that is consumed falls by $\sigma_a/\sigma_f$ atoms per fission.

An isotope that `use_noGen` holds constant has no balance, so it starts at `mCs_start` also where the others start in steady state, $0 = \sum_k a_{jk} N_k$.

`PointKinetics_L1_atomBased_external_sparseMatrix` balances the fission power,

$$\frac{dQ}{dt} = \frac{\rho - \beta}{\Lambda}\,Q + \frac{W}{\Lambda} \left(\sum_{ij} \lambda_j C_{ij} + S\right), \qquad
\frac{dC_{ij}}{dt} = \beta_j\,\frac{s_i Q}{W_i} - \lambda_j C_{ij}$$

with the precursor atoms $C_{ij}$ and an external source of $S$ neutrons per second. $W_i$ is the energy that the volume $i$ releases per fission neutron, and $W$ that of all volumes:

$$W_i = \frac{w_f \sigma_f N_{f,i} + \sum_j w_{c,j} \sigma_j N_{ij}}{\nu\,\sigma_f N_{f,i}}, \qquad \frac{1}{W} = \sum_i \frac{s_i}{W_i}$$

This follows from the balance of the neutrons. The volume $i$ makes $\nu \phi_i \sigma_f N_{f,i} = s_i Q/W_i$ of them per second, of which the share $\beta_j$ comes from the precursor group $j$. All volumes make
$P = Q/W$ per second, and with the generation time $\Lambda$ there are $\Lambda P$ neutrons, so $\Lambda\,dP/dt = (\rho - \beta) P + \sum \lambda_j C_{ij} + S$. The model takes $W$ as constant in $dP/dt$, because
the amounts of the isotopes change slowly.

The function `Initial_FissionProducts` goes through the list of products again and again until the amounts change by less than one part in 1e10. In a chain each pass can settle one more product, so it may make one pass more than there are
products. The amounts at equilibrium are $N_1 = y F/(\lambda_1 + \sigma_1 \phi)$ and $N_j = \lambda_{j-1} N_{j-1}/(\lambda_j + \sigma_j \phi)$.

Where the share $b$ of the decays of a second product makes the first again, the result needs many passes, the more the nearer $b$ is to 1. With $F$ fissions per second, the decays per second are

$$\lambda_1 N_1 = \frac{(y_1 + b\,y_2)\,F}{1 - b}, \qquad \lambda_2 N_2 = \lambda_1 N_1 + y_2 F$$

At least 1000 passes are allowed. If the amounts still change after them, a warning says so.

## Power history before the start

`Initial_powerBased_powerHistory` finds the delayed neutron precursors and the decay heat groups at the end of a power history, which is a table of times and powers with straight lines between them. On each line
$P = P_0 + r t$, and every group obeys $\dot C = a P - \lambda C$, with $a = \beta_j/\Lambda$ for the precursors and $a = e_j$ for the decay heat. Its solution after the time $\Delta t$ is exact:

$$C = C_0\,e^{-\lambda \Delta t} + \frac{a P_0}{\lambda}\left(1 - e^{-\lambda \Delta t}\right) + \frac{a r}{\lambda}\left(\Delta t - \frac{1 - e^{-\lambda \Delta t}}{\lambda}\right)$$

Two rows with the same time are a step. If the history contains the decay heat (`includeDH = true`), the fission power is the given power less that of the decay heat groups.

The fission products start from the same history, without the decay heat. `Initial_FissionProducts` solves their balances between two points with a matrix exponential; a ramp is divided into 16 steps, each shorter than the one before. Each step has two halves with constant absorption, from the flux at 1/6 and at 5/6 of the step. For a linear power this is a Magnus method of fourth order.

## Channels of a square lattice

With the pitch $p$, the distance $g$ from the pin to the wall and the pin radius $r$, `SquareSubChannel` has

| Channel | Flow area | Wetted perimeter | Pins |
| --- | --- | --- | --- |
| center | $p^2 - \pi r^2$ | $2 \pi r$ | 1 |
| edge | $p\,g - \pi r^2/2$ | $\pi r + p$ | 1/2 |
| corner | $g^2 - \pi r^2/4$ | $\pi r/2 + 2 g$ | 1/4 |

The channels of a box with $n \times n$ pins add up to the box without its pins.

## Channels of a triangular lattice

The center channel is the triangle between three pins, the edge channel the rectangle between two pins and the wall, the corner channel the kite between one pin and two walls that meet at 120°. The area of each polygon less the half, half and sixth of a
pin in it is the flow area. The $6k^2$, $6k$ and 6 channels of a hexagonal duct with $k$ rings of pins must add up to the duct less its pins, and with wires also less the wires.

## Wall of the duct with heat

In steady flow the water of volume $i$ takes up the heat of the pins and gives off that of the wall:

$$\dot m c_p (T_i - T_{i-1}) = s_i Q - \frac{T_i - T_w}{\frac{1}{\alpha S} + R}$$

$S$ is the surface of the duct in one volume for all channels, $R$ a resistance outside of it and $T_w$ the temperature behind this. For a heated wall the last term is the given heat.

## Fuel assembly in a duct

`Assembly` has the area and perimeter of the empty duct of the width $w$ over the flats, $A = w^2$ and $U = 4 w$ for a square, $A = \frac{\sqrt 3}{2} w^2$ and $U = 2 \sqrt 3\,w$ for a hexagon, and in it $n$ fuel pins with a wire of the
diameter $d_w$ and $m$ other pins, all of the radius $r$:

$$A_{flow} = A - \pi r^2 (n + m) - \frac{\pi}{4} d_w^2\,n, \qquad U_{wet} = U + 2 \pi r (n + m) + \pi d_w\,n$$

Only the fuel pins are heated.

## Dose

The dose rate of a particle beam in a thin layer is $\dot D = -\frac{dE}{dx}\,\frac{\phi}{d}$ with the energy change per length $dE/dx < 0$ and the density $d$. An emitter in tissue with the activity $A$ per mass gives $\dot D = A \bar E$ with the mean energy $\bar E$ of its particles. A small source of gamma rays with
the activity $C$ and the energy $E$ per decay gives $\dot D = C E\,(\mu_{en}/\rho)/(4 \pi r^2)$ at the distance $r$.

## Fuel pins

The heat $q'''$ is uniform over the cross-section of the pellet, and each axial volume makes the power it is given, whatever its height. The temperature rise over
a hollow pellet without heat flow at its inner wall $r_i$ is

$$T(r_i) - T(r_o) = \frac{q'''}{4k}\left(r_o^2 - r_i^2 - 2 r_i^2 \ln\frac{r_o}{r_i}\right)$$

and over a gap or cladding $\frac{q'}{2\pi k}\ln\frac{r_2}{r_1}$ with the power per length $q'$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_Inhour` | power after steps of +0.0025 and -0.005 in `PointKinetics_L1_powerBased`, and in `PointKinetics_L1_atomBased_external` with precursors in four volumes of seven channels | the values of the first table within 1e-7 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_LongShutdown` | power through two days at a reactivity of -0.05 with a neutron source, then at +0.001 | matrix exponential, the logarithm within 0.001 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_ReactivityBalance` | power at which a core with three feedbacks settles after a loss of flow, a warmer inlet and added reactivity | the values above within 1e-4 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_NeutronWorth` | `SF_importance` of both models for flowing fuel: power before and after the flow starts, with absorbers, the weights, and the steady balance with a source | the reference above within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_Standard` | decay heat of `decayHeat_94_ANS` after one fission of each isotope, and after operation of a mixture with U-239 and Np-239 | sums of the standard within 1e-5; ENDF/B-VIII.0 within 9 % (U-235), 11 % (U-238), 7 % (Pu-239) and 3 % (Pu-241) |
| `TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_ShareChange` | decay heat in the kinetics while plutonium replaces uranium, then after a shutdown; decay heat after a power history; energy of a fission while the shares change | exact solution within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Xenon_PowerChange` | iodine and xenon at steady power, after a fall to half power and after shutdown, in `FissionProducts`, and in `FissionProducts_externalBalance_withTritium` with two volumes of unequal flux | the values of the second table within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Xenon_CumulativeYield` | xenon-135 and xenon-135m of `fissionProducts_cut6_U235_Pu239` in a closed fuel volume, at steady power and after shutdown: U-235 and Pu-239 with thermal fission, with and without absorption, and a mixture with fast fission | the steady balance with the cumulative yields, then the matrix exponential, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_SingleProducts` | xenon-135, samarium-149, krypton-85 and cesium-133 of `fissionProducts_91_U235_Pu239` in fresh fuel, 20 days at 30 MW and 20 days after shutdown: U-235 with thermal fission, and xenon and samarium for Pu-239 with fast fission; heat of the gamma rays | each chain with the matrix exponential, samarium within 1e-5, the others within 1e-3 to 6e-3; gamma heat 5 and 20 days after shutdown within 2 % of that of all nuclides |
| `TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_LumpedGroups` | decay heat of `fissionProducts_cut6_U235_Pu239` in `FissionProducts_withDecayHeat` after long operation and after a pulse, for thermal fission of U-235 and Pu-239 and a mixture with fast fission; near part; number of atoms | the standard within 8 %, at the end of long operation within 1 %; two atoms and the tritium per fission within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_DefaultStart` | the default start with a product that neither decays nor absorbs neutrons, one that nothing makes, and two lumped groups in which decays lead to the same group | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_PowerHistory` | start of the fission products after a power history: 91 products after two years, single products in the point kinetics and in `Regions_1`, `Regions_2` and `Regions_3`, lumped groups with two fissile sources and two types of fission, steps and ramps; xenon and reactivity after a pause of 10 hours; a history with decay heat; Cs-135 after a slow rise of the power; a steady start | the exact solution of each decay chain and the balances integrated along the history, outside Modelica, within 1e-6; after ramps xenon within 1e-5 and Cs-135 within 5e-3 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.CoolantAbsorber_FuelVolume` | two absorbers in the coolant in `FissionProducts` and `PointKinetics_L1_powerBased` | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.CoolantAbsorber_Channels` | two absorbers that enter `Regions_1`, `Regions_2` and `Regions_3` with the water | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Tritium_FromLithium` | lithium left, tritium and reactivity in two volumes for 231 days | matrix exponential within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Tritium_FromBeryllium` | Be-9 without lithium in two volumes for 6.3 years, with a changed cross-section: Li-6 from zero to its balance, Be-9 and tritium | matrix exponential within 1e-6 |
| `TRANSFORMTest.Nuclear.FuelModels.FuelPellet_HollowAndUnequal` | heat flow and temperature rise with a hollow pellet and with volumes of 0.1 to 0.4 m | heat flow within 1e-6, temperature rise within 0.03 % |
| `TRANSFORMTest.Nuclear.FuelModels.FuelRod_OwnMaterials` | heat flow, temperature rises and heating without cooling, with materials built directly on `PartialAlloy` | heat flow within 1e-6, temperature rises within 0.2 % |
| `TRANSFORMTest.Nuclear.FuelModels.FuelRod_AxialConduction` | two parallel rods of 0.1 m with one, two and three regions, a power that falls along the rod as a cosine, by a factor of nine from end to end, and convection at the surface | temperature on the center line (within 5e-4) and heat flow (within 2e-3) of the lowest volume, and heat flow of the highest volume of the first rod (within 5e-3), against the exact solution with Bessel functions; the second rod without heat storage |
| `TRANSFORMTest.Nuclear.ReactorKinetics.TraceSubstances_Absorption` | flux, loss and reactivity of two absorbers in two volumes, all quantities given as start value and change | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_DecayChain` | Te-135, I-135, Xe-135 and U-235 at full power, half power and after shutdown: two volumes balanced outside, one with its own balance from the equilibrium of `SparseMatrix.Functions.Initial_FissionProducts`; decay heat | matrix exponential within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_SteadyStart` | Te-135, I-135 and Xe-135 that start in steady state with a constant amount of U-235, then a fall of the power from 30 to 12 MW | matrix exponential within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_AtomBased` | `PointKinetics_L1_atomBased_external_sparseMatrix` after a step of reactivity, with xenon, a feedback, a neutron source and decay heat in three volumes; the fuel is one of the balanced atoms and starts from given amounts | the balances integrated separately, within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_CaptureEnergy` | two volumes below criticality with a neutron source, 20 MeV per neutron absorbed in U-235 and 60 MeV in Xe-135, with a different share of xenon in each volume, so that the shares of power and of fission neutrons differ | the balance of $P$ integrated separately, with $W$ as it changes, within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_LongChain` | both functions `Initial_FissionProducts` for twelve products in a row, of which three also absorb neutrons; the second with the fuel first and the products in reverse order, and with the products in their order and the fuel last | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.EquilibriumAmounts_Loop` | both functions `Initial_FissionProducts` for two isotopes that turn into each other: up to 92 % of the decays lead back, and capture with a flux that rises until it takes 90 % of the first isotope | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_ReactivityChange` | `Isotopes_sparseMatrix` with its own balance at 14 MW: reactivity against `rhos_start`, and mass of Te-135 and I-135 from the molar masses of the data | balances integrated separately and the atomic masses of AME2020, within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Functions.PowerHistory_DecayHeat` | `Initial_powerBased_powerHistory` with decay heat in the history: a rise in steps, a shutdown after a year, steady power | equations integrated separately, within 1e-9 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Functions.PowerHistory_Steps` | the same function for a fission power that rises to 1 MW in 0.5 s and steps to 2 MW at 100 s (two rows with the same time) | equations integrated along the history, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.Isotopes_TeIXeU_Thermal` | `Isotopes_TeIXeU`: U-235 atoms lost per fission, and reactivity of xenon-135 at 10 MW | cross-sections and yields for thermal neutrons (ENDF/B-VIII.0, JENDL-5) by hand |
| `TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources` | data records: delayed neutrons after a fission burst for both sets of six groups, half-lives of H-3, Te-135, I-135, Xe-135, He-6 and Sb-125, energy of the electrons and gamma rays per decay of H-3, Te-135, I-135 and Xe-135 in three records, decay heat of eleven groups | groups within 0.2 % of ENDF/B-VII.0 and Keepin, half-lives within 1 % of ENSDF, energies and the half-life of Sb-125 within 0.2 % of ENDF/B-VIII.0; the decay heat is only locked against change |
| `TRANSFORMTest.Nuclear.CoreSubchannels.Regions_SevenVolumes` | `Regions_1` with seven volumes at 1 MW, with equal shares of the power and with a sine shape | rise of the water temperature by hand within 1e-3; heat conducted along the pins, which this leaves out, moves it by up to 6e-5 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.Regions_NominalPower` | the examples `Regions_1_Test`, `Regions_2_Test` and `Regions_3_Test`: a steady start at nominal power (1 MW, 1 GW, 1 GW), for which the reactivity is found, and a control rod of 0.001 from 100 to 250 s | nominal power until 100 s, and for the last two at 1000 s, within 1e-5; the first at 101 and 102 s within 1e-3 of the kinetics without feedback; water temperature by the energy balance with IF97 within 1e-5 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.StartTemperatures_Regions` | default start temperatures of `Regions_2` and `Regions_3` with a different material in each layer, then cooling to the water temperature | start and end by hand, the end within 0.1 K; the time between is only locked against change |
| `TRANSFORMTest.Nuclear.CoreSubchannels.FeedbackCoefficients_Changing` | feedback of fuel and coolant in `Regions_1` and `Regions_3` with coefficients that change during the run | the given coefficients, within 1e-6 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.SquareLattice_Channels` | area, hydraulic diameter and heated surface of the three channels while the pitch grows; the wall of a box with 5 x 5 pins | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.Dose_ParticleBeam` | a steady beam and one that fades | by hand, within 1e-5 |
| `TRANSFORMTest.Nuclear.Dose_TissueAndGamma` | electrons of C-14 in tissue with an activity that falls, gamma rays of Cs-137 from a source that moves away, both on top of a start value | by hand, within 5e-5 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.TriangularLattice_Channels` | area and hydraulic diameter of the three channels while the pitch grows; their sums over a duct with 19 pins, bare and with wires, and the wall of this duct | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.Assembly_DuctShapes` | six duct shapes that grow | area and perimeter of the polygons, within 1e-6 |
| `TRANSFORMTest.Nuclear.CoreSubchannels.Regions_DuctWall` | the three core models with heat through the duct | heat balance of each volume, within 1e-5 |
| `TRANSFORMTest.Nuclear.Assembly_PowerProfile` | a square duct that grows and a hexagonal one with wire wrap and pins that grow, both with some pins without fuel; `GenericPowerProfile` | by hand, within 1e-6 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_SparseAndDense` | `PointKinetics_L1_powerBased_sparseMatrix` that solves for the power, and `PointKinetics_L1_powerBased` with the same fuel, after a step of reactivity: xenon, a feedback, a neutron source, decay heat, changed $\beta$ and $\Lambda$; `FissionProducts_withDecayHeat` with two changed energies | the balances integrated separately, within 1e-5 |
| `TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_Steady` | the steady balance (`traceDynamics = SteadyState`) | see [Steady trace substance balances](../steady-trace-balances/README.md) |

`TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_ReactivityTerms` takes the same step from two feedbacks and from an absorber, with the fission products of
long operation present: signs and reference values of these terms.

Not covered by a test: the decay heat groups `Data_DH`, the energy of the electrons and most single yields of `fissionProducts_91_U235_Pu239`, and in the `SparseMatrix` models
more than one fissile isotope.
