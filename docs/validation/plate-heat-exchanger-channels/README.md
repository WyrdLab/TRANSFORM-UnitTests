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

With a metal that conducts well this is exact. With real metal the far side of a channel transfers less; see the next section.

## The wall

The wall between the fluids is flat, with the resistance $s/(k\,w\,L)$ and the heat capacity $\rho c_p\,s\,w\,L$, where $s$ is its thickness and $w$ its
width per tube channel (`widths_wall` in the geometry):

| Geometry | Thickness $s$ | `Tube-Shell` | `Tube-Shell-Tube` | `Shell-Tube-Shell` |
| --- | --- | --- | --- | --- |
| `CompactPlateHX` | `th_wall` | $(2n - 1)\,W/n$ | $W$ | $2\,W$ |
| `PrintedCircuitHX` | mean of $t - \pi r^2/(2p)$ of the two plates | $2\,p$ | $p$ | $2\,p$ |

Here $t$ is the thickness of a printed circuit plate and $p$ the pitch of its channels: $s$ is the thickness that is left when the metal between and
below the channels is spread evenly. A pair of printed circuit channels stands for a pair in a stack, with a wall on both sides of each channel;
its wall then has exactly the volume of the metal. The outer plates of a `CompactPlateHX` unit, and one of the three plates of a printed circuit
unit of three, are not included in the heat capacity.

A geometry with `use_flatWall = false` has a round tube as wall, which is the default for all other geometries.

For printed circuits the flat wall and the whole wall of each channel are approximations. A two-dimensional calculation of the heat conduction in
the metal shows how good they are (finite elements, a repeated stack, channels of 2 mm, stainless steel with 16 W/(m·K), the same coefficient on
both sides). Heat flow of the library's areas and wall, divided by the calculated one:

| Coefficient, W/(m²·K) | Tube-Shell, plates 1.6 mm | Tube-Shell, plates 3.2 mm | Orders of three channels, plates 1.6 mm | Tube-Shell-Tube with half the wall for the outer channels |
| --- | --- | --- | --- | --- |
| 300 | 1.01 | 1.01 | 1.01 | 0.76 |
| 1000 | 1.00 | 1.00 | 1.04 | 0.79 |
| 3000 | 0.99 | 0.99 | 1.08 | 0.83 |
| 10000 | 0.98 | 0.98 | 1.11 | 0.90 |

This is for a pitch of 2.5 mm. With the default shape, plates of $2r$ and a pitch of $2r$, neighbouring channels touch and no metal is left
between them. Tube-Shell then gives 1.06 at 300 and 1.10 at 10000 W/(m²·K), the orders of three channels 1.41 and 1.32. Give the real pitch, and with high
coefficients use Tube-Shell, or raise the wall resistance with `CF_th_wall`.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatExchangers.PlateChannels_Layouts` | heat flow of plate channels ordered Tube-Shell-Tube and Shell-Tube-Shell and of a stack of 3 pairs, with given coefficients (15 and 5 W/(m²·K)); pressure drop of both sides | heat flow within 0.3 % of a heat balance by hand, laminar pressure drop within 1e-6 |
| `TRANSFORMTest.HeatExchangers.PrintedCircuit_Layouts` | the same for printed circuit channels ordered Tube-Shell-Tube and Shell-Tube-Shell | heat flow within 0.3 % of a heat balance by hand with the whole wall, pressure drop within 1e-6 |
| `TRANSFORMTest.HeatExchangers.PlateWall_Exchangers` | heat flow and stored heat with plates of 0.5 mm and high coefficients in `GenericDistributed_HX`, `_withMass` and `_Rwall`, two in parallel; the resistances in `summary`, also with a correction factor `CF`; the wall conductivity of `_Rwall` | within 0.01 % of a heat balance by hand |
| `TRANSFORMTest.HeatExchangers.Distributed_TwoSurfaces` | round tubes in `GenericDistributed_HX` and `_withMass` with one radial node in the wall, no conduction along the tube, two transfer surfaces on each side and two trace substances that pass through the wall and enter through the second surfaces | at 200 s the heat flow and the outlet concentrations match the balances of the four volumes with the exact resistance of a round wall within 1e-3, the outlet temperature within 0.02 K |
| `TRANSFORMTest.HeatExchangers.Distributed_HeatFlows` | the heat flows in `summary` of `GenericDistributed_HX`, `_withMass` and `_Rwall`: round tubes, two exchangers in parallel, the wall in balance with both fluids at the start, heat into a second surface of the shell side; `_withMass` also without heat transfer to the shell side | at 0 s and at 400 s within 0.1 % of the thermal resistances and the balances of the volumes, solved outside Modelica; the heat that the wall has taken up within 0.1 % |
| `TRANSFORMTest.HeatExchangers.TubePasses_TwoPipes` | one shell pass and two tube passes, built from a shell pipe with two heat transfer surfaces and a tube pipe that turns once; constant properties and coefficients, 5 and 10 volumes along the shell | heat flows and the temperature where the tubes turn match the balances of the volumes, solved outside Modelica, within 1e-5; continued to volumes of size zero the heat flow matches the effectiveness of this arrangement (Incropera and DeWitt, chapter 11) within 3e-3 |
| `TRANSFORMTest.HeatExchangers.Distributed_FluidsAtRest` | the same three models start with both fluids at rest and without heat transfer, then flows and heat transfer start; heat flow and thermal resistances in `summary` at the end | matches thermal resistances and balances of the volumes, solved outside Modelica, within 0.1 % |
| `TRANSFORMTest.HeatExchangers.Distributed_OneVolume` | the same exchangers with one volume on each side, one trace substance and conduction along the tube turned off | at 200 s the heat flow and the outlet concentration match the balances of the two volumes with the exact resistance of a round wall within 1e-3, the outlet temperature within 0.02 K |
| `TRANSFORMTest.HeatExchangers.PlateWall_Layouts` | the same for Tube-Shell-Tube in parallel flow, a stack of 3 pairs, and round tubes | plates within 0.01 %, round tubes 0.2 % |
| `TRANSFORMTest.HeatExchangers.PrintedCircuit_Wall` | heat flow and stored heat of printed circuit channels, plates of 3.2 mm at 10000 W/(m²·K); the orders of three channels with different pitches (regression-locked only) | heat flow 1.2 % below the conduction calculation, stored heat within 0.1 % |
| `TRANSFORM.HeatExchangers.Examples.OilWater_PTHX` | the plate heat exchanger of a textbook example: a stack of 60 channels, oil and water | the oil leaves at 60.8 °C; 60 °C in the book |
| `TRANSFORM.HeatExchangers.Examples.OilWater_PCHX` | printed circuit channels ordered Tube-Shell-Tube with the same fluids | regression-locked only |

Not covered by a test: plates of different thickness on the two sides of printed circuits.

![Left: heat flow of the tests against the hand calculation; right: heat flow of printed circuit channels against the conduction calculation](figure.svg)

## References

- Incropera, F. P. and DeWitt, D. P. *Fundamentals of Heat and Mass Transfer*, Example 11.2.
