# Nusselt numbers of tube banks, rectangular ducts and pipes

Functions of `TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase`. Liquid metals are on the page
[heat-transfer-correlations](../heat-transfer-correlations/README.md).

## Flow across tube banks

`ExternalFlow.Nu_Grimison_FlowAcrossTubeBanks`, with the pitch $S_T$ in a row and $S_L$ between rows and the Reynolds number $Re$ in front of the bank:

$$Nu = 1.13\, C_1 C_2\, Re_{max}^m\, Pr^{1/3}, \qquad \frac{Re_{max}}{Re} = \begin{cases} S_T/(S_T - D) & \text{narrowest gap in the row} \\ S_T/(2 (S_D - D)) & \text{on the diagonal, staggered tubes only} \end{cases}, \qquad S_D = \sqrt{S_L^2 + S_T^2/4}$$

$C_1$ and $m$ are interpolated between the points of the table for the two pitches, and $C_2$ corrects for fewer than ten rows.

The source has no values for ten of the 32 staggered pairs: $S_L/D$ = 0.6 with $S_T/D$ = 1.25, 1.5 and 2; 0.9 with 1.25 and 1.5; 1 with 1.25, 2 and 3; 1.125 with 1.25 and 1.5. The function fills them from the
neighbors in $S_L/D$: the next value, or the mean of the values on both sides. The test uses no filled pair, so nothing confirms the function there.

## Laminar flow in a rectangular duct

`InternalFlow.Nu_Laminar_Local_Developed_Rectangular` holds two polynomials in the ratio of the sides. The exact values follow from the energy equation of developed flow,

$$u \frac{\partial T}{\partial z} = a \left(\frac{\partial^2 T}{\partial x^2} + \frac{\partial^2 T}{\partial y^2}\right)$$

with the laminar velocity $u(x, y)$: an eigenvalue problem for a constant wall temperature, and $\partial T/\partial z$ = constant with one wall temperature around the duct for a constant heat flux.

| Ratio of the sides | Constant wall temperature, exact | Function | Constant heat flux, exact | Function |
| --- | --- | --- | --- | --- |
| 0.1 | 5.908 | 5.911 | 6.785 | 6.788 |
| 0.55 | 3.289 | 3.287 | 3.997 | 3.998 |
| 1 | 2.978 | 2.979 | 3.608 | 3.607 |

The coefficients for a constant wall temperature have not been found in a printed source; only this solution confirms them.

## Pipes

- `InternalFlow.Nu_SiederTate`: $Nu = 0.027\, Re^{0.8} Pr^{1/3} (\mu/\mu_{wall})^{0.14}$. The factor 0.027 is that of the *Handbook of Heat Transfer*, as quoted by the Python library `ht`; other books give 0.023. By the account
  of `ht` the equation is not in the paper of Sieder and Tate (1936). The test checks the equation, not which factor is right.
- `InternalFlow.Nu_Overall_Local_Developed_Circular` joins a laminar and a turbulent Nusselt number at the distance $x$ from the start of heating, smoothly between $Re$ = 2300 and 10000; at 6150 it is the mean of both. Laminar at a constant wall temperature, and laminar for a constant heat flux:

$$Nu_{lam,T} = \left[3.66^3 + 0.7^3 + \left(1.077\, (Re\, Pr\, d/x)^{1/3} - 0.7\right)^3\right]^{1/3}$$

$$Nu_{lam} = \left[4.354^3 + 1 + \left(1.302\, (Re\, Pr\, d/x)^{1/3} - 1\right)^3\right]^{1/3}$$

- `InternalFlow.Nu_Turbulent_Local_Developed` is the turbulent one, for a wall of the roughness $e$; below 0.09 mm it takes the equation for smooth pipes, above 0.11 mm that for rough ones. The bracket is the
  higher heat transfer behind the start of heating, the local form of the equation as in the VDI Heat Atlas and in `Modelica.Fluid.Pipes.BaseClasses.HeatTransfer.LocalPipeFlowHeatTransfer`:

$$Nu_{turb} = \frac{(\xi/8)(Re - Re_0) Pr}{1 + 12.7 \sqrt{\xi/8}\, (Pr^{2/3} - 1)} \left[1 + \frac{1}{3} \left(\frac{d}{x}\right)^{2/3}\right], \qquad Re_0 = 0 \text{ (smooth)}, \; 1000 \text{ (rough)}$$

$$\text{smooth:} \quad \xi = \left(1.8 \log_{10} Re - 1.5\right)^{-2}$$

$$\text{rough:} \quad \xi = \left[-2 \log_{10}\left(g - \frac{5.02}{Re} \log_{10}\left(g + \frac{13}{Re}\right)\right)\right]^{-2}, \qquad g = \frac{2 e}{7.54\, d}$$

The denominator for rough pipes is kept at 0.45 or more, a value it goes below only for a Prandtl number under 0.5, outside the range of the equation, or a relative roughness above 0.1. The functions take the size of the Reynolds number, so flow in
either direction has the same Nusselt number.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.SinglePhase_Nusselt` | aligned tubes in 4 rows and staggered tubes in 2 and 12 rows, with either gap the narrowest, $Re$ 2000 to 8000 in front of the bank; ducts with ratios of 0.1 to 1; a rough pipe at $Re$ 1500 to 10800; laminar flow 400 diameters from the inlet at constant wall temperature; a smooth pipe 1.5 diameters from the inlet at $Re$ 11000 to 41000 and 5 diameters from it at 1e5 to 2e5; $\mu/\mu_{wall}$ from 0.5 to 2.5 | the equations and tables written out outside Modelica within 1e-6; the exact values of the duct within 1e-3 |
| `TRANSFORMTest.HeatAndMassTransfer.HeatTransfer.Nusselt_PipesAndDuctsLimits` | pipe functions with a negative Reynolds number, laminar to turbulent; ducts by the ratio of the longer to the shorter side, 1.25 to 8; a pipe with a relative roughness of 0.06 for a Prandtl number of 0.1 to 1 | the equations with the size of the Reynolds number within 1e-6; ducts of 2, 3, 4 and 8 to 1 within 8e-3 of the printed table, 5.60 and 6.49 at 8 to 1; the value below a Prandtl number of 0.5, outside the range of the equation, is regression-locked |
| `TRANSFORMTest.Fluid.ClosureRelations.TubeBank_Grimison` | the tube bank in a pipe | see [wall-heat-transfer-models](../wall-heat-transfer-models/README.md) |

## References

- Incropera, F. P. and DeWitt, D. P. *Fundamentals of Heat and Mass Transfer*, 6th edition, 2007 (tube banks, Tables 7.5 and 7.6).
- Nellis, G. and Klein, S. *Heat Transfer*, 2009 (duct, equations 5-82 and 5-83).
- *VDI Heat Atlas*, 2nd edition, 2010 (pipes, laminar and smooth turbulent).
- Rohsenow, W. M., Hartnett, J. P. and Cho, Y. I. *Handbook of Heat Transfer*, 3rd edition, 1998, as quoted by the Python library `ht` (Sieder-Tate).
