# Homologous pump curves (TurboPump)

`TRANSFORM.Fluid.Machines.TurboPump` and `TurboPump_homologouscurves` give a pump's head and the
torque on its shaft at any speed and flow, forward or reverse, from one set of dimensionless curves.
Both follow the homologous pump model of RELAP5 and TRACE. They differ only in how the curves are
stored.

## Ratios

With the design (nominal) values marked $R$:

| Ratio | Meaning |
| --- | --- |
| $\alpha = \omega/\omega_R$ | speed |
| $v = \dot V/\dot V_R$ | volume flow at `port_a` |
| $h = H/H_R$ | head |
| $\beta = \tau/\tau_R$ | hydraulic torque |
| $\gamma = \rho_a/\rho_R$ | density at `port_a` (the inlet in forward flow) |

with $\tau_R = g\,\rho_R\,H_R\,\dot V_R/(\eta_R\,\omega_R)$. The default of $\omega_R$ is 1500 rpm.

## Equations

Pressure rise and torque:

$$\Delta p = \rho_a\, g\, H, \qquad \tau = \gamma\, \beta_c\, \tau_R$$

where $\beta_c$ is the torque ratio read from the curves. Both scale with the density at `port_a`,
so the efficiency $\eta = \dot V \Delta p/(\tau\,\omega) = \eta_R\, v\,h/(\alpha\,\beta_c)$ does not
depend on the density. The curves assume nearly incompressible flow through the pump; a large
pressure ratio needs a compressor model.

**Suter form** (`TurboPump`, data in `PumpCharacteristics.NondimensionalCurves`): one curve for head
and one for torque over the whole circle of operating states,

$$\frac{h}{\alpha^2+v^2} = W_H(\theta), \qquad \frac{\beta_c}{\alpha^2+v^2} = W_B(\theta), \qquad
\theta = \pi + \operatorname{atan2}(v, \alpha).$$

**Homologous form** (`TurboPump_homologouscurves`, data in `PumpCharacteristics.HomologousSets`):
eight regions, each with a head table and a torque table, read against $v/\alpha$ where
$|v| < |\alpha|$ and against $\alpha/v$ where $|v| \ge |\alpha|$:

| Region | Signs | $\lvert v\rvert < \lvert\alpha\rvert$ | $\lvert v\rvert \ge \lvert\alpha\rvert$ |
| --- | --- | --- | --- |
| Normal pump | $\alpha \ge 0,\ v \ge 0$ | `HAN`, `BAN`: $h/\alpha^2$, $\beta_c/\alpha^2$ | `HVN`, `BVN`: $h/v^2$, $\beta_c/v^2$ |
| Energy dissipation | $\alpha \ge 0,\ v < 0$ | `HAD`, `BAD` | `HVD`, `BVD` |
| Turbine | $\alpha < 0,\ v < 0$ | `HAT`, `BAT` | `HVT`, `BVT` |
| Reverse pump | $\alpha < 0,\ v \ge 0$ | `HAR`, `BAR` | `HVR`, `BVR` |

The output `region` numbers the eight regions of both classes by the angle $\operatorname{atan2}(v, \alpha)$: 1 from 0 to 45°, 2 to 90°, up to 8 from 315° to 360°. The lines lie lower by a rounding error, so that the rated point (45°) is in region 2 and zero flow in region 1, not on a line.

The two forms hold the same information:

$$\frac{h}{\alpha^2} = W_H(\theta)\,\bigl(1 + (v/\alpha)^2\bigr), \qquad \frac{h}{v^2} = W_H(\theta)\,\bigl(1 + (\alpha/v)^2\bigr)$$

and the same for torque with $W_B$. The sets `Radial`, `Mixed` and `Axial` are converted this way from
the Suter data of Wylie and Streeter (Fluid Transients, 1978, Fig. 6-2; specific speeds 35, 147 and
261 in SI units), on abscissae $\tan(k\pi/44)$, $k = 0 \dots 11$, so every table point falls on a
point of the Suter grid ($\pi/44$). The sets `Semiscale`, `LOFT`,
`Bingham` and `Westinghouse` are the curves built into TRACE, which its manual gives as figures; their Suter copies agree with them by the same rule. At the design point ($\alpha = v = 1$) every set gives
$h = \beta_c = 1$, with the divisors `hCCF` and `tCCF` (`Semiscale`: 0.87 for the torque).

What must hold in any case was checked on the tables of all seven sets outside Modelica:

