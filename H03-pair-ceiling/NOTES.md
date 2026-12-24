# Notes: ceiling on the long-range d-wave pair density (U = 8, doping 1/8)

Status labels: **[Lean]** proved in Lean, **[paper]** proved on paper only, **[conj]** conjectured / numerical only.

## Result
- **[Lean]** `Hubbard.PairCeiling 8 (13736177/1000000000)`: the file `Solution.lean` in this directory, accepted by the official checker on
  2026-12-23 at 02:14 (valid, milestone L3, score 44.0103, 4638 s, peak memory of the process tree 26.2 GB).
  A second run in a clean copy of the task directory gave the same verdict (4539 s, 26.2 GB).
  Earlier steps: `30333/1000000`, `20157/1000000`, `17257/1000000`, `13801/1000000`.
- The exact bound of the certificate is `2 t^2` with `t = 10359241281/125000000000`; it was rounded up to nine digits.
- The file contains `set_option Elab.async false`. It only makes Lean check the theorems one after the other, which keeps the memory
  low (an earlier file without it was rejected for exceeding the 30 GB limit). It has no influence on what is proved.
- No statement of this proof has the status [paper]: everything used by `Solution.lean` is proved in Lean
  (axioms `propext`, `Classical.choice`, `Quot.sound`).

## Data of the present certificate
| interval of mu | operators (positivity / ground state) | bound P of the interval |
|---|---|---|
| [-4, 1] | 360 / 48 | 0.013688 |
| [1, 2.25] | 406 / 60 | 0.013736 (limiting) |
| [2.25, 9.5] | 262 / 40 | 0.013661 |

Operator sets in the notation of `work/sdp/mme.py`:
- ground state: `on:4;bd:1:S8;ob:-1,-1:0,-1:S4;ob:-2,0:-1,0:S4` (first interval), the same with `on:9` (second), `on:9;bd:1:S4` (third);
- positivity: `on:16;bd:5:S4,hS,hn;bd:1:cP` (first and second), `on:9;bd:4:S4,hS,hn` (third), always together with the spin-1/2 pieces of the
  commutators of the ground-state operators with `H`.

## Structure of the proof
1. **Analysis half** (`HB.An.analysisE`) **[Lean]**. If `PairCeiling 8 B` fails, there are `mu` and a functional `w` on formal words in
   creation/annihilation generators on `Z x Z` with: `w(1) = 1`, CAR, reality, positivity, invariance under translations, the point group
   (d-wave twisted, sign -1 per spin-down generator for a 90 degree rotation) and spin flip, density 7/16 per spin,
   the ground-state inequality `w(p* [H - mu N, p]) >= 0`, the energy bound `e(w) <= e` for every `e` with `HB.Trial e`, and
   `B < 2 w(c_{0,up} c_{x,down})^2`.
   Main steps, all in Lean: CAR algebra and commutators; mean-field class and penalised Hamiltonian (the pair field is fixed by a
   convexity argument); tower states `z^j Psi`; finite-volume functional and ground-state inequality; two ultrafilter limits; averaging
   over reflections, rotations and spin flip. The energy bound survives the limits because the penalised minimiser has at most the energy
   of any trial state plus the penalty (`Energy`, `FinE`, `LimE`, `Lim2E`, `MainE`).
2. **Trial state** (`HB.Tu.trial : HB.Trial (-71268/100000)`, energy per site) **[Lean]**.
   - Product of identical number-conserving states on clusters of 4 x 12 sites (21 + 21 electrons), followed by two-site unitaries on
     pairs of sites across the cluster boundaries. The cluster state is a matrix product state with bond dimension 190; it is
     antiferromagnetic with two domain walls that carry 3 holes each; one of the four long rows has few holes (0.7 of 6).
   - Lean half: anticommuting words on tensor products, fermionic parity signs, exact product-state factorisation over clusters,
     energy as a finite sum of traces of pair density matrices with the dressed bond operators (`Ev1`-`Ev9`, `Eb1`-`Eb4`, `Sum*`, `Mps`).
   - Rounded environments (`Ax1`-`Ax6`, `Pert`, `Fin`): the exact integer environments would have up to 779 bits per number. Instead the right
     and left environments are rounded after every site (120 bits). A weighted norm, in which one site is a contraction up to a factor
     2^16 (checked by a Gershgorin estimate in the kernel), bounds the total error by 14 units in the pair tables, whose norm is about
     2^58 units. A perturbation theorem turns this into a rigorous energy bound; the loss is below 1e-7 per site.
   - An exact variant of the same proof exists for the 4 x 8 cluster with bond dimension 100: `HB.Trial (-70163/100000)`.
