# Reynolds relation friction (LaminarTurbulent_ReynoldsRelation)

`TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation`
gives the friction pressure drop of a flow path from a loss coefficient that is a power law of the
Reynolds number, and the mass flow rate from the pressure drop. The pipe flow model
`Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable`
uses it for each flow segment between two volumes.

## Equations

The loss coefficient has three parameters, `A`, `B` and `C`:

$$\frac{fL}{D} + K = A + B\,Re^{-C}, \qquad Re = \frac{D\,|\dot m|}{A_c\,\mu}$$

with $D$ and $A_c$ the mean of the diameters and of the cross-sectional areas at the two ends, and
$\rho$ and $\mu$ the upstream density and viscosity. The pressure drop is

$$\Delta p = \left(\frac{fL}{D}+K\right)\frac{\rho v^2}{2} = \frac{\mu^2}{2\rho D^2}\,X(Re), \qquad X(Re) = A\,Re^2 + B\,Re^{2-C}$$

with the sign of $\dot m$ (`dp_DP`, `Internal.dp_fric_of_m_flow`). The inverse (`dp_MFLOW`,
`Internal.m_flow_of_dp_fric`) computes $X = 2\rho D^2|\Delta p|/\mu^2$ and solves $X(Re) = X$ for
$Re \ge 0$ (`Internal.Re_of_fLDplusK_Re2`):

- $A = 0$: $Re = (X/B)^{1/(2-C)}$; $B = 0$: $Re = \sqrt{X/A}$.
- Otherwise Newton's method on $y = \ln Re$. $\ln X(e^y)$ is convex in $y$ with a slope between
  $2$ and $2-C$, so from the start $y_0 = \min\left(\tfrac12\ln(X/A),\ \ln(X/B)/(2-C)\right)$, which lies above
  the root, the steps fall monotonically to it: at most 9 steps to $10^{-13}$ in $\ln Re$ over $A$ from $10^{-6}$ to $10^4$, $B$ from $10^{-6}$ to $10^5$, $C$ from $-0.5$ to $1.99$ and $Re$ from $10^{-12}$ to $10^{14}$.

$X(Re)$ rises monotonically from zero only for $A \ge 0$, $B \ge 0$, $A + B > 0$ and $C < 2$; other
values stop the simulation with a message. The slope $d\dot m/d\Delta p$ (an output of
`Internal.m_flow_of_dp_fric`, and the derivative of `Re_of_fLDplusK_Re2`) follows from
$dRe/dX = 1/(2A\,Re + (2-C)\,B\,Re^{1-C})$. At zero flow it is finite for $C = 1$ (laminar, linear:
$1/B$ in $dRe/dX$), zero for $1 < C < 2$, and infinite for $C < 1$ or $B = 0$, where the functions
return `Modelica.Constants.inf` times the factor. The `_staticHead` variants join the two flow
directions over a small band near zero flow (`m_flow_small`, `dp_small`) and use the slope only at the
band's ends, away from zero.

`A`, `B` and `C` apply to each flow segment, whatever its length. For a straight pipe of length $L$ with
$n$ flow segments, the total pressure drop at one Reynolds number is that of the whole-pipe values when
each segment takes them over $n$: for example $A = 0$, $B = 64\,L/(D\,n)$,
$C = 1$ is laminar (Hagen-Poiseuille) flow, and $A = K/n$, $B = 0.316\,L/(D\,n)$, $C = 0.25$ is the
Blasius friction factor plus a loss $K$. A `GenericPipe_MultiTransferSurface` has $n = nV - 1$, $nV$
or $nV + 1$ flow segments, as its ports expose a volume's state at both ends, one or none.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_RoundTrip` | the functions that give the flow from the pressure drop invert those that give the pressure drop from the flow, for laminar (0, 64, 1), laminar with a constant loss (0.5, 64, 1), Blasius (0, 0.316, 0.25), Blasius with a constant loss (1, 0.316, 0.25), (0.2, 10, 1.5) and a constant loss alone (1, 0, 0.25), from Re about 1 to 1e7 in both directions; also the two slope outputs against each other, the `_staticHead` pair outside its band with a static head of either sign, zero flow at zero pressure drop, and the slope there (laminar value for C = 1, zero for C = 1.5) | largest relative gap 2.2e-15 (limit 1e-8), flow at zero pressure drop exactly 0, slope at zero within 2.2e-16 of the laminar value, in Dymola and OpenModelica |
| `TRANSFORMTest.Fluid.ClosureRelations.ReynoldsRelation_Pipe` | `SinglePhase_ReynoldsRelation_NumStable` with steady momentum (flow from the pressure difference) in six horizontal water pipes (1 m, 1 cm) whose pressure difference ramps from + to -: laminar at 2, 5 and 10 volumes with upstream properties and at 5 with mean properties (`useUpstreamScheme = false`), Blasius plus K = 1.5 at 5 volumes (upstream) and 10 (mean) | laminar flow within 4e-8 of Hagen-Poiseuille (over the largest flow, Re up to 860); turbulent pressure difference within 8e-7 of Blasius plus K at the model's flow (over the largest, Re up to 11000; the reference takes the first volume's density and viscosity for the whole pipe), scored outside |dp| < 10 Pa for the pipe with upstream properties, whose flow model joins the two flow directions over a 1 Pa band; the flow passes through zero in every pipe, in Dymola and OpenModelica; in OpenModelica the gaps also hold on an output grid 8 times finer |

`ReynoldsRelation_RoundTrip` is validated by an exact identity (its reference is the input flow): it checks
the inverse functions, not the forward law. `ReynoldsRelation_Pipe` is validated against the Hagen-Poiseuille
and Blasius formulas, computed in the test.

![Flow against pressure difference in the laminar and turbulent pipes, with the Hagen-Poiseuille and Blasius references, and the round-trip gap (Dymola)](figure.svg)
