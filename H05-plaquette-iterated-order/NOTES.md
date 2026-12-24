# NOTES (state: 2026-12-23 02:29 EST)

Labels used below: **[Lean]** = proved in Lean without `sorry`, axioms only `propext`, `Quot.sound`, `Classical.choice`; **[paper]** = proved on paper only; **[numerics]** = computed, not certified;
**[conjecture]** = believed, no proof here.

Notation: `L = 4(m+1)`, `M = L/2` plaquettes per direction, `U0 = 13173519889/5000000000 = 2.6347...`, `Delta1(U)` = anisotropy of the effective spin-1/2 XXZ model,
`OP` = 12 m^2 = order-parameter density summed over the three spin components in units of Pauli matrices.

## Submitted file
`Solution.lean` proves `hubbard_plaquette_iterated_order : Hubbard.PlaquetteIteratedOrder (13173519889 / 5000000000 : ℝ)` (mode `iterated`, milestone **L3**) [Lean].
The official checker accepted exactly this file four times, each time with `valid = true, milestone L3, score 25.0`. On 2026-12-22 (EST): 17:50 (byte-identical copy, 2476 s, peak memory 21.6 GB), 18:35 (`submission/` itself, 2521 s, 22.3 GB),
20:31 (fresh clone of the task files plus `submission/`, 3077 s with other jobs running, 20.8 GB). On 2026-12-23: 01:47 (`submission/` itself, 3177 s with other jobs running, 20.4 GB).
Workspace 0.92 GB. Limits: 6600 s, 30 GB, 16 GiB.

## Proof of L3 (every item is [Lean] and is contained in `Solution.lean`)
The file is a concatenation of modules. Each module starts with a comment line `-- ===== name`.
1. **Reduction to a spin model.** `mods/A` (second-order degenerate perturbation theory), `mods/B_sign`, `mods/B` (Fock space to plaquette configurations, fermion signs),
   `mods2/L_C1`, `mods2/L_C2` (exact data of one and two plaquettes at `U0`, enclosed with integer arithmetic), `mods/D*` (product states, second order on the torus), `mods2/L`.
   Result `reduction_star`: there is `Delta` with `1 - 1e-11 < Delta < 1` such that `XXZOrder Delta` implies `Hubbard.PlaquetteIteratedOrder U0`.
   `XXZOrder Delta` = in-plane long-range order of the ground states of the spin-1/2 XXZ model at zero magnetisation on even tori.
2. **Structure of the spin ground state.** `mods2/F` (Perron-Frobenius, uniqueness, lattice symmetries), `mods2/G`, `H1`, `H2` (reflection positivity at every Matsubara frequency, Gaussian
   domination), `mods2/I` (comparison of the spin components, uniqueness in the full space).
3. **Energy ceiling.** `mods4/JA`, `KA1`, `KA2`, `NA`: `E <= (-1.33705 + (1 - Delta)) M^2 + O(M)`. It follows from reflection positivity (concavity of the energy in the number of transfer layers) and
   ground-state energies of small clusters with boundary fields: lower bounds for a 4 x 4 cluster (16 sites) and a 2 x 10 ring (20 sites), an upper bound for a 4 x 6 cluster (24 sites).
4. **Momentum-space inequality.** `mods3/S1` (`smult_bound`): lower bound of `OP` by moments of the spectral measure, for arbitrary multipliers.
5. **Local correlations.** `mods3/P1`, `P1b`, `P2`, `P2c`: words of transpositions in the ground state, Gram positivity in symmetry sectors, positive 6-site density matrices, stationarity,
   boost inequality, moments of order <= 5 in terms of matchings. The errors `O(1 - Delta)` and `O(1/M)` are explicit.
6. **Averages.** `mods4/S2a` (`spec_avg`): positivity of an explicit function `Phi(k1, k2, x)` implies a lower bound of `OP` by finitely many moments at distance <= 5, uniformly for large `M`.
7. **Certificate, spectral part.** `mods4/S2b*` and data: integer multipliers on a mesh of 224 x 224 momentum intervals and 8 frequencies. The kernel checks finitely many integer inequalities, from which
   positivity of `Phi` follows for all momenta and all `x > 0`.
