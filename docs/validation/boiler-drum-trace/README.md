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

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.BoilerDrum_TraceCondensation` | a closed drum at 70 bar, the liquid 100 kJ/kg below saturation, `alphaM_VL` = 0.05 kg/(s.m2.K); 62 kg of vapor condenses in 200 s, most of it at the surface; trace substance 1 per kg in the vapor, 0.5 in the liquid | the vapor's concentration stays at 1 within 1e-6, the drum's trace substance changes by less than 1e-4 of itself, the liquid's concentration and the condensation flow match their baselines |
| `TRANSFORM.Examples.LightWaterReactor_PWR_Westinghouse.Examples.NSSS_Test` | a drum in a plant model, water without trace substances and without surface condensation | compared with its baseline (Dymola; OpenModelica skips it) |

The liquid's concentration follows the mixing of the liquid it started with and the vapor that
condensed into it, counted by the liquid's mass gain, within 1e-6 (figure, right). The drum's fluid mass drifts by about 1e-5 of itself
whatever the solver tolerance, and its trace substance with it; the limit of the second check is ten
times that.

Not covered by a test: trace substances with flow through the ports, bulk evaporation, species (the
drum is for a single species).

![Left: vapor condensed into the liquid. Middle: the vapor's concentration. Right: the liquid's concentration, from the model and from mixing by hand](figure.svg)