3. **Certificate half** **[Lean]**. For every such `w`: `w(pair) <= t`, `2 t^2 <= B`. Dual semidefinite certificate, checked by kernel evaluation:
   - `mu` lies in `[-4, 28/3]` (`mu_lo`, `mu_hi`), covered by intervals; on `[ma, mb]/16` the identity
     `0 <= (16 mu - ma) <G_lo, w> + (mb - 16 mu) <G_hi, w> + 16 <C, w([H - mu N, .])>` is used with Gram matrices `G_lo`, `G_hi`, `C`,
     and non-negative multiples of `e - e(w)` in both functionals.
   - Words are products of matrix-unit factors (hole, a, n, a+) packed base 8192 (`Basic`, `Merge`).
   - Product table with one digit per triple (left word, right word, group element) and its soundness (`Tab`, `Sp1`).
   - Classes of words under translation, point group, spin flip, adjoint; relations `hole = 1 - n`.
   - Commutator words (`cmL`, `wlk`, `Sp2`), stationarity and symmetry of the ground-state form (`Gram`).
   - Symmetry-reduced Gram positivity (`Row.fpos`), packed dot products (`Dot`, `Kr`).
   - Format 1 (first two submissions): stored permutation of all entries sorted by class (`Sp3`, `Sp4`).
   - Format 2 (`Qk`, `Qs1`-`Qs4`, third submission): table digits point directly to classes; the kernel computes the list of entries of
     every class itself (bit masks, discrete logarithm of the lowest set bit), a counting argument shows that no entry is missed.
   - **Format 3** (`Qf`, `Qf1`-`Qf3`, `Qg`, `Qh`): only one entry per orbit under the stabilisers of the two operators is visited
     (0.58 of the entries), and the commutator rows are folded into the operator rows. Limits: 512 operators, 254 chunks of 256 classes.
   - Data functions (`Qc`): the checks accept arbitrary functions as data, so decompression needs no proof. Used: vectors in a pivot basis
     with triangular gauge, class words rebuilt from table entries, two precisions (coarse columns at 2^-16, the identity is
     repaired by Newton steps in the fine columns), commutator rows as permuted copies of operator rows.
   - **Faster forms of the kernel checks** (`HZ`): each one is proved to give the same conclusion as the original check.
     `Z`, `P` (`chV_eq`, `iv_boundV`): entries of operators that do not occur in an interval are summed without their dot products.
     `B` (`bdP_bdB`): digit bounds of the packed rows by bit masks. `R` (`rvF_eq`, `zrP_zrB`, `syW_syB`): reversal of packed rows by halving
     steps, zero rows and symmetry tested on whole rows.
     (`B` and `R` together: 73 / 31 / 25 s became 7 / 6 / 5 s per interval and pass, 16.7 GB became 4.6 GB.)
     `N` (`rowN_fn`): table rows with parity counters in natural numbers and primitive recursors (540 s became about 260 s per pass).
     `Q` (`chP_spec`, `mkShFz`): vanishing table entries are counted by carries and a digit sum modulo `2^44 - 1` (54 s became 2.4 s).
     `M` (`chM_eq`): summation step without nested calls (3 to 6 percent of the summation check).