8. **Certificate, local part.** `mods4/P3*` and data: 817 operators, 388 factor rows, 140 density-matrix blocks, 11140 classes of correlations. The kernel checks the identity of the semidefinite certificate
   in integer arithmetic; the exact residual enters the bound.
9. **Assembly.** `mods4/P4` (`order_of_cert`), then `glue` (`xxz_order` and the target theorem).

Size of the margin: the Lean theorems contain the local bound `lam = 0.230598` and the cost `0.220598` of the spectral part; all further errors are below `2e-4`. These numbers give `OP >= 0.0098`, i.e.
`m^2 >= 0.0008` per spin component, for the spin model on large tori. The final assembly in Lean only states and uses the weaker bound `OP >= 1e-6`. The true value is about 0.03 per component [numerics, literature].
The constant `c` of the target theorem is not made explicit in its statement.

## Fixed `s`, constants uniform in the volume [Lean], not part of the submitted file
Everything in this section is partial progress towards L4. It gives no checker points, and none of it is L4. Sources: `work/lean/l4/` (`Defs6`, `X1` to `X5d`, `Y0` to `Y6`, `Z0` to `Z4`, `Z6`, `W0` to `W5`, `V1` to `V33`,
`comb/Y7body`, `comb/Z5body`, `comb/V5body`, `comb/V9body`).
Two single files contain these modules (except the last seven, `V27` to `V33`; `V18` to `V30` were also compiled as one file on top of the compiled `V17`). Everything compiles without errors, no `sorry`, all printed theorems with the three permitted axioms only:
- `work/lean/l4/full/FixedS.lean` (all modules without the `comb/` files): all modules up to `V26` compiled together: exit 0, 12:54 min, 15.8 GB, 157 printed theorems; `V18` to `V30` compiled in one file on top of the compiled `V17`: exit 0, 31 printed theorems.
- `work/lean/l4/comb/Comb.lean` (the submitted `Solution.lean` followed by the modules): modules up to `V10` (exit 0, 31:56 min, 20.2 GB, 74 printed theorems); `V11` to `V30` do not use the submitted file. It is needed for `plaquette_joint_order`, `iterated_of_joint`, `plaquette_order_explicit` and `plaquetteOrder_reduction₆`, which use `xxz_order`.

**Unconditional results** (`U0`, small fixed `s`, constants independent of the volume):
- `uniform_nn_coherence`: there are `c > 0`, `s0 > 0`, `m0` such that for all `0 < s <= s0`, all `m >= m0` and all ground states the average pair coherence `<B_P^dagger B_P'>` of neighbouring plaquettes is `>= c`.
  This is short-range order only.
- `mixture_near_ground_four`: every ground state on every torus (i) has at most `C s^2 M^2` plaquettes outside the two local ground states in the mean; (ii) defines a mixture of spin-1/2 states (fix the
  excited plaquettes, keep the two local ground states on the others) with energy at most `E0 + C s^2 M^2` in the XXZ model. The two energies behind it: `lower_bound_exc` (second-order lower bound for all states, no volume error)
  and `upper_bound_four` (trial state with error `C s^4 M^2`; there is no error of order `s^3`).
- `mesoscopic_stability_four`: with `P(R)` = pair density on blocks of `R x R` plaquettes, `sqrt P(16^i) <= sqrt P(16^J) + C (2^-i + sqrt s + 16^J s)` for all `i <= J` and all tori with `16^J <= M`.
  So no order is lost up to a length `kappa / s`.
- **Joint limits** (`V5`, `comb/V5body`). `plaquette_joint_order`: there are `c', kappa, s0 > 0`, `m0` such that for every `m >= m0` and every `gamma <= 1` below the gap of the XXZ model in the sector of zero magnetisation,
  all ground states with `s <= s0` and `(s M)^2 <= kappa gamma` have pair density `>= c'`. `V5.exists_gap`: such a `gamma > 0` exists on every torus. `iterated_of_joint`: the L3 statement follows again, by this second route.
  `joint_order_of_window`: the gap can be replaced by the weaker statement `WindowOrder` (all spin states with total excess energy `<= e` are ordered; then `(s M)^2 <= kappa e` is enough).
