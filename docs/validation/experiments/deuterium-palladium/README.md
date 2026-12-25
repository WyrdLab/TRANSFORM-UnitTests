# Deuterium through a palladium membrane

**In short:** TRANSFORM's parts for uptake and diffusion calculate the same as TMAP8, a code made for this purpose. With the uptake law fitted in earlier work,
the flow is within 30 % of the measurement up to 0.2 Pa and up to 2.1 times too high at 3.4 Pa. **With textbook data for clean palladium it is 3 to 8
times too high at the pressures for which the data were measured, and up to 90 times below them.** TRANSFORM assumes that gas and metal are always in equilibrium at the surface. For
thin metal at low pressure that probably does not hold.

![Deuterium flow over the pressure for three membranes, measured and calculated](figure.svg)

## The experiment

Kizu and coworkers held palladium foils 25 and 50 µm thick at 825 to 865 K between two vacuum chambers. Deuterium gas at 0.00024 to 3.4 Pa stood on one
side; pumps took it away on the other. They measured the steady flow through the foil at 11 to 13 pressures for each of three foils.

## The model

| Part | How it is calculated |
| --- | --- |
| Gas before the foil | the measured pressure |
| Uptake and release at the two surfaces | `HeatAndMassTransfer.Resistances.Mass.SolubilityInterface`: equilibrium, atoms in the metal $C = K\,p^{\,n}$ |
| Palladium | `HeatAndMassTransfer.DiscritizedModels.HMTransfer_1D`, 5 layers, steady, one temperature |
| Chamber behind the foil | pumped at 0.1 m³/s |

It is calculated twice, with two sets of data for the uptake:

| Curve | Exponent $n$ | Data |
| --- | --- | --- |
| Fitted uptake | 0.9297 | the values that the validation of TMAP7 and TMAP8 uses for this experiment. They were chosen to match it, so this curve is no prediction |
| Clean palladium | 0.5 (Sieverts' law) | permeability $2.20\cdot10^{-7}\,e^{-1885/T}$ mol/(m s Pa$^{0.5}$) for hydrogen, divided by $\sqrt 2$ for deuterium. It was measured between 300 and 709 K and at 0.04 to 7 Pa, so it is extrapolated here in temperature, and in pressure for the lowest points |

In a steady state only the product of diffusion coefficient and solubility counts, so the diffusion coefficient is the same for both.

## Results

Calculated flow over measured flow:

| Foil | Fitted uptake, up to 0.2 Pa | Fitted uptake, at 3.4 Pa | Root mean square error: TRANSFORM (TMAP8, published) | Clean palladium |
| --- | --- | --- | --- | --- |
| 50 µm, 825 K | 0.83 to 1.11 | 1.59 | 24 % (24 %) | 2.8 to 90 |
| 25 µm, 825 K | 0.73 to 0.94 | 1.74 | 32 % (31 %) | 3.1 to 53 |
| 25 µm, 865 K | 0.91 to 1.22 | 2.06 | 48 % (48 %) | 2.7 to 37 |

- **The calculation is right.** At the 14 pressures of the published TMAP8 results, the formula for steady diffusion gives the same flow within 0.01 %, and TRANSFORM
  agrees with that formula just as well.
- **The assumption at the surface is not.** With equilibrium at clean surfaces the flow would rise with the square root of the pressure.
  Measured, it rises almost in proportion to the pressure at first. The usual explanation is that gas molecules split up or recombine too slowly at the surface.
- **One observation does not fit that explanation:** the thinner foil lets through about twice as much, which is what diffusion alone would give. Whether the
  two foils had different surfaces is not known, so the cause stays open.

## What this means for a model

- Thick walls, high pressures (roughly atmospheric): equilibrium at the surface is the usual assumption, and `SolubilityInterface` is made for it. This
  experiment does not test that range.
- Thin metal at low pressure: `SolubilityInterface` with textbook data gives a flow that is far too high. For tritium losses that is the safe side; for a
  pump or a separator it is not. TRANSFORM has no model for the speed of splitting and recombination.

## Tests

| Test | What it checks |
| --- | --- |
| `TRANSFORMTest.Experiments.PalladiumMembrane_Deuterium` | the flow with the fitted uptake against the measurement at the 24 pressures up to 0.2 Pa, within 30 %; all six flows stay as calculated here |

## References

- K. Kizu, A. Pisarev, T. Tanabe. *Co-permeation of deuterium and hydrogen through Pd.* Journal of Nuclear Materials 289 (2001) 291–302. The measured points were read
  from its figures by the authors of TMAP8 ([validation case val-2e](https://mooseframework.inl.gov/TMAP8/verification_and_validation/val-2e.html)).
- J. Ambrosek, G. R. Longhurst. *Verification and Validation of TMAP7.* INEEL/EXT-04-01657, Idaho National Laboratory, 2008. Fitted uptake.
- S. A. Steward. *Review of Hydrogen Isotope Permeability Through Materials.* UCRL-53441, Lawrence Livermore National Laboratory, 1983. Clean palladium, from Koffler et al., 1969.
