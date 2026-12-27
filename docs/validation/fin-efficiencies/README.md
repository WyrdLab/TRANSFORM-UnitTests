# Fin efficiencies

The models of `TRANSFORM.HeatAndMassTransfer.FinEfficiency` give the efficiency of a fin, the heat it gives off over
that of a fin which has the temperature of its base all over, and the surface it belongs to.

## Equations

With the heat transfer coefficient $\alpha$, the conductivity $\lambda$ and the length $L$:

| Model | $m$ | Efficiency |
| --- | --- | --- |
| `GenericFin`, adiabatic tip, perimeter $P$, cross-section $A$ | $\sqrt{\alpha P/(\lambda A)}$ | $\eta_0 = \tanh(mL)/(mL)$ |
| `GenericFin`, heat at the tip, $a = A/(PL)$ | the same | $(\eta_0 + a)/[(1 + (mL)^2 a\, \eta_0)(1 + a)]$ |
| `StraightRectangular`, thickness $s$ | $\sqrt{2\alpha/(\lambda s)}$ | $\tanh(mL)/(mL)$ |
| `StraightTriangular` | the same | $I_1(2mL)/[mL\, I_0(2mL)]$ |
| `StraightParabolic` | the same | $2/[\sqrt{4(mL)^2 + 1} + 1]$ |
| `SpineRectangular` (round pin) | $\sqrt{4\alpha/(\lambda D)}$ | $\tanh(mL)/(mL)$ |
| `SpineTriangular` (cone) | the same | $2 I_2(2mL)/[mL\, I_1(2mL)]$ |
| `RectangleAnnular`, $r_c = r_2 + s/2$ | $\sqrt{2\alpha/(\lambda s)}$ | $\frac{2 r_1}{m (r_c^2 - r_1^2)} \cdot \frac{K_1(m r_1) I_1(m r_c) - I_1(m r_1) K_1(m r_c)}{I_0(m r_1) K_1(m r_c) + K_0(m r_1) I_1(m r_c)}$ |

Without heat transfer, $mL = 0$, the formulas are 0/0 and their limit is 1. Below $mL = 10^{-3}$ the models use the first
terms of the series, $1 - c\,(mL)^2$ with $c$ = 1/3 (tanh), 1/2 (triangle) and 1/6 (cone), which differ from the formulas by
less than $10^{-12}$. The annular fin uses 1 below $m r_c = 10^{-4}$, within $10^{-7}$ of its formula.

With `use_NonDimensional = true` $mL$ is given ($m r_1$ and $m r_c$ for the annular fin) in place of $\alpha$ and $\lambda$. The sizes still give the surface.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.FinEfficiency`.

| Test | What it checks | Result |
| --- | --- | --- |
| `FinEfficiency_ZeroCoefficient` | all fins while the coefficient falls from 400 W/(m² K) by ten powers of ten and then to 0, with points on both sides of the values where the models go over to the limit | the formulas written out outside Modelica, and 1 without heat transfer, within 1e-6; $(1 - \eta)/(mL)^2$ of the triangular fin within 1e-3 |
| `FinEfficiency_NonDimensional` | all fins with `use_NonDimensional = true` and without a coefficient and a conductivity, while the fin parameter $mL$ rises from 0.4 to 1.4; an annular fin without height | efficiency times area as from the formulas written out outside Modelica, within 1e-6 |
| `FinEfficiency_PinFin`, `FinEfficiency_BesselFins` | efficiency and surface of the round pin, the cone, the triangular and the annular fin at one state | the formulas written out outside Modelica, within 1e-6 |