- **Explicit volume dependence** (`V9`, `comb/V9body`). `spinGap_explicit`: for `0 <= Delta <= 1` and `M >= 4` the gap of the XXZ model at zero magnetisation is at least `M^(-26 M^3)` (paths of at most `4 M^3` exchanges between any two
  configurations; amplitudes of the ground state at neighbouring configurations differ by at most a factor `4 M^2`). `plaquette_order_explicit`: there are `c > 0`, `m0` such that for all `m >= m0`, `M = 2(m+1)`, and all `0 < s <= M^(-14 M^3)`
  every ground state has pair density `>= c`. This is the L3 statement with an explicit `s0(M)`. It is far from L4, where `s0` must not depend on `M`.

- **Static infrared bound at fixed `s`** (`V10`). `hubbard_static_ir`: there are `c, C, s0 > 0` and for each `s <= s0` a chemical potential `nu` (independent of the volume) such that for all `m >= 1`, every ground state with energy `E` at
  the prescribed filling `N` pairs, and **every** unit vector `Phi` of the Fock space: `<Phi, (H - nu N_pair) Phi> >= E - nu N + c s^2 sum_bonds (<B_P> - <B_P'>)^2 - C s^4 M^2`. `hubbard_static_gd`: the equivalent form with a real pairing field `h`:
  the field lowers the energy by at most `sum h^2 / (c s^2) + C s^4 M^2`. `pairGaussianDomination_strong`: hence the inequality in (B1) below holds, for every `A` and `s <= s0(A)`, for all fields with `sum h^2 >= K s^8 M^2`, i.e. for all fields except
  those that are on average weaker than a constant times `s^4` per bond.

**Unconditional results about the spin-1/2 XXZ model** (`0 < Delta < 1`, all states, all large tori):
- `Y1.static_gd`: for every vector `phi`, `E0 |phi|^4 + (1/4) sum_bonds (<X_p> - <X_q>)^2 <= <phi, H phi> |phi|^2`. This is a static infrared bound for all states, not only for ground states.
- `xxz_local_gd`, `xxz_local_field` (`V11`; `Delta >= 0`): positive localisation and Gaussian domination with inhomogeneous couplings. For every real function `f` on the sites and every unit vector `phi`:
  `(E0/M^2) sum f_p^2 + (1/4) sum_bonds (f_p <X_p> - f_q <X_q>)^2 <= sum_bonds f_p f_q <h_pq>`.
- `near_minimiser_ir` (`V12`; `0 <= Delta <= 1`): equal-time infrared bound for all states of nearly minimal energy density. For every `R` and `eta > 0` there is `delta > 0` such that for all states with energy at most `E0 + delta M^2` and all
  `D = sum_bonds h_pq (X_p - X_q)`, `h` supported in a fixed block of side `R`, `sum h^2 <= 1`: `(avg <D^2>)^2 <= avg <D phi, [H, D] phi> + eta`, where `avg` is the average over all translations of `phi`. The proof uses `V11` with a logarithmic
  cut-off `f` (`V12.exists_cut`).
- `near_minimiser_rp` (`V13`; `0 < Delta <= 1`): reflection positivity for the same states, for each of the three staggered spin components and sources in a segment next to the reflection plane. For every `R` and `eta > 0` there is `delta > 0` such
  that `avg <S(theta h) phi, S(h) phi> >= -eta` for all `|h| <= 1` supported on `R` sites of the column next to the plane (`theta` = reflection). Proof idea: a small repulsive coupling of `S(theta h)` and `S(h)` is dominated by the
  couplings across the plane; so the two reflected states have on average no larger energy, and in them the repulsive term is nonnegative.
- `near_minimiser_local` (`V14`; `0 <= Delta <= 1`): the same states satisfy all local ground-state relations on average. For every block size `R`, word length `n` and `eta > 0` there is `delta > 0` such that `avg <A phi, [H, A] phi> >= -eta` and
  `|avg <phi, [H, A] phi>| <= eta` for every real `A = sum a_i w_i`, `sum |a_i| <= 1`, where the `w_i` are products of at most `n` one-site operators in the block.
