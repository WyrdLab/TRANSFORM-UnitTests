# PID, PI and P controllers, the on-off control of a tank, and feed forward signals

`TRANSFORM.Controls.LimPID` is a P, PI, PD or PID controller with limited output, made from
`Modelica.Blocks.Continuous.LimPID`. `LimPIDold` is its earlier form (obsolete, removed in 1.5.0). `LimPID_Hysteresis` and
`LimPID_HysteresisTimer` use a `LimPID` while they are on. `PI_Control2` and `PID_Control2` are the same
controllers without limits, built from single blocks. `PI_Control`, `P_Control` and `P_Control2` have no limits either.
`TankLevelControl` opens the drain of a tank above one level and closes it below another.

## Equations

With the set point $u_s$, the measurement $u_m$, the factors $k_s$ and $k_m$, the weight $w_p$, the
bias $y_b$ and the feed forward signal $u_{ff}$, the output within its limits is

$$y = k\,(P + I + D) + y_b + k_{ff}\,u_{ff}$$

$$P = w_p k_s u_s - k_m u_m, \qquad \frac{dI}{dt} = \frac{k_s u_s - k_m u_m}{T_i}$$

At a limit the integral part gets a term that stops it from growing (anti-windup, `Ni`).

The derivative part is a filtered derivative with the time constant $T_d/N_d$:

$$D \approx T_d \frac{d}{dt}\left(-k_m u_m\right) \quad \text{with derMeas = true (default)}$$

$$D \approx T_d \frac{d}{dt}\left(w_d k_s u_s - k_m u_m\right) \quad \text{with derMeas = false}$$

Both oppose the movement of the measurement, which damps the loop. With `derMeas = true` a step of the
set point gives no peak from the derivative part, whatever $w_d$ is. With $w_d = 0$ (the default) the
two choices are the same, except for the start value `xd_start` of the filter: with `derMeas = true` it
stands for $k_m u_m$, with `derMeas = false` for $-k_m u_m$.

With `initType = InitialOutput` the controllers start at $y$ = `y_start`: the derivative part starts at 0 and
the start value of the integral part $I$ follows from $y$; `xi_start` and `xd_start` are not used. With the other choices the integral part starts at `xi_start`, except with `SteadyState`. With `NoInit` the filter starts at its input, so that the derivative part is 0, unless `xd_start` is given.

`PI_Control` is $y = y_b + K_c\,e + \frac{K_c}{T_i}\,x$ with the error $e = k_s u_s - k_m u_m$ and $dx/dt = e$. The gain $K_c$ is $k$, or $-k$ with
`directActing = false`. For an error $e_0 + e_1 t$ the integral is $x = x_0 + e_0 t + e_1 t^2/2$; with `InitialOutput`,
$x_0 = (y_{start} - y_b - K_c e_0)\,T_i/K_c$. `P_Control` and `P_Control2` are the same without the integral.

The hysteresis controllers are on from the time the control error rises above `eOn` until it falls below `eOff`, and give 0 while they are off. The error inside is then 0 too, for any $k_s$ and $k_m$, so that the integral part keeps its value. The
control error is $u_s - u_m$ for either sign of the gain, and $u_m - u_s$ with `directActing = false`, which also turns the sign of the gain, as for a cooler. `LimPID_HysteresisTimer` also stays off for at least `minOffTime`.

With a constant inflow and the two constant drain rates of `TankLevelControl`, the level is a zigzag line between its limits.

`FeedForward.getOpening_ValveIncompressible` solves $\dot m = f(y)\,A_v \sqrt{\rho\,\Delta p}$ for the opening $y$ of a valve with the characteristic $f$, where the root is regularized near zero. `getRPM_centrifugalPump` solves
$\Delta p/\rho = a q^2 + b q\,r + c\,r^2$ for the speed ratio $r$, with the volume flow rate $q = \dot m/\rho$ and the parabola $a q^2 + b q + c$ fitted to the head curve times $g$ at the nominal speed.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Controls.LimPID_DerivativeOfMeasurement` | `LimPID` (with a positive gain and `wd = 1`, and with a negative gain), `LimPIDold`, `LimPID_Hysteresis` and `LimPID_HysteresisTimer`, all with `derMeas = true`, each in a loop with the plant $1/((10 s + 1)(2 s + 1))$; set point step and load step | the five measurements follow the loop with `Modelica.Blocks.Continuous.LimPID` (`wd = 0`): the integral of the squared differences over 80 s stays below 1e-8 |
| `TRANSFORMTest.Controls.LimPID_Hysteresis_Direction` | both hysteresis controllers with `directActing = false`, and `LimPID_Hysteresis` with `true`, as P controllers, while the measurement swings around the set point | the times of switching and the integral of the output by hand, within 1e-5 |
| `TRANSFORMTest.Controls.LimPID_Hysteresis_NegativeOutput` | both hysteresis controllers with a negative gain and a negative output that heats: two volumes near 310 K while the surroundings change | the heat balances integrated outside Modelica: temperatures within 1e-6, outputs within 1e-5 |
| `TRANSFORMTest.Controls.PI_PID_InitialOutput` | `PI_Control2` and `PID_Control2` (derivative of the measurement, and of the error with `directActing = false`), started at a given output, with a measurement that rises steadily | the output agrees with the solution of the equations by hand within 5e-4 |
| `TRANSFORMTest.Controls.PID_DerivativeStart` | `LimPID` (PID, PD with $k_m = k_s = 0.5$, without a derivative time, and with `xd_start` given), `PID_Control2` (also with the derivative of the error and `xd_start` given) and `LimPID_Hysteresis` with `NoInit`, a measurement that starts at 499 and rises | the exact solution of the three parts by hand within 1e-5, from the first moment on |
| `TRANSFORMTest.Controls.P_PI_TankLevel` | `P_Control`, `P_Control2` and `PI_Control` (started at an output and at an integral, both directions of action) with a set point and a measurement that both change; `TankLevelControl` on a tank through two cycles | the exact solutions above within 1e-5 |
| `TRANSFORMTest.Controls.FeedForward_Inverse` | the opening of a linear valve while its pressure drop falls to a quarter, of a quadratic one with a Kv value and reversed flow, and of one with a Cv value; the speed of a pump with four points of its head curve, and of two more with the implicit equation, one of them from rest | the equations above solved outside Modelica, within 1e-6, with $A_v = 27.7\cdot 10^{-6} K_v$ and $24.0\cdot 10^{-6} C_v$ as in the valves |
| `TRANSFORMTest.Controls.Integral_StartAndOff` | the integral part of both hysteresis controllers with $k_s \ne k_m$, also $k_s = 0$, while they are off, and the start of `PI_Control2`, `PID_Control2` and `LimPIDold` at `xi_start` | the integrals by hand, within 1e-5 |
| `TRANSFORM.Controls.Examples.LimPID_Test` | `derMeas = false`, positive and negative gain, beside `Modelica.Blocks.Continuous.LimPID` | compared with its baseline |
| `TRANSFORM.Controls.Examples.LimPID_withReset_Test` | the resets of the integral part | compared with its baseline |

Not covered by a test: a steady state start of `PI_Control`, a `PD` controller in a closed loop, the hysteresis
controllers switching with a derivative part or with `derMeas = false`, and with `derMeas = true` an
active limit, a reset and an `initType` other than `InitialState` and `NoInit`.

![Left: measurement of the loop with LimPID and with the Modelica Standard Library controller. Right: the derivative part of both outputs after the load step](figure.svg)
