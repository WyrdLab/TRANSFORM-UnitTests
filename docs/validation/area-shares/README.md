# Shares of areas, and cubic equations

## Shares of areas

`TRANSFORM.Math.variableFactor` and `meanFactor` compare two divisions of the same area that start at
the same end, for example the liquid and the vapor zone of a vessel, whose areas change with the level,
and the nodes of its wall, whose areas are fixed. With the variable areas $A_i$, the fixed areas $B_j$
and the overlap $O_{ij}$ of the two:

$$f_{ij} = \frac{O_{ij}}{B_j}, \qquad f^A_{ij} = \frac{O_{ij}}{A_i}$$

Each column of $f$ and each row of $f^A$ adds up to 1; the row of an area of size 0 is 0. For a heat flux
that is uniform over each fixed area, the heat of variable area $i$ is $\sum_j f_{ij} Q_j$; its mean
temperature is $\sum_j f^A_{ij} T_j$. Any number of areas on either side is allowed. Both sides must have
the same total: a relative difference above 1e-6 stops the run, a smaller one is spread over the variable areas.

## Cubic equations

`TRANSFORM.Math.ComplexMath.ccubicRoots` solves $a x^3 + b x^2 + c x + d = 0$ with the formula of Vieta.
With $e = (c - b^2/(3a))/a$, $g = (d + 2b^3/(27a^2) - bc/(3a))/a$ and a root $w$ of
$w^2 + g w - e^3/27 = 0$, the three cube roots $z_k$ of $w$ give

$$x_k = z_k - \frac{e}{3 z_k} - \frac{b}{3a}$$

$w = 0$ for both roots $w$ means three equal roots, $x_k = -b/(3a)$. The solution $w$ is calculated from the larger one of the two, because the smaller one is the difference
of nearly equal numbers if $e$ is small. `cubicRoots_Real` returns the real roots only,
`cubicRoots_SingleReal` the one inside given limits. `nRoots` is the number of different real roots,
except that it is also 2 for three equal ones.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Math.AreaShares_CubicRoots` | three areas whose limits move over three fixed ones, areas of size 0 included; cubics with evenly spaced roots, with three equal roots, with a very small linear term, with one real and two complex roots, and with a root at the limit of the search or with only one real root between its limits | shares agree with the overlap by hand within 1e-9, roots with the factored cubics within 1e-6 |
| `TRANSFORM.Math.Examples.check_variableFactor`, `check_meanFactor` | six pairs of divisions, more fixed and more variable areas | equal to the shares by hand |
| `TRANSFORM.Math.Examples.check_cubicRoots` | a cubic with one real and two complex roots | compared with its baseline |

Not covered by a test: the message for different totals, and roots that are very close to each other or much smaller than 1; the limits by
which the function tells equal from different roots are absolute.