- `near_minimiser_gd`, `near_minimiser_gdY`, `near_minimiser_gdZ` (`V15` to `V17`): Gaussian domination at zero frequency for the same states and all three spin components, in variational form. With `D = sum_bonds h_pq (S_p - S_q)`, `S` = `sigma^x`,
  `sigma^y` or staggered `sigma^z`, `h` in a block of side `R`, `sum h^2 <= 1`, `A` as in `near_minimiser_local` and `|b| <= B`: `avg (2 b <D phi, A phi> - b^2 <A phi, [H, A] phi>) <= sum h^2 + eta` (for `sigma^z`: `sum h^2 / Delta + eta`,
  `1/2 <= Delta <= 1`). For the exact ground state the supremum over `b A` is the static response `<D g, (H - E)^-1 D g>` on local excitations. `xxz_local_gdZ`: the localisation inequality of `V11` for the staggered `sigma^z`.
- `near_minimiser_rp_column` (`V18` to `V23`; `0 < Delta <= 1`): reflection positivity at equal times for the same states and ALL operators in a segment of the column next to the reflection plane. For all `R`, `k` and `eta > 0` there are `delta > 0`, `m0` such that
  `avg <phi, theta(A) A phi> >= -eta` for every real `A = sum a_w w`, `sum |a_w| <= 1`, where the `w` are products of `k` one-site operators (`sigma^x`, `i sigma^y`, `sigma^z`) at the sites `(m, y)`, `y < R`. For large `k` these words span all real operators on the segment.
  `theta` reflects the site and maps `sigma^x, i sigma^y, sigma^z` to `sigma^x, -i sigma^y, -sigma^z`. `V13` is the case of linear sources of one component. Proof: a discrete form of the insertion argument of arXiv:2612.23527 (idea from there, own proof).
  `V18.insertion`, `V18.word_insertion`: if `S W = sum_x e_x W e_x^T` is symmetric with `0 <= S <= c`, then `<W, L W L^T> >= |a|^2 (<W, S W>^N - c^N)` for every unit `W` and every combination `L` (coefficients `a`) of products of `N` letters. `V19`, `V20`: with `N` small steps
  of the localised Hamiltonian, products of the couplings across the plane are approximated by such `L`, with errors that depend only on the localised excess energy and on local commutators (`V20.core`). `V21`, `V22`: the XXZ torus (`V22.local_rp`).
- `near_minimiser_time_rp_multi` (`V24` to `V26`; `0 < Delta <= 1`; `near_minimiser_time_rp` is the case `k = 1`): reflection positivity for **time-displaced** sources, for the same states and for time windows of any fixed length `tau`.
  For all `R`, `k`, `tau > 0` and `eta > 0` there are `delta > 0`, `m0` such that on every torus with `m >= m0` there is a symmetric cut-off function `F` (`|F| <= 1`, `F = 1` on the segment, Dirichlet energy `<= eta`) with this property:
  let `S` be one step of size `tau/(N+1)` of the evolution with the localised Hamiltonian (couplings `F_p F_q`), `N` large. Insert `k` one-site operators at the sites `(m, y)`, `y < R`, one in each of `k` consecutive windows of `N` steps, on the right half, and
  reflected ones on the left half, in general at other times of the same windows. Then `avg sum_{x,y} a_x a_y <phi, (insertions x on the right, reflected insertions y on the left) phi> >= -eta` for all weights with `|a| <= (N+1)^-k` (`x`, `y` = operators and times).
  Proof: the index of the insertion family contains the time (`V24.time_insertion_multi`, an exact inequality); only a small fraction `l` of the couplings across the plane is used for the insertions, the rest stays in the evolution. The error is a constant
  (dependent on `l`, `tau`, `R`, `k`) times the localised excess energy, plus `O(l tau)` (`V26.core_time_multi`). No commutator estimate is needed.
  `near_minimiser_time_rp_diff` (`V27`): kernel form for one insertion, `avg sum a(t,i) a(t',j) <phi, theta(C_i) S^|t-t'| C_j phi> >= -eta` for `|a| <= 1/(N+1)`; only the time difference enters (`C_i` = one-site operators next to the plane).
  `near_minimiser_freq_rp` (`V28`): hence reflection positivity at every frequency `w` per step, uniformly in `w`, with a time window of fixed length: `avg (N+1)^-2 sum_{t,t'} cos(w (t-t')) <phi, theta(C(h)) S^|t-t'| C(h) phi> >= -eta`, `C(h) = sum h_i C_i`,
  `|h_i| <= 1`. In continuous time, `w = nu tau/(N+1)`: `int_{|u|<=tau} (1 - |u|/tau) cos(nu u) <theta(C(h)) exp(-|u| G) C(h)> du >= -eta tau`, `G` = localised Hamiltonian minus its lower bound [this rewriting is paper, not formalised].
