# Baffled shell side by the Bell-Delaware method

`BaffledShell_BellDelaware`, the heat transfer model and the flow model for the shell side of
`HeatExchangers.GenericDistributed_HX`, and the functions they use. The method is that of the VDI Heat Atlas
(Gaddis and Gnielinski, 2nd edition, 2010, parts G8 and L1.5) for a shell with segmental baffles.

## Heat transfer

For $l = \pi d_o/2$ and the velocity $w$ in the empty shell, $w = \dot m/(\rho D_i S)$, with the void fraction $\psi$ of a tube row:

$$Re_{\psi} = \frac{w\, l\, \rho}{\psi \mu}, \qquad Nu = 0.3 + \sqrt{Nu_{lam}^2 + Nu_{turb}^2}$$

$$Nu_{lam} = 0.664 \sqrt{Re_\psi} Pr^{1/3}, \qquad Nu_{turb} = \frac{0.037\, Re_\psi^{0.8} Pr}{1 + 2.443\, Re_\psi^{-0.1} (Pr^{2/3} - 1)}$$

$$\alpha = f_A f_G f_L f_B f_P\, Nu\, \lambda/l$$

The factors stand for the tube arrangement ($f_A$), the baffle window ($f_G$), the leakage through the gaps of the
baffles ($f_L$), the bypass around the bundle ($f_B$) and the viscosity near the wall ($f_P$). All areas use the distance $S$
between baffles, also next to the tube sheets. Each volume has its own coefficient, from its own properties.

## Pressure loss

$$\Delta p = (n_B - 1) \Delta p_Q + \Delta p_{QE,a} + \Delta p_{QE,b} + n_B \Delta p_F + \Delta p_{S,a} + \Delta p_{S,b}$$

for $n_B$ baffles, with the cross flow between two baffles $\Delta p_Q$, at the ends $\Delta p_{QE}$, in a window $\Delta p_F$ and in a
nozzle $\Delta p_S$. The equations of the parts are on the page of
`Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide`. A flow segment of the model has the share of
$\Delta p$ that it has of the length, so the sum hardly depends on the number of volumes. The heat flow does depend on it, as in every heat exchanger divided along its length. Two factors of the method have a step at a Reynolds
number of 100; it is joined smoothly between 80 and 120. The loss rises steadily with the flow for $\mu_w/\mu$ up to about 50, and the flow can be calculated from the loss up to about 30, both for tube pitches of at least 1.2 tube diameters.

## Tests

The reference values are an own calculation of the published equations outside Modelica.

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatExchangers.BaffledShell_WorkedExamples` | coefficient of a shell with 66 tubes; total loss of a shell with 258 tubes and its five parts | within 1e-6 |
| `TRANSFORMTest.HeatExchangers.BaffledShell_Losses` | end spacings of 1.25 and 1.6 times the central one, sealing strips, two nozzle sizes; loose tube holes without a gap at the shell, with the narrowest gap to the next tube row; in-line tubes, one row of them in a window; full reverse to full forward flow; flow from loss and loss from flow; their derivatives | within 1e-6, derivatives integrated within 0.01 Pa and 1e-5 kg/s |
| `TRANSFORMTest.HeatExchangers.BaffledShell_FlowModel` | the flow model alone with a salt that rises and cools along two segments of unequal length, wall colder than the salt, both flow directions: friction loss and static head of each segment, pressure at the end | within 1e-6 |
| `TRANSFORMTest.HeatExchangers.BaffledShell_Volumes` | the heat exchanger with 1, 5 and 20 volumes, both flow directions: loss, coefficient, mass of water in the shell | the same for all three, within 1e-5 |

The first test also compares with the results of the two worked examples of the VDI Heat Atlas, as typed in older
examples of the library. **They were not confirmed from the book.**

| Worked example | Target | Calculated |
| --- | --- | --- |
| heat transfer coefficient, W/(m2 K) | 3324 | 3311 (-0.4 %) |
| pressure loss, Pa | 3200 | 3185 (-0.5 %) |

## Comparison with measurements

Cieslinski et al. (*Energies* 2026, 19(7), 1760) measured a shell of 200.2 mm with 85 tubes of 12 mm and 9 baffles, and compared
the VDI method with the results: its heat transfer coefficient is 33 to 37 % above the measured one, its pressure loss about 20 % below.

The functions of this library, for their shell without gaps at the baffles (run A) and with a gap of 0.12 mm at the tubes (run B):

| Run | Hot water, kg/s | Coefficient, W/(m2 K) | Loss without nozzles, Pa |
| --- | --- | --- | --- |
| A | 0.82 | 4560 to 4740 | 930 to 1070 |
| A | 2.707 | 10250 to 10650 | 9210 to 10590 |
| B | 0.82 | 4220 to 4430 | 740 to 830 |
| B | 2.707 | 9490 to 9960 | 7260 to 8160 |

For run A at 2.707 kg/s the measured coefficient is about 8100 W/(m2 K), read from a figure of the paper: the calculated one is 27 to 31 %
above it. This is a check of the size, not a test: the paper does not give the number of tube rows, the tubes in the
windows or the bundle diameter, so these were assumed (the ranges are for two tube layouts), and so were the mean temperatures of
water (74 degC) and wall (50 degC). The loss cannot be compared, because most of the measured loss is in the nozzles and their
diameter is not given.

## Not covered

- Several tube passes with a temperature difference between them.
- Measured values that are given as numbers together with the full geometry.
