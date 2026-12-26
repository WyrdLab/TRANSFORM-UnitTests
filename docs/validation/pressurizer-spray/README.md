# Pressurizer: spray, outflow and wall

`TRANSFORM.Fluid.Volumes.Pressurizer` holds a liquid and a vapor region at one pressure, each with its
own temperature. `Pressurizer_withWall` is the same model with the heat capacity of the wall. This
page covers the spray port of both, what leaves at the other ports, and the start of the wall.

## Spray

Spray with the flow rate $W_s$ and the specific enthalpy $h_s$ reaches saturation as it enters the vapor
region. $h_f$ and $h_g$ are the enthalpies of saturated liquid and vapor, $h_v$ that of the vapor region.

| Spray | Into the liquid region | Into the vapor region |
| --- | --- | --- |
| subcooled, $h_s \le h_f$ | $W_s + W_c$ at $h_f$ | $-W_c$ at $h_v$ |
| two-phase, quality $x = (h_s - h_f)/(h_g - h_f)$ | $(1 - x) W_s$ at $h_f$ | $x W_s$ at $h_g$ |
| superheated, $h_s \ge h_g$ | none | $W_s$ at $h_s$ |

$W_c$ is the vapor that gives subcooled spray the heat to reach saturation:

$$W_c = W_s \frac{h_f - h_s}{h_v - h_f}$$

In each row the two regions together gain $W_s$ and $W_s h_s$. Subcooled spray takes vapor away, which
lowers the pressure, and adds liquid, which compresses the vapor. Spray far below saturation lowers the
pressure; spray only slightly below it can raise the pressure.

## Outflow and wall

Steam leaves at `steamPort` with the enthalpy of the vapor region and water at `surgePort` with that of the liquid region, with
`allowFlowReversal` true or false. The wall of `Pressurizer_withWall` has one temperature, which starts at `T_wall_start`, by default the saturation temperature at `p_start`:

$$C_w \frac{dT_w}{dt} = \dot Q_{ext} - \dot Q_l - \dot Q_v$$

[Trace substances](../trace-substances/README.md) pass between the regions with the steam and the droplets. The medium has to be without species.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.Pressurizer_Spray` | four closed, insulated pressurizers at 70 bar, each with 1 kg/s of spray for 50 s: 800 kJ/kg (subcooled), 2000 kJ/kg (two-phase) and 3000 kJ/kg (superheated) into a saturated vessel, and 800 kJ/kg into one with superheated vapor (3200 kJ/kg) | the fluid gains the energy the spray brings within 0.1 %; with subcooled spray into the saturated vessel the pressure falls by 1.07 bar and stays within 1 Pa of `Modelica.Fluid.Vessels.ClosedVolume` with the same volume, start and spray |
| `TRANSFORMTest.Fluid.Volumes.Pressurizer_NoFlowReversal` | `allowFlowReversal = false`: one vessel at 70 bar gives off steam, another water, to lines of another enthalpy | pressure at 100 s as that of saturated water and steam in one volume, integrated outside Modelica with IAPWS-IF97, within 3e-4; levels within 2 cm (up to 6 mm higher, as steam bubbles stay in the water for 0.5 s) |
| `TRANSFORMTest.Fluid.Volumes.Pressurizer_WallStart` | `Pressurizer_withWall`: a wall that takes in 500 kW and touches the fluid, and one that starts at 450 K and gives nothing to it | start at the saturation temperature by IAPWS-IF97 within 2e-5; heating of one heat capacity by hand within 1e-5; the rest is regression-locked only |
| `TRANSFORM.Fluid.Volumes.Examples.Pressurizer_Test`, `Pressurizer_withWall_Test` | a pressurizer at rest, and one with a wall on a loop; the spray flow is zero in both | compared with their baselines |

`ClosedVolume` keeps liquid and vapor in equilibrium. The comparison holds for that vessel because
the falling pressure keeps both regions saturated and the test lets bubbles and droplets leave their
region within about a second. In the other three the regions are not saturated,
and only the energy is checked.

Not covered by a test: reversed flow at the spray port, heat and mass transfer at the liquid surface together with spray, the spray port of `Pressurizer_withWall`.

![Left: pressure with subcooled spray, beside the Modelica Standard Library vessel. Right: the energy the spray brings and the energy the fluid gains, for the three sprays into a saturated vessel](figure.svg)