- `nearOrder_scales`: if all low-energy states have in-plane order `c >= 10^6 / 4^i` on the one scale `16^i`, they have order `>= c/16` on every larger fixed scale.
- `W.component_comparison`: for every block size `R` and `eta > 0` there is `delta > 0` such that in every state with energy at most `E0 + delta M^2` the staggered `sigma^z` order on blocks of size `R` is at most the `sigma^y` order plus `eta`.
  So low-energy states do not order along `z` alone. Proof idea: in the basis where `sigma^x` is diagonal `H` has nonpositive off-diagonal entries; low energy excludes sign changes along single moves, a tail bound for the weights
  extends this to paths of any fixed length.
- `nearOrder_iff_box`: the statement `NearOrderAt Delta R c` (every state with sufficiently small energy density above `E0` has in-plane order `>= c` on blocks of size `R`, on all large tori) is equivalent, up to an arbitrarily small loss in
  `c`, to one finite matrix inequality `BoxInequality Delta n R c'` on an open `n x n` box: weighted energy plus weighted block order `>= epsilon`, with `epsilon` above the ground state energy per site by more than the weight of the order.
  So the spin-side hypothesis below has a finite certificate if and only if it is true (for a slightly smaller constant). I have not found such a certificate.
- `W.xxz_current_bound`: sums of signed nearest-neighbour currents with arbitrary diagonal factors are bounded by the excess energy plus `h^2 * const * M^2` (diamagnetic inequality). It is not used below.

**Reductions: the exact gap to L4 at `U0`** (each is an implication proved in Lean; the hypotheses are **not proved**). The sharpest form is `plaquetteOrder_reduction₁₂`: there is `Delta` in `(1 - 1e-11, 1)` such that `Hubbard.PlaquetteOrder U0` follows from
- **(A1)** one finite matrix inequality: `BoxInequality Delta n (16^i) c` for some `i`, `n`, `c` with `c >= 10^6 / 4^i`; and
- **(B1)** `PairGaussianDomination U0`: for every `A`, all `s <= s0(A)` and all large tori there is a chemical potential `nu` such that a real pairing field `h` on the differences `B_P - B_P'` of neighbouring plaquettes lowers the ground
  state energy by at most `sum h^2 / (4 A s^4)`. The natural size of the constant is `c s^2` instead of `A s^4` (it is `c s^2` for the effective spin model), so (B1) may lose almost two factors of `s`.

Variants, also implications in Lean:
- (A1) can be replaced by total order `x + y + z >= c`, `c >= 2 * 10^7 / 4^i`, of all low-energy states on one scale `16^i` (`plaquetteOrder_reduction₁₀`), or by `EnergySmooth Delta (16^i)` for arbitrarily large `i`, that is,
  the ground state energy of `H + lambda * (block order)` is differentiable at `lambda = 0` in the thermodynamic limit (`plaquetteOrder_reduction₆`, uses `xxz_order`).
