# Decay chains of trace substances

`TRANSFORM.Nuclear.ReactorKinetics.Data.summary_traceSubstances` puts the trace substances of a model in one order:
precursor groups, fission products, tritium contributors, corrosion products. Its matrix `parents` tells which substance
decays into which, for the pipes, volumes and tanks outside the reactor core.

## Equations

The amount $n_j$ of substance $j$ in a volume without flow follows

$$\frac{dn_j}{dt} = -\lambda_j n_j + \sum_k P_{jk} \lambda_k n_k$$

with the decay constants $\lambda$ (`lambdas`) and $P$ (`parents`), the number of atoms of $j$ made per decay of $k$. The matrix is
made of one block per kind of substance on its diagonal, taken from the data records. A substance of one kind therefore
has no parent of another kind.

For a chain of two, such as iodine-135 to xenon-135 with only iodine at the start, the solution is

$$n_1 = n_0 e^{-\lambda_1 t}, \qquad n_2 = n_0 \frac{\lambda_1}{\lambda_2 - \lambda_1} \left(e^{-\lambda_1 t} - e^{-\lambda_2 t}\right)$$

In a longer chain $1 \to 2 \to \dots$ the amount of the substance $n$ is the sum over all substances $i \le n$ of what became of their start amounts (Bateman equations):

$$n_n = \sum_{i=1}^{n} n_{i,0} \left(\prod_{k=i}^{n-1} \lambda_k\right) \sum_{k=i}^{n} \frac{e^{-\lambda_k t}}{\prod_{p=i,\,p \ne k}^{n} (\lambda_p - \lambda_k)}$$

In parallel pipes, `mCs` is the amount in one pipe, while the sources given to a pipe model are those of all `nParallel` pipes:
decay, production from parents and decay heat are all multiplied by `nParallel`.

The decay heat has a near part (`w_near_decay`), which stays in the salt, and a far part (`w_far_decay`, gamma rays). In
`MSDR_noBOP` the far part of the salt in the core and in each reflector goes into the graphite next to that salt, once; in the
pipes, plenums and tanks it stays in the salt.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Nuclear.ReactorKinetics.TraceSubstances_DecayChain` | iodine-135, helium-6 and chromium in a closed volume for 20 h, with all four kinds of substance in use | iodine-135 and xenon-135 match the solution above, with half-lives of 6.6 h and 9.1 h, within 1e-5 of the starting amount; helium-6 becomes lithium-6, chromium stays, and nothing else appears |
| `TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_10` | nine uranium, neptunium and plutonium isotopes with equal amounts at the start in a volume of a pipe without flow, 72 min: U-239 to Np-239 to Pu-239, and U-237 | the matrix exponential of the chain and the Bateman equations above, within 2e-5 (relative) |
| `TRANSFORM.Examples.MoltenSaltReactor.MSDR_noBOP` | xenon-135, power, temperatures and the gamma heat of the radial reflector in a molten salt reactor with its salt loop, pump bowls and drain tank | regression-locked (Dymola; OpenModelica skips it) |

![Iodine-135 and xenon-135 against time, with the reference points](figure.svg)
