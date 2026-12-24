# Notes: certified lower bound for the 2D Hubbard model, U = 8, hole doping 1/8

Current submission: `mode = lower`, A = 162613/200000 = 0.813065 (accepted by `check.py`, milestone L3, score 81.28, 5052 s, 18.8 GB; engine `HB.V2`, version v3).

Labels: **[Lean]** proved in Lean and part of the submitted file; **[paper]** proved on paper only; **[numerics]** floating point
only, proves nothing; **[conjecture]** believed, not proved.

## Statement and method
`Hubbard.EnergyLowerBound 8 A`: on the tori L x L with L = 4(m+1) and 7 L^2/16 electrons of each spin, every ground state has energy per site >= -A - eps
for all large m (any eps > 0).
Method: one global sum-of-squares certificate at a fixed chemical potential mu. For every functional w that has the symmetries of
the averaged ground state,
    0 <= sum_(a,b,h) G_h(a,b) w(O_a^+ (h.O_b)),
G positive semidefinite, O_a local operators with odd fermion number on at most three sites, h in the point group D4. After reduction with the
anticommutation relations and the spin symmetry the right side equals  -8 w(hop) + 8 w(n_up n_dn) - mu (2 w(n_up) - 7/8) + A + (small rest).

## Proved in Lean [Lean]
1. Analysis half (`namespace HB`, from `work/lean_an/Analysis.lean`): a limiting ground-state functional has the properties `StG`: normalised, CAR,
   adjoint-symmetric, positive, translation invariant, invariant under D4 and spin flip, |w| <= 1, ground-state inequality.
   `energy_of_functional`: one inequality for all such functionals implies `Hubbard.EnergyLowerBound 8 A`.
2. Certificate engine (`namespace HB.V2`, from `work/lean_v2/V2A, V2B, v3/*.lean`): spin-summed diagrams ("arrows" c^+_x c_y), products of operator
   templates, exchange relation between the 3! matchings of three arrows (spin 1/2), dictionary of basis diagrams for every number of sites, site
   sets and their classes under translations and D4, Gram matrices from integer factors in the D4 blocks A1, A2, B1, B2, E, coverage of all operator
   pairs by counting, final theorem `v2_main`.
3. Fast evaluation (`v3/V3L, V3L1, V3M, V3O, V3H, V3T, V3W`): packed templates of the operators, closed forms for products with one or two contractions,
   placement of the site sets from packed tables, values of the diagrams from one packed table with sparse coefficients. Each function is proved equal
   to the function of the engine in 2. (2.4 to 2.6 times faster.)
4. Residual bound: |w(D)| <= 1 + (2^a - 1) w(n_up n_dn) for a diagram D with a arrows.
5. The data of the certificate (813 + 798 operators, 1.0 million moments, 7.7 million operator products) and `theorem hubbard_energy_lower_bound`.
The compact number formats (`V3Z`, `V3V`) are plain definitions without theorems: the decoded numbers are checked where they are used.

## How the certificates were found [numerics]
- Semidefinite program with 1.5 to 3 thousand operators, solved by an augmented Lagrangian method with Anderson acceleration (`work/num/aa5c.py`). The scaling
  of the operators must be balanced with the current solution (`pol3.py`): this reduced the number of iterations by a factor of 3 to 5.
- Selection of the operators from pools by an iteratively reweighted penalty with the real costs (digits, moments, site sets) (`rew5.py`, `fin5.py`).
- Newer certificates (F3r2, F6c, G7c): a slack dD in the coefficient of the double occupancy is part of the program that is solved (`pol4.py`); added after the rounding it costs 3e-4 or
  more. It costs 0.04 per unit in A, a missing slack costs 0.4375 per unit.
- Exact rounding of the newer certificates (`srv.py`, `auto1.py`, `cg4.py`, `cg5.py`, `cg6.py`): the fine digits are distributed over the rows of the factor in proportion to
  measured leverages, the other digits have 22 fractional bits; the residual is then reduced by steps that minimise the true cost (l1 norm of the residual with
  weights that depend on the number of arrows) over a Krylov space of dimension about 100. Cost of rounding and residual: about 1e-4 in A.

## Not proved / open
- [numerics; NOT accepted by the checker, not part of the submission] Certificate F3r2 (`work/cert_v2/F3r2`, 958 + 941 operators, A = 811651/1000000 = 0.811651, would be 83.07 points). Three
  exported versions (`work/lean_v2/out3/F3r2`, `F3sf`, `F3h`) were rejected with `comparator process tree exceeds resident-memory limit` (after 4, 8 and 16 minutes). A fourth version with more careful
  options, `work/lean_v2/out3/F3v/Solution.lean`, was under the official check from 19:00:02 until it was stopped shortly before the deadline: no error until 19:24:58; judging from the activity of its threads all definitions,
  the dictionary checks and a part of the class theorems had been processed; largest memory 23.8 GiB (limit 27.9 GiB). It needs about 5,000 to 5,500 s, so there is NO result. The exporter computed the Gram matrices, the residual and A in
  exact integer arithmetic (Python), but Lean has not proved this bound. First thing to do next: `python3 check.py work/lean_v2/out3/F3v` on a quiet machine.