- (B1) can be replaced by the infrared bound `InfraredBoundFar U0` (`infraredBoundFar_of_gd` shows that (B1) implies it): `A s^4 sum_bonds <phi, (B_P - B_P') psi>^2 <= <phi, H phi> - (E - nu) |phi|^2` for a ground state `psi` with energy `E` and all
  `phi` with one pair less, and no state with one pair more has energy below `E + nu`; or by `MacroStabilityFar U0`: the pair density on blocks of size `kappa / s` is at most the pair density of the torus plus `eta`
  (`plaquetteOrder_reduction_far`).
- Earlier, weaker forms: `plaquetteOrder_reduction` with the hypotheses (A) = `NearMinimiserOrder` (all low-energy states of the spin model are ordered on every large fixed scale) and (B) = `LargeScaleStability` (the pair density on a large
  fixed scale is at most the pair density of the torus plus `eta`), and the intermediate forms `₅`, `₈`, `₉`. The labels (A) and (B) are used in "Approaches that failed".
- The same reduction to the spin model as in the submitted file, at `U = 1`, with `0.985 < Delta1(1) < 0.987` (`work/lean/FullTest.lean`). It is not needed, because the order of the spin model is proved only
  for `1 - 1e-11 < Delta < 1`.

## Open
- **L4** (order at fixed small `s` in the thermodynamic limit) is **not proved**. In the submitted theorem `s0` depends on the volume. By `plaquetteOrder_reduction₁₂` L4 at `U0` follows from (A1) and (B1). I believe both [conjecture].
- **(A1)** should follow from the inequalities of the L3 certificate, applied to all states of minimal energy density instead of the ground states of finite tori [paper sketch, not checked in detail]. The ingredients are in Part III of arXiv:2612.23527,
  for the isotropic model: *positive localisation* (`sum_<xy> f_x f_y h_xy >= e0 sum f_x^2` for `f >= 0`, by reflection positivity for inhomogeneous couplings; with logarithmic cut-offs `f` every state of minimal energy density has small total excess
  energy in large regions), and an *insertion argument* that gives reflection positivity, Marshall signs and Gaussian domination for all (symmetrised) minimising states. My certificate also uses reflection
  positivity at nonzero frequencies, and the constants must reach a scale with `c >= 10^6 / 4^i` (with `c = OP/6` and `OP >= 0.0098` this means blocks of side `16^15`).
  Of this route the following is now [Lean]: positive localisation and the equal-time infrared bound for `sigma^x` (`V11`, `V12`), reflection positivity for the column next to the plane, at equal times for all operators (`V13`, `V18` to `V23`)
  and for time-displaced products of one-site operators in windows of any fixed length, and at every frequency for one-site sources (`V24` to `V28`),
  stationarity and positivity of local excitations (`V14`), Gaussian domination at zero frequency for all three components (`V15` to `V17`).
  Reflection positivity at equal times for all distances is proved in arXiv:2612.23527 for the isotropic model and symmetric minimising states (the insertion argument: `T = exp(-tau G)`, `G >= 0` the localised Hamiltonian, and `|T - s B| <= 1` for
  every positive map `B` with `s B` dominated by `T`). It uses only the form `sum theta(C) C` of the couplings across the plane, so it should also cover `0 < Delta <= 1` and nearly minimal states on finite tori [paper sketch, not formalised].
  For the column next to the plane this is now [Lean] for nearly minimal states on tori (`near_minimiser_rp_column`). The certificate also needs the columns behind it: in a small operator basis its bound for `OP` is negative with sources from one or two columns
  (`-0.050`, `-0.025`) and positive with six (`+0.008`) [numerics, `work/cert/rpdepth.sh`].
  Removing the time window in `near_minimiser_freq_rp` costs `O(1/(tau nu^2))` at a fixed frequency `nu > 0` [paper sketch]. For the columns behind the first one I expect that weights which are differences in time
  in `V24.time_insertion_multi` are enough: summation by parts replaces the inserted operators by their commutators with the half-space Hamiltonian, and these generate the operators there [paper sketch, not formalised]. This needs bounds for multiple
  commutators that are uniform in the cut-off. For one commutator the abstract part is [Lean]: the exact summation by parts (`V29.M2_eq`, `V29.sum_Gm_eq`) and the resulting lower bound (`V30.comm_rp`), in which the locality estimates are
  hypotheses. These hypotheses are not proved for the XXZ model, so there is no statement about the second column yet. The first estimate that they need is [Lean]: the double commutator `[K, [K, Q]]` of the localised half-space Hamiltonian
  with a one-site operator `Q` is bounded by 288, uniformly in the volume and in the cut-off (`V31.Kh_com2`). The exact commutation relations `hL`, `hR`, `hT` of `V30.comm_rp` are [Lean] for the evolution step `S0 = E . E^T + eps sum D . D^T`, `E = alpha - beta K`, and any operator that commutes
  with all `D` (`V32.hL`, `V32.hR`, `V32.hT`). `H0` follows from operator bounds for `[K, B]`, `E` and the powers of `S0` (`V33.H0L`, `V33.H0R` [Lean], abstract). These modules were compiled separately, exit 0. The estimates `H1`-`H3` (near-invariance of the state) are not proved.
  A detailed plan is in `work/lean/l4/BLUEPRINT_A1.md`. Not done in Lean: the columns behind the first one; the passage from tori to infinite-volume states or a quantitative replacement; the whole certificate
  (about 60 Lean theorems that use the exact eigenvalue equation) for approximate ground states.
  An equivalent target on tori: all states on one large torus with total excess energy at most `C0 / M` are ordered, with `C0` larger than the finite-size correction of the energy; reflections at block boundaries then give (A1) [paper sketch].