- The curves of adjoining regions have the same value at their common edge, eight edges each for head and torque.
- With $\eta_R = 0.8$ the shaft and the flow never give out more power than they take in, anywhere on the circle.
- `Semiscale`, `LOFT`, `Bingham`, `Westinghouse`: every corner point of the head and torque curves in the figures of the TRACE manual is met by
  the tables of both forms within 0.001 (read from the line drawings of the file). One exception: the head of `Bingham` at $v/\alpha = 0$ in reverse
  rotation is -0.1 in the tables and 0 in the figure.

`Westinghouse` has only the two end points in reverse rotation, so it does not describe that region.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.TurboPump_Octants` | both pump models with the `Radial` data swept through every region, design density 0.8 times the fluid's ($\gamma = 1.25$) | the two models agree at every table point; between points, where they interpolate differently, within 0.008 in $h$ and 0.021 in $\beta$; torque is 1.25 times the curve value in every region |
| `TRANSFORMTest.Fluid.Machines.TurboPump_StartFromRest` | both pump models in a loop with an orifice and no fluid inertia, at rest at the start, then to the rated speed in 5 s, one pump after the other | flow and torque by the affinity laws at the table point $\alpha/v$ = 0.642661, up to 21.78 kg/s within 0.01 and 23.09 N·m within 0.03 |
| `TRANSFORMTest.Fluid.Machines.TurboPump_Regions` | both pump models led once around the four quadrants at 0.7 times the rated speed and flow | `region` in the middle of each octant, 1 to 8 |
| `TRANSFORMTest.Fluid.Machines.TurboPump_Density` | helium at design speed and flow with $\gamma \approx 0.70$ | efficiency 0.8 = $\eta_R$ in both models; torque $= \gamma\,\tau_R$ |
| `TRANSFORMTest.Fluid.Machines.TurboPump_DefaultSpeed` | both models with the default rated speed, speed and flow together from 0.7 to 1.2 times the rated values | $\Delta p$ and $\tau$ follow the square of the speed, by hand within 1e-4 |
| `TRANSFORM.Fluid.Machines.Examples.PumpTests.rampHomologous` | both models in one transient (speed and flow ramps) | the two pumps end at the same speed within 0.03 % |
| `TRANSFORM.Fluid.Machines.Examples.PumpTests.waterTankPumpTest` | `TurboPump` that fills a tank, stands against its level with almost no flow and then lets the water flow back, with the inertia of the water in a pipe | runs through zero flow, the same at tolerances 1e-4, 1e-6 and 1e-8; no outside reference |
| `TRANSFORM.Fluid.Machines.Examples.PumpTests.simpleHomologous` | the design point | flow and torque equal the design values |
| `TRANSFORMTest.Fluid.Machines.PumpSets_MixedAxial` | both models with the sets `Mixed` and `Axial`, speed and flow once around all four quadrants, through zero speed and zero flow, $\gamma = 1.25$ | $h = 1$ and $\beta = 1.25$ at the rated point; the two forms agree at the table points within 0.006 and between them within 0.035; otherwise locked only |
| `TRANSFORMTest.Fluid.Machines.PumpSets_SemiscaleLOFT` | the same with `Semiscale` and `LOFT` | head and torque in both forms match 77 points of the figures of the TRACE manual, among them the head of `LOFT` at $v/\alpha = -0.05$ |
| `TRANSFORMTest.Fluid.Machines.PumpSets_BinghamWestinghouse` | the same with `Bingham` and `Westinghouse` | head and torque in both forms match 77 points of the figures of the TRACE manual; the head of `Bingham` at $v/\alpha = 0$ in reverse rotation is not compared |
| `TRANSFORMTest.Fluid.Machines.PumpTrip_Coastdown` | the function `PumpTripCoastdown`, $\dot m = \dot m_0/(1 + t/t_{1/2})$, and a loop whose flow is slowed by friction in proportion to $\dot m^2$ | half of the flow after $t_{1/2}$, a quarter after three times that, by hand within 1e-6; the loop follows it within 1e-5 |

The tables of `LOFT`, `Bingham` and `Westinghouse` are coarse: between their points the two forms, which interpolate differently, are
up to 0.16 apart in $\beta_c$ and 0.06 in $h$, for `Westinghouse` 0.28 and 0.11.

Not covered by a test: the published values of `Mixed` and `Axial`; the temperature near zero flow.

![Head and torque curves of the Radial data](figure.svg)

## References

- U.S. Nuclear Regulatory Commission. *TRACE V5.0 User's Manual, Volume 2: Modeling Guidelines*. ML071720510, 2007, Figs. 2-51, 2-54, 2-56, 2-59, 2-61, 2-63, 2-65 and 2-67. https://www.nrc.gov/docs/ML0717/ML071720510.pdf
- Reeder, D. L. *LOFT System and Test Description*. NUREG/CR-0247, 1978, Fig. 97 and Table XX.
