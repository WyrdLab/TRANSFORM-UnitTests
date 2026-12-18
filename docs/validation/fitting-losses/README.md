# Minor losses and buoyancy of the fittings

The fittings in `TRANSFORM.Fluid.FittingsAndResistances` give the pressure drop across a fitting from its
mass flow rate. This page covers the minor (form) loss of `PipeLoss`, `Entrance` and `Exit`, and the
buoyancy-driven flow of `Buoyancy_withFriction` and `Buoyancy_specifyFriction`.

## Equations

Minor loss, with the flow area $A$ of the pipe and the density $\rho$ of the fluid in the fitting:

$$\Delta p_K = K \frac{\dot m |\dot m|}{2 \rho A^2}$$

`PipeLoss` uses `K_ab` while the flow runs from `port_a` to `port_b` and `K_ba` the other way;
`Entrance`, `Exit` and the other fittings with one coefficient use the same `K` both ways. The
coefficient's sign follows the flow direction, with no event at zero flow.

Buoyancy: a vertical or inclined passage with height difference $\Delta z$ = height(`port_b`) - height(`port_a`)
carries the flow that balances the density difference $\Delta \rho = \rho_b - \rho_a$ of the fluid at
its two ends against friction and the loss coefficient $K$:

$$\left(f \frac{L}{D} + K\right) \frac{v |v|}{2} = g\, \Delta z \frac{\Delta \rho}{\rho}$$

The flow runs from `port_a` to `port_b` when $\Delta z\, \Delta \rho > 0$ and the other way when it is
negative. `Buoyancy_withFriction` takes the friction factor $f$ from the Reynolds number (laminar below
`Re_lam`, Swamee-Jain above `Re_turb`); `Buoyancy_specifyFriction` takes a fixed $f$.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.FittingsAndResistances.PipeLoss_MinorLoss` | water at 300 K, the flow set to $\sin(\pi t)$ kg/s, through a `PipeLoss` (D = 0.05 m, `K_ab` = 1, `K_ba` = 2), an `Exit` (`K` = 2) and an `Entrance` (`K` = 1), both 0.05 m; the coefficients of `Exit` and `Entrance` are written as whole numbers | at 1 kg/s forward and backward the three drops match the equation above with the IAPWS-IF97 density (130.139, -260.278, 260.278, -260.278, 130.139 and -130.139 Pa) within 1e-4 |
| `TRANSFORMTest.Fluid.FittingsAndResistances.Buoyancy_Reversal` | water, the near end at 325 K and the far end at $325 + 25 \sin(\pi t)$ K, both at 1 bar. A rising passage (`Buoyancy_withFriction`, +90°, D = 0.05 m, L = 1 m, K = 1) and a falling one (`Buoyancy_specifyFriction`, -90°, f = 0.02, K = 1) | the flows match hand solutions of the equation above with IAPWS-IF97 properties (-0.82826 and 0.68197 kg/s rising, 0.84441 and -0.70825 kg/s falling, at t = 0.5 and 1.5 s) within 2e-3, and pass through zero at t = 1 s |

Not covered by a test: two-phase or compressible flow, and the property state of the buoyancy fittings
when the two ends are at different pressures.

![Left: the three minor losses against time; right: the two buoyancy flows](figure.svg)