- **(B1)** is the main obstacle. Why the L3 proof does not extend directly: it uses reflections in space that also exchange the two plaquette states (2 and 4 electrons). At order `s^4` the effective Hamiltonian has three-plaquette terms
  that are odd under this exchange. With `Z = +1, -1` for 4 and 2 electrons, the coefficient of `Z1 Z2 Z3` for three plaquettes in a row is `-789 s^4` at `U0` (`-8344 s^4` at `U = 1`); the leading coupling is
  `5.73 s^2 Z1 Z2` (`13.42 s^2` at `U = 1`) [numerics, floating point, `work/l4/order4.py`]. So the reflections of this proof are not symmetries of the Hamiltonian at fixed `s`, and its proof of the infrared bounds does not apply there.
- There is also a sign problem at order `s^4`: the pair hop between next-nearest plaquettes has the coefficient `+2200 s^4` at `U0`, opposite in sign to the nearest-neighbour hop `-11.46 s^2` [numerics].
- What is known towards (B1): the inequality holds for all fields with mean square at least `K s^8` (`pairGaussianDomination_strong`, [Lean]). The missing part is linear response, i.e. arbitrarily weak fields. The error `C s^4 M^2` of the
  energy comparison is the obstacle, and it is of the true order of magnitude of the fourth-order terms.
- Mishra and Senthilkumar (arXiv:2612.23527) treat all larger scales for the half-filled Hubbard model, without infrared bounds. Their bound for signed currents needs a positive path representation, and their angular tests use SU(2) symmetry.
  I know neither for the doped plaquette model (after a particle-hole transformation of one spin species the two particle numbers are `3L^2/8` and `5L^2/8`).
- A possible route to (B1) or directly to stability of the order [conjecture, no proof]: a planar version of their argument. Measure block phases with raising operators of modulus one; the angular tests are then sums of pair currents and need positivity only in
  the occupation basis. At fixed `s` the evolution over a time that grows slowly with the length scale has positive matrix elements up to negligible errors on short distances, because products of nearest-neighbour hops
  dominate the hops of the wrong sign. The errors come from displacements of order `s^-2`; they have a tiny but nonzero density, and I have not found a way to control them uniformly in the volume.

## Approaches that failed
- Reflection positivity of the doped Hubbard model itself: with the usual reflections, either the hopping across the plane has the wrong sign or the filling of the two halves does not match. I found no reflection that works [paper].
- Kennedy-Lieb-Shastry with the best energy bounds only: at `Delta = 1` the sum rule is short by a few percent [paper + numerics].
- Ginibre/Griffiths monotonicity in `Delta` for the spin-1/2 U(1) model: false already on a 3-site chain [numerics].
- Approximate reflection positivity for L4: if the errors were localised near the reflection plane, a minimisation argument over all planes would give infrared bounds with slightly larger constants [paper sketch].
  The terms that are odd under exchange of the plaquette states change one whole side of the plane, so the errors are not localised.
