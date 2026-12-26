# Compressor energy balance (PartialCompressor)

`TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor` is the base of a compressor: it has the
ports, the shaft and the energy balance, and leaves two equations to the class that extends it, one
for the flow rate and one for the isentropic efficiency `eta_is`.

## Equations

With $h_{in}$ the enthalpy entering at `port_a` and $h_{is}$ the enthalpy after an isentropic
compression to the outlet pressure (`Medium.isentropicEnthalpy`), the enthalpy rise is

$$\Delta h_{ideal} = h_{is} - h_{in}, \qquad \Delta h = \frac{\Delta h_{ideal}}{\eta_{is}}, \qquad h_{out} = h_{in} + \Delta h$$

so `eta_is` is the isentropic efficiency of a compressor, $\eta_{is} = (h_{is} - h_{in})/(h_{out} - h_{in})$.
The fluid leaves at `port_b` with $h_{out}$. The energy balance gives the shaft power
`Q_mech` $= \eta_{mech}\,\omega\,\tau$:

$$0 = \dot m\,(h_{in} - h_{out}) + Q_{mech} \quad\Rightarrow\quad Q_{mech} = \dot m\,\Delta h$$

Below the shaft speed $\omega_s$ (`omega_small`, 1 rad/s by default) torque and enthalpy rise fall to 0. With $u = \omega/\omega_s$ and $P = \dot m\,\Delta h/\eta_{mech}$ the
shaft power at full speed,

$$\tau = \frac{P}{\omega_s}\,u\,(3 - 2|u|), \qquad \Delta h = \frac{\Delta h_{ideal}}{\eta_{is}}\,u^2\,(3 - 2|u|) \qquad (|u| < 1)$$

which meets $P/\omega$ at $\omega_s$ with the same value and slope and always acts against the rotation. The torque is largest at $u = 0.75$, $1.125\,P/\omega_s$: with a flow and a pressure
ratio that do not depend on the speed, a weaker drive stays at a low speed.

In compression ($p_{out} > p_{in}$, $\dot m > 0$) $\Delta h$ and $Q_{mech}$ are positive. For an
ideal gas with constant $c_p$ the outlet temperature is

$$T_{out} = T_{in}\left(1 + \frac{(p_{out}/p_{in})^{R/c_p} - 1}{\eta_{is}}\right)$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Compressor_EnergyBalance` | a compressor that extends `PartialCompressor` with $\eta_{is} = 0.8$ and 2 kg/s imposed; air with constant $c_p$ from 1 bar and 300 K; outlet pressure ramped from 1.5 to 3 bar; shaft at a fixed speed. Tracks the outlet temperature, `dh` and `Q_mech` | the outlet temperature equals the formula above (346.0 K at a pressure ratio of 1.5, 438.2 K at 3); `Q_mech` $= \dot m\,\Delta h > 0$ (92.5 kW at 1.5, 277.8 kW at 3) |
| `TRANSFORMTest.Fluid.Machines.Compressor_StartFromRest` | three such compressors with 3 kg/s from 1 to 2.2 bar, $\eta_{mech} = 0.9$ and `omega_small` = 400 rad/s, each with a rotor: driven from rest by 1500 N·m and by 500 N·m, and turning backward without a drive | speeds by the equation of motion integrated in Python within 0.05 rad/s: 895 rad/s after 6 s, a stop at 103 rad/s, and a slowing from -500 to -9 rad/s; the outlet temperature from 290 K at rest to 381.5 K |

Not covered by a test: reverse flow, a medium whose $c_p$ varies.

![Outlet temperature and shaft power against the pressure ratio, model and formula](figure.svg)
