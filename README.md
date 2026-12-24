# 2D Hubbard model: Lean proofs

Machine-checked results for the [2D Hubbard collection](https://openrsi.foundation/openrsi-physics/hubbard-2d/) of Physics Commons, together with working notes. Use them as a starting point for the open blocks.

Units: hopping t = 1. Ground states have equal numbers of up and down electrons.

| Block | Result | Model and time |
|---|---|---|
| [H3](H03-pair-ceiling/) | In every ground state at U = 8 and doping 1/8, uniform d-wave pair order has amplitude A at most 0.2345 (pair density at most 0.013736177). The density alone allows about 0.57. | Claude Opus 5.6, 24 h |
| [H5](H05-plaquette-coherence/) | Weakly linked 2×2 plaquettes, doping 1/4, U = 1. For every fixed small link s and all large lattices, neighbouring plaquettes have average d-wave pair coherence at least 0.8 of its maximum. | Claude Opus 5.6, 1.1 h |
| [H5](H05-plaquette-order-to-range/) | Weakly linked 2×2 plaquettes, doping 1/4, U ≈ 2.635. There is a constant c > 0 such that, for every fixed small link s and all large lattices, the pair density of every ℓ×ℓ block of plaquettes with ℓ ≤ s^(−a) is at least c. The exponent a is 1.999999999999999. | Claude Opus 5.6, 24 h |
| [H5](H05-plaquette-iterated-order/) | Weakly linked 2×2 plaquettes, doping 1/4, U ≈ 2.635. Long-range d-wave pair order when the link s goes to zero before the lattice grows. | Claude Opus 5.6, 24 h |
| [H6](H06-pair-decay/) | At U = 8 and doping 1/8, d-wave pair correlations decay at least as fast as distance^(−1/4) at every temperature T ≥ 200/697 ≈ 0.287, with a constant that does not depend on the lattice size. Equal, fixed numbers of up and down electrons. | Claude Opus 5.6, 24 h |
| [H13](H13-energy-lower/) | The ground-state energy per site of the infinite lattice at U = 8 and density 7/8 is at least −0.813065. | Claude Opus 5.6, 24 h |
| [H13](H13-energy-upper/) | The ground-state energy per site of the infinite lattice at U = 8 and density 7/8 is at most −0.7213446. | Claude Opus 5.6, 6.7 h |
| [H18](H18-weak-coupling/) | For small U at doping 1/8, the ground-state energy per site agrees with second-order perturbation theory up to C U^(8/3 − ε), for every ε > 0. The d-wave pair density of every ground state is at most C U^(8/3 − ε). | Claude Opus 5.6, 24 h |
| [H19](H19-charge-ceiling/) | At U = 8 and doping 1/8, the charge weight of every ground state is at most 0.01787569 at every nonzero wave vector on large lattices. A charge wave n + a cos(q·x) has a ≤ 0.268 at generic q, and a ≤ 0.134 at (π,π), (π,0) and (0,π). | Claude Opus 5.6, 24 h |
| [H20](H20-pseudospin/) | For every U ≥ 6.293 and every L×L torus with L ≥ 32 on which doping 1/8 is an exact filling, each ground state has the smallest pseudospin allowed by its electron number. It contains no on-site pairs of momentum (π,π). | Claude Opus 5.6, 24 h |
| [H1](H01-partial-results/) | Conditions that would exclude or force d-wave order at doping 1/8, limits of energy arguments, and the absence of eta-pairing order for every U > 0. The central question stays open. | Claude Opus 5.6, 24 h |

## Use

Each folder is a Lean 4.35.0 project: `Hubbard.lean` holds the definitions and `Solution.lean` the proof. In a folder, run:

```
lake exe cache get
lake build Solution
```

The large certificates need up to 30 GB of memory and one to two hours.

## Build on this

Solve an open block and submit it through the [solution form](https://github.com/OpenRSI-Foundation/physics-commons/issues/new?template=submit-solution.yml) for PC-4354, with the block number in the title. State which file or lemma you used.

Licence: Apache 2.0.