- Energy localisation with logarithmic cutoffs and aligned block phases for L4: needs a relation between phase gradient and current in the true ground state, which I could not derive [paper sketch].
- Deriving L4 from energies alone: `Q(s)` is bounded below by the energy increase under a weak infinite-range pair repulsion, but slowly twisted states make this increase vanish per volume,
  so this argument gives nothing [paper].
- (A) from derivatives of the energy: the perturbation that measures the order on a block breaks reflection positivity for both signs; couplings between columns at distance one can be varied in both directions, which gives only the
  correlations at distance at most two; and on finite tori the Casimir energy (order `1/M`) is not smaller than the gap [paper]. What remains is stated as `EnergySmooth`.
- (A) with penalties inside fixed blocks: reflection positivity survives for reflections at the block boundaries, but the resulting infrared bound is weaker by the factor `R` and gives no lower bound of the order [paper].
- (A) from uniqueness: convexity of the energy in the weights `|psi|^2` does not separate two infinite-volume states with different long-range order [paper].
- Reading the L3 certificate for all low-energy states as it stands: the Lean modules use the exact eigenvalue equation, lattice symmetry and uniqueness of the ground state in almost every step.
- (B) from domination of the wrong-sign hop by two nearest-neighbour hops: this works for short distances, but not for transport over more than about `s^(-2)` sites in a dense cluster; such clusters have a tiny, nonzero density [paper sketch].
- (B) from averaging over paths, as in the hard-sphere condensation preprint (see `report.md`): needs a positive path measure and three dimensions [paper].
- (B) from Griffiths-type inequalities: they fail for the XXZ model with a coupling of the `z` components (see above).
- Many extra inequalities with too small gain [numerics]: loop inequalities for 4 and 6 spins, composite-operator reflection positivity, density matrices on 5 and 7 sites, a twist bound for currents,
  moments of order 7, stability blocks at all momenta, Hausdorff moment blocks.
- Low-degree polynomial or staircase multipliers for the spectral part: they lose more than the margin [numerics].
- Coarse frequency grids and crude interpolation bounds: the grids gave too optimistic margins three times, the crude bounds cost more than the margin [numerics].
- Pruning operators from the local certificate: every tested pruning lost a large part of the margin [numerics].
- Gaussian domination at fixed `s` by comparing energies with and without the field: second-order shifts are extensive, so splitting the Hamiltonian into the spin model and a remainder gives an error proportional to the volume at every order [paper].
- (A1) with a small certificate: equal-time infrared bounds, the energy and a lower bound of the diagonal correlation `<S_0 S_(1,1)>` do not give positive order; the linear program still has optimum 0 when the
  diagonal correlation is set to values above the true one [numerics, `work/l4/lp/lp11.py`].
- (A1) by folding a window of a large torus onto a small torus and using the certificate there: the peak of the long-range order pollutes the lowest momenta, so the spectral part would need exceptional modes [paper sketch].
- (A1), reflection positivity for sources at distance `> 1` from the plane, two variants of my own. (i) Extending the argument of `V13`: the added term is no longer dominated by couplings across the plane, domination by the transfer operator is not
  uniform in the volume, and commutator estimates close only in a norm that is not stable under products. (ii) Comparing the state with the canonical purification of its half-space restriction in infinite volume: this needs that the restriction is
  faithful on the generated von Neumann algebra, which I could not prove [paper sketch with a gap]. The insertion argument of arXiv:2612.23527 avoids both problems at equal times (see "Open").
- Stability beyond the length `kappa / s` by going to higher orders in `s`: the excess energy per volume would become smaller, but every finite order still gives a finite length, never the whole torus [paper sketch].
- (A1) by a direct finite computation: the constants of `nearOrder_scales` need blocks of side at least `16^10`, so the finite matrix inequality cannot be checked by brute force.
