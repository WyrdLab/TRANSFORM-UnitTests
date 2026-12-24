# Blocks: matrices from vectors, eased ramps, pulsed sine

- `TRANSFORM.Blocks.ArrayToMatrix` arranges a vector as a matrix, row by row:
  $y_{ij} = u_{(i-1) n_{col} + j}$.
- `TRANSFORM.Blocks.Sources.EasingRamp` is a ramp whose corners are arcs of a circle. With the height $h$,
  the duration $d$ and the factor `curvature` $c$, the radius (in the plain numbers of output and seconds) is
  $r = c\,d/2$ for $|h| > d$ and $r = c\,(d^2/(4|h|) + |h|/4)$ otherwise. The straight part is tangent to
  both arcs. With `use_RampSlope = false` the arcs start at `startTime` and end at `startTime + d`, and the straight part passes
  through the middle of the ramp; with `true` the straight part has the slope $h/d$, and the ramp starts
  before `startTime` and ends as much later. A falling ramp is the mirror image of a rising one. A height of 0 gives a constant, a
  duration of 0 a step.
- `TRANSFORM.Blocks.Sources.PulseSine` is `offset` before `startTime`, then the positive half waves of
  $A \sin(2 \pi f (t - t_0) + \varphi)$ on top of `offset`, with `offset` in between.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Blocks.ArrayToMatrix_Sources` | a 2 x 3 and a 3 x 2 matrix; falling ramps with both settings of `use_RampSlope`, height 0, duration 0; a sine with a phase of 60 deg | agrees within 1e-5 with circle and tangent constructed by hand and with the sine |
| `TRANSFORM.Blocks.Examples.EasingRamp_Test`, `PulseSine_Test` | rising ramps, a sine without phase | compared with their baselines |

Not covered by a test: ramps much higher than their duration with a `curvature` near 1, for which the start equations of `EasingRamp` may find
no solution.
