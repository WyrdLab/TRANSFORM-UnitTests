# Blocks: matrices from vectors, tables, timers, held signals, eased ramps, pulsed sine, test signals

- `TRANSFORM.Blocks.ArrayToMatrix` arranges a vector as a matrix, row by row:
  $y_{ij} = u_{(i-1) n_{col} + j}$.
- `TRANSFORM.Blocks.Sources.EasingRamp` is a ramp whose corners are arcs of a circle. With the height $h$,
  the duration $d$ and the factor `curvature` $c$, the radius (in the plain numbers of output and seconds) is
  $r = c\,d/2$ for $|h| > d$ and $r = c\,(d^2/(4|h|) + |h|/4)$ otherwise. The straight part is tangent to
  both arcs. With `use_RampSlope = false` the arcs start at `startTime` and end at `startTime + d`, and the straight part passes
  through the middle of the ramp; with `true` the straight part has the slope $h/d$, and the ramp starts
  before `startTime` and ends as much later. A falling ramp is the mirror image of a rising one. A height of 0 gives a constant, a
  duration of 0 a step. The slope of the straight part and the ends of the arcs are
  calculated directly, so a ramp of any height and duration starts.
- `TRANSFORM.Blocks.Sources.PulseSine` is `offset` before `startTime`, then the positive half waves of
  $A \sin(2 \pi f (t - t_0) + \varphi)$ on top of `offset`, with `offset` in between.
- `DataTable`, `DataTable_Inputs`, `IntegerTable` and `StringTable` hold values for other components and calculate nothing.
  `Tables.CombiTable1Ds_start` reads a table at one point, with the interpolation and extrapolation of
  `Modelica.Blocks.Tables.CombiTable1Ds`. The result is a parameter and can set a start value.
- `ShapeFactor` splits a signal over an array, $y_i = u\,(s_i + \Delta s_i)$. The run stops if the shares do not add up to 1 within $10^{-10}$; rounding alone leaves them about
  $10^{-16}$ off.
- `OffTimer_DerivativeInformed` gives the time since the input `u` was last false and the signal `s` began to rise (or fall), whichever
  came later. Before the first such moment it is the time since the start of the run.
- `SmoothTransition` passes from $u_2$ to $u_1$: $y = u_2 + (u_1 - u_2)\,\tfrac12 \left(1 + \tanh \tan \frac{\pi x}{2 \Delta x}\right)$ for
  $|x| < \Delta x$. `LinearDependency` is $y = k_0 (k_1 u_1 + k_2 u_2)$.
- `Sources.ExponentialDecay` is $y = y_0\,(f + (1 - f)\,e^{-\lambda (t - t_0)})$ from $t_0$ on and $y_0$ before. `TimerTotal` adds up the time for which its input is true. `RealExpression` takes a signal into a variable.
- `Logical.Latch` stays true once its input has been true. `LatchHold` follows a signal and holds it while its trigger is true. `SwitchHold` takes the value of one of two signals at each change of
  a third and holds it until the next.
- `Noise.PRBS` and `PRTS` step through a sequence of `max_len_seq` or `max_len_seq_ternary`, see [Mathematical functions](../mathematical-functions/README.md); one step lasts $1/f$. `MFBS` has the upper level where
  $\sum_j w_j \cos(2 \pi h_j t/T) > 0$ and changes at the roots of this sum. With the harmonics 1 and 3 and the weights 1 and 0.5 they lie at 1/6, 1/4, 1/3, 2/3, 3/4 and 5/6 of the period $T$. The levels are offset + amplitude (value + bias). With a
  `startTime` before the start of the run all three have the level that belongs to the time since `startTime`.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Blocks.ArrayToMatrix_Sources` | a 2 x 3 and a 3 x 2 matrix; falling ramps with both settings of `use_RampSlope`, height 0, duration 0; a sine with a phase of 60 deg | agrees within 1e-5 with circle and tangent constructed by hand and with the sine |
| `TRANSFORMTest.Blocks.EasingRamp_Sizes` | ramps from 1e-6 to 1e5 high in 2 to 10 s, up and down, with a `curvature` up to 0.95, and two with `use_RampSlope = true`, one of them so round that only its two arcs remain | agree within 1e-6 of the height with circle and tangent by hand |
| `TRANSFORMTest.Blocks.Tables_StartValue` | the four tables; a state that starts at a value of a table; exchanged columns, steps, extrapolation and a held end | interpolation by hand within 1e-6 |
| `TRANSFORMTest.Blocks.ShapeFactor_Sizes` | 7 and 14 equal shares and a sine shape over 4 elements, whose sums are not exactly 1 as rounded numbers; shares that change | by hand within 1e-6 |
| `TRANSFORMTest.Blocks.OffTimer_Transition` | the timer for a rising and a falling signal, the transition between a moving and a fixed signal, a combination with a factor that changes | reset times and formulas by hand within 1e-5 |
| `TRANSFORMTest.Blocks.Hold_Decay` | the three blocks that hold, the timer, a decay that begins late, an expression; `AssertEquality` and `CheckEquality` of `Utilities.Diagnostics` | by hand within 1e-5 |
| `TRANSFORMTest.Blocks.Binary_Ternary_Sequences` | binary sequence of 15 and ternary sequence of 26 steps, a signal of four cosines, over two to three periods; the default generators of `PRBS` for 2, 3 and 5 to 11 bits and of `PRTS` for 4 to 6 digits; integrals of `MFBS` with own weights and with the three sets of weights | division of polynomials modulo 2, recurrence modulo 3, sum of cosines and its roots, calculated outside Modelica, and the known number of ones and of pairs of ones, within 1e-6 |
| `TRANSFORMTest.Blocks.MFBS_SwitchTimes` | level of `MFBS` less than 0.2 ms before and after some of its changes, in two periods of 1 s: default harmonics with the first and third set of weights, and the harmonics 1 and 3 only; its share of the period at the upper level; a sum that only touches zero, one that is very flat where it changes its sign, and one that is below zero for only 5.5 millionths of the period | roots of the sum of cosines, found outside Modelica, or by hand: every level right, shares within 1e-6 |
| `TRANSFORMTest.Blocks.Sequence_PeriodStarts` | integrals of `MFBS` over 100 periods of 0.3 s and 297 of 0.1 s; `MFBS`, `PRBS` and `PRTS` that begin before the run, which then starts within a period or step, together with one, or together with a change of level | changes of level by hand for `MFBS`, division of polynomials modulo 2 and recurrence modulo 3, calculated outside Modelica, within 1e-6 |
| `TRANSFORM.Blocks.Examples.EasingRamp_Test`, `PulseSine_Test` | rising ramps, a sine without phase | compared with their baselines |

With `use_RampSlope = false` the `curvature` must be below 1; a ramp lower than its duration (as plain numbers) also takes 1. Other
values stop with a message. Not covered by a test: this message and that of `ShapeFactor`, a table read from a file, and with `use_RampSlope = true` a `curvature` so large that
the two arcs meet.