## Numerical facts used only to find certificates **[conj]**
(Values of the relaxation, floating point; `O | G` = operators in the positivity block | operators in the ground-state block, `cl(G)` = the
spin-1/2 pieces of the commutators `[H, G]`, numbers in brackets = free moments, P = 2 t^2.)
- Without energy window, mu = 1.6: 160 operators by range 0.0201 (6074); `on:4;cl(on:4;bd:1:S8)` 0.0186 (9453); with `on:9;bd:4:S4` added
  0.01803 (10524); 292 operators `on:9;bd:4:N7;cl(on:4;bd:1:S8)` 0.01700 (18313).
- With energy window (e <= -0.70, mu = 1.6): G = `on:4;bd:1:S4` 0.01567; with `on:9` 0.01502; with diagonal hopping (spin) 0.01532; with density
  hopping 0.01560. The on-site strings on 9 sites are the best addition.
- For a fixed dual solution the bound on t is linear in the energy: dt/de = lambda, about 0.10 to 0.15 near the optimum, so lowering the
  trial energy by 0.01 lowers P by about 3 to 4 percent. The window is much more effective here than the first estimates suggested (see below).
- The bound as a function of mu is flat between about 1.1 and 1.8 and falls off on both sides. The loss from using one certificate for the whole
  interval [1, 2.25] is about 0.5 to 0.7 percent (small operator set: 0.018097 for [1, 2.25], 0.017968 for [1.4, 1.5]), so more intervals do not pay.
- The ground-state inequality is essential (without its positive part the small set gives 0.049 instead of 0.025), but its optimal
  multiplier has rank one in the two irreducible representations A1 and B1 and vanishes in the others.
- Empirically the bound falls only like (number of moments)^(-0.13).
- Trial states, exact energies per site of the integer data (chi = bond dimension): 4x4 (chi 200) -0.69636; 4x8 (chi 200) -0.70593; 4x12, first hole
  pattern (chi 200) -0.71126; 4x16 (chi 200) -0.71056; 4x12, second hole pattern (chi 160) -0.711384; **the same with chi 190 -0.712693** (used). Without magnetic order the taller
  clusters give no gain over 4x4.
- Second pattern: floating point energy -0.7064 (chi 100), -0.7115 (chi 160), -0.7128 (chi 190); -0.71425 (chi 240). The pattern was found by a random
  search over positions, tilts and row weights of the two walls (20 starts at bond dimension 100); a second search found nothing better.

## Open gaps
- L4 (`B <= 0.00146`) is open. It is far below what the relaxations used here give; extrapolating the observed rate (a numerical observation, not a
  proof), enlarging the operator set alone would not come close with practical resources **[conj]**. The best known numerical energies are near -0.766 per site; a trial state of that quality would lower the present certificates by
  roughly another 15 to 20 percent only (linear estimate), still far from L4.
- Not used, possible next steps **[conj]**: comparing grand potentials with trial states at other densities (for example half filling) would
  strengthen the energy window near the ends of the mu range; at the limiting mu (about 1.1 to 1.6) the estimated effect is too small to help.
  Unitaries on more than two sites across the long cluster boundary would lower the trial energy, but need density matrices of three and four sites.
- Possible next step for the trial state **[conj]**: the mirror symmetry of the cluster (with spin flip) would halve its data and its pair checks and
  leave room for a larger bond dimension. This needs a proof that the pair tables are symmetric. The optimised state has this symmetry numerically
  (local densities and spins agree within 0.01).