- [numerics; never checked completely, not part of the submission] Larger certificates with exact rounding: F6c (`work/cert_v2/F6c`, 1054 + 1067 operators, A = 81113/100000 = 0.81113) and G7c
  (`work/cert_v2/G7c`, 1092 + 1125 operators, A = 16207/20000 = 0.81035). The exported files `work/lean_v2/out3/F6c/Solution.lean` and `work/lean_v2/out3/G7t/Solution.lean` pass the source
  screen. Earlier exports of both sets (F6t, G7c, G7e) failed at the memory limit of 30 GB; the checks of the present files were stopped for lack of time. Lean has not proved these two bounds.
- [Lean, not part of the submission] Faster engine `work/lean_v2/v3b` (sign and magnitude rows, free order of the lanes, computed entries and dictionaries, partial sums as
  trees); complete tests with small certificates pass (axioms propext, Classical.choice, Quot.sound).
- [numerics] Pool g6 of 2965 operators on at most three sites: -0.809835 after 66 iterations (floating point, not converged).
- [conjecture] With operators on at most three sites at all distances the bound converges to about -0.809.
- A <= 0.80 (L4) is not reached. Next larger types are four-site operators; they need site sets of four sites in the fast layer (proved for at most three) and a
  dictionary several times larger.

## Failed or useless approaches (all [numerics])
- Positivity of density matrices of small clusters (2x2, five-site star, all operators on a plaquette): gain below 0.0005.
- Ground-state inequality w(O^+[H,O]) >= 0 as an extra constraint: not active (all eigenvalues above 1 in the optimal solution).
- Bosonic (even) operators: spin, density, bond, pair, two-spin products: gain 0.
- Spin-3/2 operators, string operators along paths, tapering of coefficients: no useful gain.
- Four-site operators at convergence on a small base (-0.83610): type c^+ n n n (142 operators) +1.3e-3, two hops (140) +8e-4, other types +0.6e-4 to +4e-4; on a
  large set the gains shrink to about one third and the dictionary grows by more than 1 MB.
- Selection by the importances of single operators: the sum underestimates the loss of a group. Examples: 491 of 2219 operators with a sum of 5.4e-4 removed, real loss about
  2.7e-3; 23 site sets (149 operators) with a sum of 1.65e-4 removed, real loss 4e-4. The iteratively reweighted selection is better by 3e-4 to 8e-4 at the same size.
- Reweighted selection from the largest pool g6 (2965 operators): the ranks collapse in the third round, stopped.
- Operators whose moments mostly belong to themselves alone are only slowly corrected by the repair of the rounding; coarse digits of 18 bits excite these modes, 22 bits do not.
- Triangular gauge of the factors, large cut of the ranks (4e-4), extra columns of small amplitude: the repair of the rounding errors stagnates.
- Stationarity identities w([H,O]) = 0: gain 0.004 for small closed sets (at -0.88), about 0.0007 at -0.83; in the selected large sets only 9 of 998149
  identities close within the available moments, so they cannot act.
- Basis of local projectors (matrix units with occupation projectors) instead of arrow operators: weaker at the same number of moments
  (-0.8615 against -0.8556 at 14400 moments).
- Decoder for entropy-coded digits inside Lean: works, but about 0.7 ms per digit, too slow.
- Memory of the checker: definitions that compute long lists leave gigabytes in the main thread, and kernel checks in other threads cannot use them; full-size files of the new engine v3b (sets F3, F6, G7) went over 30 GB six times.
  Definitions one after the other in the main thread need much less (F3v: 16 to 18 GiB before the class theorems instead of 25 to 28). Lean 4.35 checks the theorems of one file strictly one after the
  other, so parallel chains of theorems save no time in the kernel. Details: `work/lean_v2/README_v3b.md`, `work/lean_v2/NOTES.md`.
- Large literals: the checker exports all declarations with decimal numbers and Lean's conversion is quadratic (2.5 Mbit: 148 s + 2 x 35 s). Computed partial sums must be stored as trees
  of small numbers.
- Engine v1 (single words instead of spin-summed diagrams): A = 0.835248 in 4976 s; engine v2 without the fast layer: A = 0.816294 in 3761 s; with the first fast layer
  A = 0.814112 and 0.813065 (5052 s).
