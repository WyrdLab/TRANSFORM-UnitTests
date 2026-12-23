# Plate and printed circuit heat exchangers: channels, areas and flow

`TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.CompactPlateHX` and
`PrintedCircuitHX` give `HeatExchangers.GenericDistributed_HX` the areas of one unit of channels. `plateStructure` is the
order of the channels in the unit; `nParallel` of the heat exchanger is the number of units. "Tube" and "shell" are the
two fluids. Each fluid splits evenly over its channels.

## Compact plates

A channel has the height $h$, the width $W$ and the length $L$. Heat passes through every plate that lies between a tube
and a shell channel, and not through the outer faces of the unit:

| `plateStructure` | Tube channels | Shell channels | Plates between them | Area of each side |
| --- | --- | --- | --- | --- |
| `Tube-Shell`, `nPairs` = $n$ | $n$ | $n$ | $2n - 1$ | $(2n - 1)\,W L$ |
| `Tube-Shell-Tube` | 2 | 1 | 2 | $2\,W L$ |
| `Shell-Tube-Shell` | 1 | 2 | 2 | $2\,W L$ |

The flow area of a channel is $W h$ and its wetted perimeter $2(W + h)$. A stack of alternating channels is one unit with
`nPairs` pairs; $n$ separate units of one pair have only $n$ plates.

## Printed circuits

The channels are half circles of radius $r$ in the faces of the plates, with the flow area $\pi r^2/2$ and the wetted
perimeter $P = (2 + \pi)\,r$. Each channel transfers heat through its whole wall, $P L$,
also at the outside of a unit, where the metal has to lead the heat around the channel:

| `plateStructure` | Area of the tube side | Area of the shell side |
| --- | --- | --- |
| `Tube-Shell` | $P L$ | $P L$ |
| `Tube-Shell-Tube` | $2\,P L$ | $P L$ |
| `Shell-Tube-Shell` | $P L$ | $2\,P L$ |

With a metal that conducts well this is exact. With real metal the far side of a channel transfers less. A two-dimensional
calculation of the heat conduction in the metal shows how much (finite elements, a repeated stack, channels of 2 mm, stainless
steel with 16 W/(m·K), the same coefficient on both sides). Heat flow of the library's areas and wall resistance, divided by the
calculated one:

| Coefficient, W/(m²·K) | Tube-Shell | Shell-Tube-Shell | Tube-Shell-Tube | Tube-Shell-Tube with half the wall for the outer channels |
| --- | --- | --- | --- | --- |
| 300 | 1.01 | 1.02 | 1.02 | 0.77 |
| 1000 | 1.01 | 1.05 | 1.06 | 0.80 |
| 3000 | 1.01 | 1.11 | 1.16 | 0.88 |
| 10000 | 1.03 | 1.19 | 1.35 | 1.05 |

This is for plates of 1.6 mm and a pitch of 2.5 mm. With the default shape, plates of $2r$ and a pitch of $2r$, neighbouring
channels touch and no metal is left between them: Tube-Shell-Tube then gives 1.13 at 300, 1.28 at 1000 and 1.47 at
3000 W/(m²·K), and Tube-Shell 1.02, 1.05 and 1.11. Give the real pitch, and with high coefficients use Tube-Shell, or raise the wall
resistance with `CF_th_wall`.

## The wall

`GenericDistributed_HX` models the wall between the fluids as one cylinder per tube channel, with the hydraulic diameter of the
channel. For wide plates its resistance is much larger than that of the plate. With channels of 131 mm x 2.18 mm, stainless plates of
0.5 mm and 3000 W/(m²·K) on both sides, the conductance (UA) is 26 % too small for one pair of channels and 42 % for a stack; with
0.1 mm plates it is 7 % and 14 %. The areas of the fluids are not affected.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatExchangers.PlateChannels_Layouts` | heat flow of plate channels ordered Tube-Shell-Tube and Shell-Tube-Shell and of a stack of 3 pairs, with given coefficients (15 and 5 W/(m²·K)); pressure drop of both sides | heat flow within 0.3 % of a heat balance by hand, laminar pressure drop within 1e-6 |
| `TRANSFORMTest.HeatExchangers.PrintedCircuit_Layouts` | the same for printed circuit channels ordered Tube-Shell-Tube and Shell-Tube-Shell | heat flow within 0.3 % of a heat balance by hand with the whole wall, pressure drop within 1e-6 |
| `TRANSFORM.HeatExchangers.Examples.OilWater_PTHX` | the plate heat exchanger of a textbook example: a stack of 60 channels, oil and water | the oil leaves at 61.3 °C; 60 °C in the book |
| `TRANSFORM.HeatExchangers.Examples.OilWater_PCHX` | printed circuit channels ordered Tube-Shell-Tube with the same fluids | regression-locked only |

Not covered by a test: the resistance of the wall, and the heat led around printed circuit channels at high coefficients.

![Left: heat flow of the tests against the hand calculation; right: heat flow of printed circuit channels against the conduction calculation, for the whole and for half the wall of the outer channels](figure.svg)

## References

- Incropera, F. P. and DeWitt, D. P. *Fundamentals of Heat and Mass Transfer*, Example 11.2.
