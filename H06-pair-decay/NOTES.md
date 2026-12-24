# Notes

Status words: **[Lean]** proved in the submitted file, **[paper]** proved on paper only, **[conjecture]** supported by numbers only.

## Result
**[Lean]** `hubbard_pair_decay : Hubbard.PairDecayAbove (8 : ℝ) (200 / 697 : ℝ)`, that is T = 0.28694 (beta up to 697/200 = 3.48500).

## Proof, part A: all temperatures T >= 352091/900000
1. **[Lean]** `KT.trace_exp_mul_le`: `|Tr(e^X Y)| ≤ ‖Y‖ Tr e^{(X+Xᵀ)/2}` for real matrices; `KT.trace_exp_mono` (Peierls inequality).
2. **[Lean]** `KT.kt_bound`: complex gauge transformation in the sector with fixed particle numbers (Koma-Tasaki method). The cost is the hopping
   operator with the weights `cosh(θ_x-θ_y)-1`.
3. **[Lean]** `KT.Kw_le`, `KT.Kw_cert`: bound of the hopping for all states by an even polynomial of the hopping matrix.
4. **[Lean]** `KT.decay_octagon`: logarithmic potential for an octagonal norm around the two sites; covers beta <= 900000/352091.

## Proof, part B: the temperatures between 200/697 and 352091/900000
1. **[Lean]** The canonical state is compared with a soft canonical ensemble with the weight `exp(-κ (N-N₀)²)` on the particle numbers. For this ensemble
   the matrix form of the energy-entropy balance inequality holds for operators that remove or add one particle, with the logarithm replaced by a rational
   function with three poles (`LogCert`, checked in exact arithmetic by `KT.lcOK`).
2. **[Lean]** `KT.exists_wfam`, `KT.Sys`, `KT.local_of_certR`: window functions around nodes `y ν` of `β·μ` split the ensemble; between two
   nodes the convexity error is controlled by extra squares. The bound needed between two nodes with values A and B and error x is
   `min(max(A,B)+x, (A+B)/2+x+(A-B)²/(16x))` (`KT.th_le`, `KT.stTh_ok`). At the lowest node only operators that remove a particle are used.
   A positivity certificate in every abstract system `Sys` gives the local inequality `KT.LocalIneq β t₁ t₂ E` for the hopping `t₁ K_x + t₂ K_y`
   in the state with the gauge perturbation.
3. **[Lean]** `KT.cert_dir_a`: soundness of a kernel program (`KC.chunka`, `KT.stW`, `KT.stA`, `KT.stB`, `KT.VV.stDir`) that checks such a certificate.
   The program multiplies fermion polynomials, brings them to a normal form modulo translations, adjoint and spin flip, and uses the two reflections of the
   square lattice. The remaining coefficients are divided into 16 classes; for every class and every slot (energy, bound and gap part of every node) the sum of
   the absolute values must stay below a stated budget (`KT.reda_sound`), and the budgets of all classes enter the final test. All nodes are handled at once
   by packing their integers into one long number.
   `KC.chunkh_of_chT`, `KC.chunka_c`: the fast versions of the program (tables of partial products, no repeated hash values) agree with the simple version.
4. **[Lean]** Certificate data `KC.G5`: operators with one, three or five letters (irreducible blocks 106, 73, 73, 42 in the large family; the outer nodes use a smaller family with blocks 86, 56, 56, 28), 42 nodes for the three
   directions `K_x + t K_y`, t = 1/16, 25/64, 49/64; found with an own solver and rounded; bounds `R = 1.4676334`, `1.6953214` and `2.0348404` for `beta/2` times the hopping.
5. **[Lean]** `KT.LocalIneq.comb`: the bounds of neighbouring directions give bounds for the directions in between. `KT.decay_range`: polygon norm with 19 normals
   between the directions (1, 1/4) and (1/4, 1) and their mirror images; the weighted sum of the bounds is 3.999977 < 4.

The axioms used are only `propext`, `Classical.choice` and `Quot.sound`.

## Open gaps
- **[conjecture]** The bound of the relaxation for the hopping is still well above the value in the true thermal state; T = 1/4 needs a further reduction by about 15 %.
- **[conjecture]** If the infinite system has no spontaneous anisotropy (equal hopping along x and y in every equilibrium state), the same data would give a T lower by about 7 %.
- Nothing here proves T <= 1/4.

## Ideas for a lower T (numbers only, not proved)
- Unknown matrices at half of the imaginary time in the energy-entropy inequality: about -1 % in the hopping bound for the small family of operators.
- More poles for the logarithm: -0.3 % (4 poles) to -0.5 % (8 poles). The three poles used here were chosen again for this certificate (the rational function touches the logarithm at the arguments e^-7, e^-3.8, e^-0.5, e^4.8). Larger families of operators: -0.2 %. A fourth direction: -0.2 % in T.
- Correlated hopping in the gauge generator: about -3 % in T inside the present relaxation, twice as much data.
- **[conjecture]** The same idea in the exact thermal state (exact diagonalisation of 8 sites, U = 8, beta = 3.485 and 4, density 7/8; scripts and data in `num/dress/`, not part of the
  submission). Gauge generator `X + W`, where `W` is a combination of the first K odd repeated commutators of the current with H; K = 1 is U times the correlated hopping. Cost of the gauge
  transformation divided by the cost without `W` (the two values of beta differ by less than 0.004):
  open 4x2 ladder: 0.59 (K = 1), 0.50 (K = 2), 0.41 (K = 5); periodic cluster, average over a 4x4 grid of boundary phases: 0.69, 0.60, 0.53.
  K = 1 already removes most of the part with energies near U; the gain from longer commutators is at low energies, where the small cluster is not reliable.
  With an isotropic norm the exact cost would allow about T = 0.20 to 0.23 without `W` and 0.13 to 0.14 with K = 1. So the operator with K = 1 looks sufficient, and the small gain found inside the
  relaxation suggests that the loss is in the bounds for the three- and four-particle terms of the dressed cost. This is a heuristic reading: 8 sites, second order in the gauge field, no proof.

## Approaches that did not help (numerical evidence)
- Density-dependent dressing of the hopping for all states: the supremum goes up.
- Diagonal doublon-hole dressing of the gauge generator: only -1 % after the complete cost operator is included.
- Neutral and charge-2 entropy inequalities with short-range operators, three-site density matrices, a density constraint: below 1 %.
- Using a certificate at one beta directly for all smaller beta (constant too large); repaired with scalar tangents of the logarithm (the "bound" slot of every node); one certificate now covers the whole range of part B.
- Neighbouring nodes solved independently of each other: the squares for the interval between them become 2 to 5 times larger. The nodes of one direction have to be solved as a chain, and the change from the large to the small operator family needs a short interval.