- Possible next step for the file size, prepared but not used in `Solution.lean`: the table has 434,210 entries of 22 bits, 2.39 million hexadecimal
  digits. 59,998 of them are the first occurrence of a class; 98.9 percent of these have the trivial hint and 98.1 percent have the next free class
  number. Another 38,700 entries vanish. The decoder `dRow` (`work/lean/TS/Dec.lean`) stores two flag bits per entry and only the other entries, and
  counts the class numbers with one multiplication. **[Lean]**, outside the submission: it reproduces all 428 rows exactly (`TS/DecT0.lean`,
  `TS/DecT1.lean`). The data shrink by 336,260 digits (14.1 percent of the table, 4 percent of the file); decoding the whole table takes 6.7 s in the
  kernel, and a typical summation theorem needs 37.1 s instead of 36.4 s. The table is data that later checks verify, so no proof about the decoder is needed.
  **[Lean]**, outside the submission: with the rows `T_d` defined through the decoder, all modules that use the table compile without any change to
  the soundness proofs. The final statement is `main_bound_of : HB.Trial (-71268/100000) -> PairCeiling 8 B` with the same `B`
  (`work/lean/D23/MainH.lean`); its hypothesis, the energy of the trial state, does not use the table and is proved in `Solution.lean`. This was checked by
  Lean module by module; the merged file has not been built and the official checker has not seen it.
  The gain in the bound would be small **[conj]**: room for bond dimension about 222 instead of 190, by interpolation about 0.3 percent in P or less than
  0.1 points.

## Approaches that did not help (all numerical unless stated, [conj])
- Extra stationarity rows, positivity and ground-state conditions for even operators (with the identity), spin-3/2 operators: gain at most 1.4 percent.
- Several smaller positivity blocks instead of one: worse at equal cost.
- First estimate of the energy window: product states of 4 x 4 clusters without unitaries reach only -0.632, which gives no gain. The window became
  useful only with the unitaries across the cluster boundaries and with magnetically ordered clusters.
- First-order solvers (ADMM, augmented Lagrangian with Newton-CG): stall at a few percent accuracy because the dual problem is degenerate.
- Exact integer environments for the 4 x 12 state: correct, but more than 30 GB and about 1900 s per kernel pass.
- Storing data in string literals instead of hexadecimal numerals: unpacking in the kernel is far too slow.
- Rounded chains with growing digit width: 35 GB for 8 distant pairs; rounding after every site keeps the width constant.
- Extending the ground-state operators without adding the pieces of their commutators to the positivity set: 0.01567 to 0.01566, no gain.
- Splitting [1, 2.25] into more intervals: at most 0.7 percent, but about 1 MB more data.
- Removing small eigenvalues of the slack functional of [-4, 1] before rounding: the repair step moves the bound from 0.0141 to 0.0162. Storing the same
  matrix with few fine and many coarse columns works (0.01425).
- Larger groups of distant pairs in the trial-state check: 28 GB for 8 pairs, more than 45 GB for 16 pairs in one theorem.
- Parallel elaboration of the kernel checks: Lean runs them one after the other anyway (measured again: four checks need 18 s with and 16 s without
  asynchronous elaboration) and keeps the memory of all of them (42 GB for one interval).
- Bond dimension 240 for the 4 x 12 state (-0.71425, floating point): P lower by only about 0.4 percent compared with 190, but about twice the time and,
  by estimate, more than 25 GB for its checks.
- Fewer digits for the small tensor entries of the trial state: saves only 7 to 13 percent of the source size at equal energy.
- Trial state with bond dimension 200 in one file with everything else: the official checker stopped it after 17 minutes at the 30 GB limit (20 to 26 GB
  for the pair checks on top of the library). Bond dimension 160 with the better pattern has the same energy and needs 21 GB; with the pair checks cut into 11 groups, bond dimension 190 also
  fits (18.9 GB for the largest group alone).
- 4 x 16 clusters with walls: random starts get stuck between -0.690 and -0.697, states joined from 4 x 12 and 4 x 4 pieces reach -0.710675 (chi 160).
  Two joined 4 x 12 clusters (4 x 24): only 0.0009 per site better at chi 100.
- Different bond dimensions along the chain at equal cost: about 0.0002 per site, not worth the change.
- Speeding up the summation check (measured in the kernel): one check for all three intervals, constants written into the check, or a leaner loop over
  the commutator words all need the same time as the present form. Once per theorem the kernel computes the rows of the factors (1.7 s), their reversed
  and twisted forms (2.7 s), the commutator rows (0.5 s) and the table rows (0.9 s); this is about 6 s of the 35 s of a typical summation theorem.
- A check of the table function outside its range (index 192 for the 4 x 12 cluster) is false; the final theorem uses the guarded form.
