# Boiler drum: mass and trace substance between the regions

`TRANSFORM.Fluid.Volumes.BoilerDrum` holds a liquid and a vapor region at one pressure, each with its
own temperature. This page covers how mass and trace substances move between the two regions.

## Equations

Three flows move mass between the regions. Bulk evaporation $\dot m_e$ takes bubbles from the liquid,
bulk condensation $\dot m_{cb}$ takes droplets from the vapor, and surface condensation $\dot m_{cs}$
takes vapor at the surface when the liquid is below saturation:

$$\dot m_e = \frac{x_l \rho_l V_l}{\tau_e}, \qquad \dot m_{cb} = \frac{(1 - x_v) \rho_v V_v}{\tau_c}, \qquad \dot m_{cs} = \alpha_M A_{VL} (T_{sat} - T_l)$$

$x$ is the quality of a region, $\tau_e$ and $\tau_c$ are `tau_eBulk` and `tau_cBulk`, $\alpha_M$ is `alphaM_VL` and $A_{VL}$ the area of the surface.
A trace substance is carried per kg of fluid ($C$), so each flow takes the concentration of the region it
leaves. Without the ports:

$$\frac{d m_v}{dt} = \dot m_e - \dot m_{cb} - \dot m_{cs}, \qquad \frac{d (m_v C_v)}{dt} = \dot m_e C_l - (\dot m_{cb} + \dot m_{cs}) C_v$$

$$\frac{d m_l}{dt} = -\dot m_e + \dot m_{cb} + \dot m_{cs}, \qquad \frac{d (m_l C_l)}{dt} = -\dot m_e C_l + (\dot m_{cb} + \dot m_{cs}) C_v$$

The two regions together keep their mass and their trace substance. Vapor that condenses leaves its
concentration unchanged; the liquid takes the mix. The same holds for evaporation, so a substance that
stays in the liquid in a real drum, such as boron, is carried into the vapor here too.

## Riser flow

The steam separated from a riser flow $\dot m_r$ of the quality $x_r$ is not quite dry. `eta_sep` is an exponent in its quality, not a share of the liquid:

$$x_s = 1 - \left(\frac{\rho_v}{\rho_l}\right)^{\eta_{sep}}, \qquad \dot m_{r,v} = \dot m_r \frac{x_r}{\max(x_s, x_r)}$$

The rest joins the liquid. A riser flow drier than $x_s$, as with $\eta_{sep} = 0$, joins the vapor as a whole.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_TraceCondensation` | a closed drum at 70 bar, the liquid 100 kJ/kg below saturation, `alphaM_VL` = 0.05 kg/(s.m2.K); 62 kg of vapor condenses in 200 s, most of it at the surface; trace substance 1 per kg in the vapor, 0.5 in the liquid; a second drum whose liquid is replaced by 2 kg/s of water with 0.1 per kg while a riser flow of 1e-6 kg/s changes its sign 24691 times per second | the vapor's concentration stays at 1 within 1e-6, the drum's trace substance changes by less than 1e-4 of itself, the liquid's concentration and the condensation flow match their baselines; the liquid of the second drum follows the balance of a mixed volume, with the mass from IAPWS-IF97, within 1e-4 |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_DryRiserSteam` | closed drums with a riser flow of 5 kg/s whose quality rises from 0.8 to 1.1, with one of 3 kg/s and `eta_sep = 0`, and with a wet one and `eta_sep = 0.8` | flow that joins the vapor by the equation above, within 1e-4 at the start; the whole 5 kg/s from 9 s on and the whole 3 kg/s at all times; enthalpy of the steam and pressures are regression-locked only |
| `TRANSFORM.Examples.LightWaterReactor_PWR_Westinghouse.Examples.NSSS_Test` | a drum in a plant model, water without trace substances and without surface condensation | compared with its baseline (Dymola; OpenModelica skips it) |

The liquid's concentration follows the mixing of the liquid it started with and the vapor that
condensed into it, counted by the liquid's mass gain, within 1e-6 (figure, right). The drum's fluid mass drifts by about 1e-5 of itself
whatever the solver tolerance, and its trace substance with it; the limit of the second check is ten
times that.

Not covered by a test: trace substances with flow through the ports, bulk evaporation, species (the
drum is for a single species).

![Left: vapor condensed into the liquid. Middle: the vapor's concentration. Right: the liquid's concentration, from the model and from mixing by hand](figure.svg)
