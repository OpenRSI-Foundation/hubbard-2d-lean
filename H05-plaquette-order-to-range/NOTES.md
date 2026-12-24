# Notes

State: 2026-12-23 20:31 EST. The files named below are in `work/lean/Blk/` and `work/lean/Plq/`; `Solution.lean` is the concatenation of the 269 of them that `Blk/FinalTwo.lean` needs, without comments.
Labels: [Lean] compiles without `sorry`, axioms propext / Quot.sound / Classical.choice only ([Lean, supplied]: from the supplied files); [paper] or [proof] argued on paper only, and the entry says
"complete proof" when the argument is complete; [sketch] or [formal ...]: an argument with gaps, which counts as conjectured; [conjecture]; [numerics] computer evidence in floating point;
[failed attempt]; [assessment] my judgement, neither proved nor refuted; [heuristic] a plausibility argument, which counts as conjectured; [open]. The section "Idea of the proof" summarises statements that are proved in Lean (list in "Proved").
Entries without a label in "Failed approaches" are corrections of Lean statements, made before the final proof. Nothing below is conjectured unless it says so.

## Submitted theorem
- [Lean] `hubbard_plaquette_order_to_range : Hubbard.PlaquetteOrderToRange (13173519889/5000000000) (1999999999999999/1000000000000000)` (`Blk/FinalTwo.lean`), 269 modules.
  Official checker, finished 12:06 EST: valid, milestone L3, score 56.667, 4096 s, 25.1 GB peak. Second run in a fresh clone of the task directory, finished 13:24 EST: valid, 4206 s, 25.7 GB peak. Third run in another fresh clone, finished 17:58 EST: valid, 4809 s, 24.9 GB peak (slower, with other calculations running at the same time).
- [Lean] The same modules prove every exponent 0 < a < 2 (`PlaqFour.Fin2.range_below`).
- [Lean] Earlier versions, also accepted by the checker: a = 1.333333333333333 (`Blk/FinalFour.lean`, 242 modules), a = 1 (`Blk/FinalOne.lean`, 194 modules), a = 0.999999999; the `blocks` statement is `Blk/MainC.lean`, `blocks_of_three`.
- `Solution.lean` is the joined file without its comments (`work/scripts/join.py`, then `work/scripts/strip.py`); with comments it would be 2,317 bytes too long. The commented source is `work/lean/`.

## Idea of the proof
1. Second-order perturbation theory maps low-energy states of the weakly linked plaquettes to low-energy states of a spin-1/2 XXZ model on the
   plaquette torus with anisotropy 1 - 10^-11 < Delta < 1.
2. The XXZ model gets a penalty (A/N^2) * (sum over all l x l blocks of the squared block order parameter). A and l are fixed, the side N grows.
   The penalty couples the two halves of the torus only weakly, so Gaussian domination and reflection positivity hold up to errors that vanish
   as N grows. The certificate of the earlier proof (`plaquette.lean`) then gives order in every ground state of the penalised model.
3. Hence HT + penalty >= E0 + A c on some fixed torus. A site-weighted (plateau) chessboard estimate carries this to all larger tori:
   every state with energy density close to the minimum has block order at least c/2, with c independent of l.
4. The third spin component of the block order is at most the second one at low energy density, so the in-plane part has order as well.
5. For `range`: a measurement argument with Gaussian domination shows that block order of a fixed size persists up to blocks of size
   (excess energy density)^(-1/2). A rotated second-order expansion on the bipartite plaquette lattice has no third-order terms, so the
   excess energy density is of order s^2 in units of the effective coupling. This gives every a < 1.
6. For a > 1 the fourth-order terms of the effective model must be kept. They are translation invariant sums of words on unit squares and on three sites in a row.
   - Words even under exchange of the two plaquette states: two-site terms are small corrections of the reflection positive couplings. The ring terms have the wrong sign; one
     two-state register per boundary site measures D_j = bb_j - bb_(j+1) and makes them reflection positive at the cost eps^2 per site (eps = relative strength of the fourth order).
   - Odd words break reflection positivity (the reflection contains the exchange). They are removed plane by plane: classical registers record short bursts of three bond events of a place. If the record is
     forgotten, the original operator comes back exactly; in the reflected operator the rotation between two recorded histories costs energy. A counting argument over reflection patterns removes all planes,
     first in one, then in the other direction.
   - A register with one decay rate costs eps^(4/3) per place (this gave a < 4/3). With K record types of rates (nu+1)/eta, eps = eta^(K+2), and weights whose moments of order 1, ..., K-1 vanish, the cost is
     eta^(2K+2) = eps^((2K+2)/(K+2)). A new first event must restart the record from every label. For K -> infinity the cost approaches eps^2.
   - Result: Gaussian domination for the full fourth-order model up to eps^((2K+2)/(K+2)) per site, hence block order up to every size eps^(-b) with b < 1, that is s^(-a) with a < 2.
   - The energy expansion of the plaquette model then has to be known up to a relative error s^4: the remainder after the fourth order is of sixth order, because the odd orders vanish.

## Proved
- [Lean] `chess0`, `chess1`, `plateau`: chessboard estimates, site weights, plateau weights (`Blk/Weight*.lean`).
- [Lean] `gd_exact`, `gd_pen`: Gaussian domination, exact and with penalty (`Blk/Field*.lean`).
- [Lean] `rp_pen`: reflection positivity of the penalised ground states at every nonzero frequency (`Blk/RP*.lean`).
- [Lean] `spec_pen`: the spectral certificate for these states (`Blk/Spec*.lean`). [Lean] `local_avg`: the local certificate (`Blk/LC*.lean`).
- [Lean] `localise`: step 3 (`Blk/Local*.lean`). [Lean] `lemma_Z`: step 4 (`Blk/LemZ*.lean`).
- [Lean] `rot_pgs`, `exists_pgs`, `moments`, `GA_abs`: symmetries, existence, bounds for moments (`Blk/Sym*.lean`, `Blk/Moment*.lean`, `Blk/MainB.lean`).
- [Lean] `blocks_of_spin`: from the spin statements to the Hubbard model (`Blk/PC_*.lean`, `Blk/Trans*.lean`).
- [Lean] `upscale`: step 5 (`Blk/Up*.lean`). [Lean] `PlaqCoh.gas2`: energy comparison with relative error s^2 (`Blk/Gas2*.lean`).
- [Lean] `gas4`, `tile`, `soft`, `range_one_of_spin`: the separate proof for a = 1 (`Blk/Gas4*.lean`, `Blk/Tile*.lean`, `Blk/Soft.lean`, `Blk/RangeOne*.lean`). Of these only `Gas4Def`, `Gas4Exp`, `Gas4A`-`Gas4D`, `Gas4YA`, `TileB`, `RangeOneA` are still used in the submitted file.
- Step 6, definitions and statements in `Blk/FourDef.lean`, `FourReg.lean`, `FourGas.lean`:
  [Lean] `growth` (reflection positivity for operators that need not be symmetric, `FourGA`), `gadget` (exclusion register, `FourGadA`), `growthLL` (growth bound of the reflected operator with registers, `FourLL*`),
  `passive` (exact forgetting and elimination of odd terms at one reflection, `FourPasA`), `extended` (Hamiltonian with exclusion registers, `FourExt*`), `odd_cut`, `fld_cut`, `sec_cut` (one reflection: odd terms, fields, sector, `FourCut*`),
  `bridge` (the torus cut into halves, `FourBri*`), `planes` (odd words form plane families, `FourPla*`), `elim` (elimination of all planes and of bond fields, `FourEli*`), `gd4` (Gaussian domination with all fourth-order terms, `FourGd*`),
  `up4` (block order over scales, `FourUp*`), `words`, `cov`, `expand4x` (fourth-order operator of the plaquette gas as a sum over words, covariance, expansion, `FourWor*`), `local4`, `rel4`, `sym4`, `strings` (locality, symmetry, normal form,
  `FourLoc*`, `FourRelA`, `FourSym*`, `FourStr*`), `en4` (energies, `FourEn*`), `range4_of_spin` (assembly, `FourRan*`).
- Not part of the submitted file, because the `Lim*` versions replace them: `growthLL` (`FourLLB`, `FourLLD`-`FourLLF`, `FourLL`), `elim` for the exponent 4/3 (`FourEli`), `FourWorC`, `range4_of_spin` (`FourRan`), `Gas4`, `Gas4YB`, `Soft*`, `Tile`, `TileA`, `TileC`, `TileD`, `RangeOne`, `RangeOneB`, `OneDef`, `MainD`, `MainE`, `MainT`.
- Step 6 for every a < 2, definitions and statements in `Blk/LimDef.lean`, `Blk/LimGas.lean`:
  [Lean] `lim_reg` (algebra of the registers, exact forgetting, `LimReg*`), `lim_one` (estimate for one place, `LimOne*`), `lim_gro` (all places together, `LimGro*`), `lim_pas` (elimination at one reflection, `LimPas*`),
  `lim_dress` (shift operators in the presence of the exclusion registers, `LimDre*`), `lim_odd` (one reflection of the torus model, `LimOdd*`), `lim_box` (nested commutators stay local, `LimBox*`), `lim_planes` (`LimPla`),
  `lim_elim` (all planes, `LimEli*`), `lim_gd`, `lim_up` (Gaussian domination and block order over scales, `LimGdo*`), `lim_expand` (expansion with a remainder of sixth order, `LimExp*`), `lim_energies` (`LimEne`), `lim_range` (assembly, `LimRan`).
- [Lean, supplied] everything in `Blk/PC_*.lean` (from `coherence.lean`) and `Plq/*.lean` (from `plaquette.lean`).

## Failed approaches
- [paper] Plan v2 needed that 2k reflections make any function on a torus of side 2^k constant. False: about N/2 reflections can be needed, and the
  accumulated penalty error does not vanish. Replaced by plateau weights and by mirrored sources with doubling supports.
- [numerics, convex programs in `work/num/comp.py`, `joint2.py`, `joint3.py` and exact diagonalisation in `edsign.py`; rerun at 19:52 and 19:58 EST, outputs `work/num/out_comp_rerun.txt`,
  `out_joint2_rerun.txt` (equal time only: 0.2822), `out_joint3_rerun.txt`, `out_edsign_rerun.txt`] Equal-time reflection positivity with sources ad_H^n(S_a), n <= 2, with the supplied local certificate: cost 0.283 (rerun: 0.2829) > 0.2306
  (the threshold is the local bound lam = 0.230598 of the supplied certificate, `files/seed/plaquette-notes.md`). This concerns equal-time positivity only: programs that add
  Matsubara or bath sources go below the threshold (0.2205, 0.2167, 0.1773 in the same outputs; the first is the cost 0.220598 of the spectral part of the supplied certificate).
  An earlier value 0.1865 was wrong (sign error).
- [proof by counterexample, `work/num/sqrtineq_cert.py`, output `out_sqrtineq_cert.txt`, 19:51 EST] The operator inequality tr R(B-R) >= 0 for R = sqrt(A^2 + B^2) - A with A, B >= 0,
  wanted for a square-root version of reflection positivity of low-energy states, is false: A = [[3, -3], [-3, 3]], B = [[0, 0], [0, 1]] give tr R(B-R) = -0.0609...
  (closed form of the 2 x 2 square root, evaluated with 50 digits; the random search `work/num/sqrtineq.py` finds ratios down to -0.118).
- [numerics, `work/num/t_num10/domains.py` and `charge.py`, outputs `out_domains_*.txt` and `out_charge_*.txt`, 20:11 to 20:15 EST, half filling, Delta = 0.95, eps = 0.02 and 0.01]
  Reflections only in planes of larger spacing (`work/design/beyond2.md`, item 7) do not reduce the third error at the sizes I can reach. With the sign of the odd terms
  equal to (-1)^floor(x/Ld) of the centre column (Ld = 1 is the alternating pattern), the gain (E_uniform - E_pattern)/(N eps^2) is far larger for domains than for the alternating pattern and does not fall in proportion to the number of sign changes:
  0.67, 3.31, 3.31 for Ld = 1, 2, 4 on 8 x 2; 0.66, 2.80 for Ld = 1, 5 on 10 x 2; 3.36, 8.37 for Ld = 1, 2 on 4 x 4; 4.98, 14.37 for Ld = 1, 3 on 6 x 3 (the same within 0.5 % for eps = 0.01; second-order perturbation theory, `work/num/t_num10/perturb2.py`, `out_perturb2_{8x2,4x4,16x1}.txt`, 20:22 EST,
  reproduces the gains on 8 x 2, 4 x 4 and 16 x 1 to within 0.3 %).
  Second order on 24 sites (`work/num/t_num10/perturb3.py`, `out_perturb3_{8x2,12x2,8x3}.txt`, 20:27 to 20:29 EST; on 8 x 2 it reproduces the Nelder-Mead rests of `charge2.py` to within 0.002):
  12 x 2: gain 3.24 and 2.36, rest after the density term 0.14 and 0.40 for Ld = 2, 6; torus 8 x 3: gain 11.72 and 15.49, rest 0.17 and 1.07 for Ld = 2, 4.
  [proof] The uniform pattern and its sign flip have exactly the same energy, since C = prod X commutes with H0, anticommutes with V and keeps the sector; so any gain of a pattern over the uniform one is caused by its sign changes, and the numbers show that it is not localised at them.
  Subtracting the best multiple c sum_j sigma_j Z_j of the density (c from -2 to 12 in steps of 0.5, chosen separately for each pattern) removes 57 % to 96 % of the gain and leaves
  0.29, 0.15, 0.57 on 8 x 2; 0.27, 0.48 on 10 x 2; 0.35, 0.34 on 4 x 4; 0.43, 1.31 on 6 x 3 (best c between 1.5 and 10.5, depending on the pattern). Item 7 needs this rest per site to tend to zero as the spacing grows;
  on these sizes it does not fall with the domain length (on 8 x 2 it is smallest for Ld = 2; on 4 x 4 it is 0.35 and 0.34; on the other lattices it is largest for the longest domains).
  Domains of length at most 6 are too short to decide the question.
  On chains of 16 and 20 sites (a different, critical geometry; 20:18 EST, `out_domains_16x1.txt`, `out_domains_20x1.txt`, `out_charge_16x1.txt`, `out_charge_20x1.txt`) the patterns with even Ld,
  which have no component at momentum pi, give before and after the subtraction 0.89 and 0.07, 2.05 and 0.96, 2.54 and 1.07 for Ld = 2, 4, 8 (16 sites) and 0.88 and 0.08, 2.62 and 1.05 for Ld = 2, 10 (20 sites):
  the rest does not fall up to Ld = 10 there either. Odd Ld contain the momentum pi, where the response of the chain is large (22.6 and 26.0 for Ld = 1); for them the scan of c ends at its edge
  or does not lower the gain, so I quote no rest. On the ladders and tori above, odd Ld also contain pi in the x direction.
  Subtracting also the energy density c2 sum_b sigma_b h_b (h_b the bond term of H0) gains nothing: the best c2 is 0 [proof: C composed with the translation by Ld maps the Hamiltonian with c2
  to the one with -c2, and the gain is convex in (c1, c2)] [numerics, `work/num/t_num10/charge2.py`, `out_charge2_{8x2,16x1,4x4}.txt`, 20:20 EST: Nelder-Mead gives |c2| <= 0.001 and the rests above to within 0.008].
- [paper] Penalising only one in-plane component gains nothing: a rotation moves the order to the other one.
- [paper] RP-compatible couplings of strength going to zero select particular ground states, not all low-energy states.
- [paper] An in-plane field B (Lee-Yang) for a > 1 gives an energy error B + s^4/B, which is no gain.
- [paper] First version of the registers for a > 1: rotation between the two halves at a cost eps^(8/7); replaced by the passive registers (4/3).
- [Lean] The first version of the statement behind a = 1 (`StmtSoft`, no lower bound of the energy) is false: counterexample in `Blk/scratch/SoftNeg.lean`.
  The corrected statement `StmtSoftB` is the one that is proved and used.
- [paper] An earlier remark of mine, that the fourth-order terms even under exchange of the two plaquette states can always be completed to a
  reflection-positive form at relative cost s^4, is wrong for the four-plaquette ring terms: they have the wrong sign [numerics, U = 0.5, 1.5, 2.6347, 4.0]. The exclusion registers repair this.
- [paper] Statements of step 6 that had to be corrected before they were proved: `StmtGA` first used a charge that is not conserved on unequal registers; `StmtGad` had a uniform commutator bound; some symmetry hypotheses were missing;
  `StmtElim`, `StmtGD4` were first stated with Poisson fields instead of bounded bond fields.
- [paper] A register with K types whose first event is only possible from the idle label: the term of first order does not cancel. The first event must be possible from every label.
- `StmtPK` first asked for class preservation of every single coupling; its application only provides it for the sum. Corrected before the proof. The statements with K are only meaningful for K > 0.
- The first checker run for a = 1 was rejected: in the joined file two short names resolved to declarations of another module. Names are now qualified, and `work/scripts/tail.py` tests this before a checker run.

## Open
One-line index of all design notes on a >= 2 and on `order`, with the point where each stops: `work/design/INDEX.md`.
- [open] `order` (fixed s, infinite volume) and range exponents a >= 2.
- [paper] What is missing for a > 2, as one inequality. Let H0 be the XXZ model, V the odd fourth-order terms, E(h, eps) the lowest energy of H0 + eps V with a slowly varying bond field h on the M x M torus.
  Needed: E(h, eps) >= E(0, eps) - C |h|^2 - C eps^(2+kappa) M^2 for some kappa > 0. Known [Lean, `StmtGD4K` in `Blk/LimDef.lean`, where a lower bound of the reference Hamiltonian `Href` takes the place of E(0, eps)]: the same with eps^(2-d)
  in place of eps^(2+kappa), for every d > 0 (the registers with K record types); the exact exponent 2 is not proved.
  Reflection positivity compares with the pattern in which the sign of V alternates, and that pattern has a lower energy by a true amount of order eps^2 per site
  [numerics, `work/num/t_num10/altpattern.py`, `out_altpattern.txt`, 19:43 to 19:46 EST, half filling, N = number of sites: with the sign alternating from column to column, (E_uniform - E_alternating)/(N eps^2) = 0.48 to 0.67
  on ladders of 8 to 20 sites, 3.4 to 5.3 on the tori 4 x 3, 4 x 4, 4 x 5, 6 x 3, nearly the same for eps = 0.01, 0.02, 0.05, while the uniform odd terms lower the energy only by 0.00 to 0.10 N eps^2]. The sixth order of the energy expansion has to be included as well.
  The exclusion registers for the ring terms of the wrong sign also cost eps^2 per site, so a cost below eps^2 is needed there too (a dressing might give it: `work/design/dressed_rp.md`, section D, formal only).
- [paper, conditional] A shorter argument that would give the exponent 2 (kappa = 0) if the static response to V is bounded, found after the Lean proof and not used in it: write H0 + eps V + source(h) = lam (H0 + source(h)/lam) + (1-lam)(H0 + eps V/(1-lam)). Concavity of the lowest energy, Gaussian domination for H0 alone and
  a bound E(0, x) >= E(0, 0) - C x^2 M^2 for |x| <= 4 eps would give E(h, eps) >= E(0, eps) - C' eps |h| M for |h| <= eps M (without that bound concavity alone gives only |h| eps^(1/2), see `imaginary_coupling.md`, section 2). That bound is proved here only with eps^(2-d), d > 0, which gives eps^(1-d/2) in place of eps; it holds with eps^2 when the static response to V
  is bounded per site, uniformly in the volume and along the path H0 + t V, |t| <= 4 eps (then the second derivative of the concave function E(0, t) is >= -C M^2), which I do not know for the odd terms.
  [numerics, `work/num/t_num10/out_altpattern.txt`] At fixed particle number (half filling) the uniform odd terms lower the energy by only 0.00 to 0.10 N eps^2 on 8 to 20 sites (ladders: 0.000, 0.014, 0.019, 0.020 for 8, 12, 16, 20 sites;
  tori: 0.018 to 0.097, largest on 6 x 3, no clear trend; in second order on 24 sites 0.019 on the ladder 12 x 2 and 0.109 on the torus 8 x 3, `work/num/t_num10/out_perturb3_{12x2,8x3}.txt`, 20:29 EST);
  with all particle numbers their density response adds about chi v_1^2 eps^2/2 per site [heuristic]. Small sizes say nothing about uniformity in the volume.
- [paper, complete proof in `work/design/example_current.md` (up to two standard facts it marks), rechecked by me at 18:52 EST; numerical check `work/num/aux.py`, output `work/num/out_aux.txt`] The tools of this proof cannot give more than a = 2 by themselves. Example: the XXZ model with a free auxiliary spin on every bond and
  V = sum over bonds of (current on the bond) x (sigma^y of the auxiliary spin). H0 is reflection positive with Gaussian domination; V is local, real, odd, U(1) and lattice symmetric, with bounded susceptibility. H0 + eps V is solved by a gauge
  transformation, and it has ground states whose block order is lost at the size 1/eps (in the plaquette model eps ~ s^2, so this would be a = 2). An argument for a > 2 must use a property of the XXZ model that excludes such free
  degrees of freedom, for instance a quantitative uniqueness of its ground state. The example says nothing against a > 2 for the plaquette model itself.
- [paper, written by helpers; algebra and logic of the proofs rechecked by me on 2026-12-23 before 17:16 EST; `work/design/open_A.md` section 1, `open_B.md` sections 1 and 2] Further solvable models in which block order ends at a finite size for every eps > 0.
  (a) `open_A.md`, model D: XXZ spins with classical variables on the sites. The wall energy between the two signs of V is zero, Gaussian domination holds without any loss, but only for fields on slightly dressed spin operators, not for the bare ones. The ground states
  are spirals with a pitch of order eps, and order ends at a size of order 1/eps. (b) `open_B.md`, model A: a variant of the example above, with the cusp of E(h, eps) in h computed; order ends at 1/eps. (c) `open_B.md`, section 2: classical unit vectors with a
  parameter p > 2, where H0 has a unique ground state up to rotation. All tools hold for the bare fields, and order ends at the size eps^(-p/(p-2)), which is later than 1/eps but approaches it for large p. So no fixed exponent above 2 follows from these tools,
  even with uniqueness of the ground state of H0.
- [paper, same status, `open_B.md` sections 4 and 5] Bounds that use that V is real in the occupation basis: E(H0 + sum_w B_w T_w) >= E(H0) - C sum_w |B_w|^(3/2) for T_w = Z_j (X_i Y_k - Y_i X_k); for Hamiltonians with non-positive off-diagonal entries,
  bounded fourth moments of the ratios psi(x')/psi(x) of the positive ground state under one hop. Neither gives an exponent above 2.
- [paper, written by a helper; I rechecked Lemmas 1 to 3 of `open_C.md`; of its reading of the cited paper I checked only the failing step S5 against the paper text (Lemma 20.1(2), Theorem 19.1, proof of (22.7)), at 18:34 EST: it agrees] The method of arXiv 2612.23527 fails for U(1) symmetry at one identified step. For the simplest model with exact positivity, and assuming a U(1) version of the paper's fixed-scale input that nobody checked, the missing input would be a lower bound exp(-b^k), k < 0.8, for the spectral gap in boxes of side b with a frozen exterior. That conditional statement is a sketch (Proposition 4 of `open_C.md`), and the doped plaquette model also lacks exact positivity, so `order` needs at least two new ideas.
- [paper] Corrected statements of my own: reflecting only in sparse planes gives at best the exponent 4/(3-k) <= 2 (not 4/(2-k)); a decay rate for the energy of a wall between the two signs of V does not suffice for a > 2.
- [failed attempt, `work/design/positive_route.md`, `walls_route.md`] A route that does not use reflections: positive ground state, transport of one pair through configuration space, Lee-Yang property of exp(-tH). I checked its steps again on 2026-12-23 at 17:10 EST:
  step T3 has a gap. Regions in which the amplitude for one more charge falls off slowly ("soft walls") are not excluded, neither by positivity nor by the energy bounds, so nothing beyond 1/eps follows even for Hamiltonians with non-positive off-diagonal entries.
  What remains is a lemma [paper, complete proof in `work/design/ratio_lemma.md`]: for the positive ground state of such a Hamiltonian the ratios psi(x')/psi(x) under one hop have all positive and negative moments bounded uniformly in the volume.
  [numerics, `work/num/t_num10/ratio.py`, output `out_ratio.txt`] On the 4 x 4 and 6 x 3 tori (16 and 18 sites) the exact relations behind it, mu(r > K) <= K^-2 mu(r < 1/K) and
  E r^p = E r^(2-p), hold, and the one-hop ratios lie between 0.17 and 5.9.
  [numerics, `work/num/t_num9/leeyang.py`, output `out_leeyang.txt` (rerun at 18:50 EST), 4 x 4 torus] The Lee-Yang property holds for anisotropies |Delta| <= 1 and at 1.3, also with odd terms up to 0.4; it fails with second-neighbour hopping of the other sign at strength 0.2 and holds at 0.05 and 0.1.
- [formal second-order argument, not a proof, `work/design/dressed_rp.md`] Reflection without the exchange of the two plaquette states, repaired by a change of the records at the plane. At second order the loss eps^2 per site disappears, but a rate
  is still needed for the massless odd states. My first version claimed that no small denominators occur; that was wrong and is corrected in the file. [numerics, `work/num/t_num10/rp_uniform.py`, outputs `out_4x4.txt`, `out_8x2.txt`, `out_16x1.txt`;
  summary corrected 19:54 EST] Under the plain reflection (without the exchange) the X-susceptibility between two halves of 16 sites stays positive for eps <= 0.2 on the 4 x 4 torus
  and the 8 x 2 ladder; on the ring of 16, with the odd terms Z_j (hop), its smallest eigenvalue at frequency 4 becomes negative, -3e-6 at eps = 0.1 and -2e-5 at eps = 0.2
  (largest eigenvalue 0.1; still +1.1e-6 at eps = 0.05), and with ZZZ at eps = 0.2 it is negative at frequencies 1 and 4 (-1.0e-5, -1.3e-5); a shift of order eps^2 as the formal argument predicts (`dressed_rp.md`, section F).
- [paper, complete proof from the cited criterion of Borcea and Braenden, `work/design/stable_ground_state.md`, section 1] For |Delta| <= 1 the amplitudes of the XXZ ground state in a sector are the coefficients of a stable polynomial.
  [numerics] The bound is sharp at Delta = 1. All fourth-order terms together are tolerated up to about eps = (1 - Delta)/5 on the 4 x 4 torus, which is below 1e-11 at the submitted U.
- [paper, complete proof, same file, section 6] For real U(1)-symmetric Hamiltonians with non-positive off-diagonal entries in a field b in the X direction: <Y_t^2> <= C |t|^2 b^(-1/2), without reflection positivity and without a gap.
  It does not cover the effective model, whose second-neighbour hops have both signs. [numerics, 4 x 4] The bound also holds with the odd terms at eps = 0.1.
- [paper, conditional theorem with complete proof, `work/design/imaginary_coupling.md`] Let Z(h, z) be the partition function of the spin model in a box with complex strength z of the odd terms and a slow field h. If Z(h, z) and Z(0, z) have no zero for |z| < r,
  then, per site, e(h, eps) >= e(0, eps) - C |h|^2 - C n^2 |h| eps^2 / r^2 with n = O(1 + log(r/|h|)), under the conditions of the note: Gaussian domination at eps = 0, local terms of bounded size, 0 < |h| <= r <= 1, a field that couples only to C-even operators,
  eps^2 <= r^2/32, and for ground states both hypotheses along a sequence beta -> infinity with the same constants; here |h| is the largest size of the field on one bond, not the l2 norm used above.
  A version with a uniform field b (section 2b, corrected at 19:03 EST after a referee found that the first version needed Z(0, z) zero-free, which fails) compares b with b/2 and gives magnetisation >= m0 - C n^2 eps^2/r^2 if Z(b, z) and Z(b/2, z) have no zero for |z| < r. With r = R^(-theta), theta < 1/2, in boxes of side R this would remove the obstacle of the odd terms at size 1/eps. In general the hypothesis is open: I can prove only a radius of order 1/(beta N), i.e. R^(-3) at beta ~ R, which gives nothing for beta -> infinity (ground states).
  For the plaquette V the hypothesis on Z(0, z) of the first version fails as beta -> infinity for r above the crossing x* below: on the small tori computed [numerics, `work/num/t_num10/sectors.py`, `out_sectors.txt`, 19:19 EST, 10 x 2 added 19:47 EST],
  and at all sizes, with x* ~ 1/N, by a first-order argument [heuristic]. Z runs over all particle numbers, and at zero field another particle-number sector has the lowest level from real x = 0.105, 0.075, 0.035, 0.065, 0.05, 0.03
  on (4 x 2, 6 x 2, 4 x 3, 8 x 2, 4 x 4, 6 x 3) (first grid point after the crossing; step 0.005, 0.01 for 4 x 4 and 6 x 3), close to (E_1 - E_0)/<V>_1, which is expected to be of order 1/N in the two-dimensional ordered phase [heuristic]
  (on ladders it appears to level off: first-order estimates 0.104, 0.075, 0.065, 0.061 for 8 to 20 sites, first grid point 0.065 on 10 x 2; the two-leg ladder has a spin gap).
  The uniform-field version is not hit by this; there a density-like perturbation gives r(b) ~ b^(1/2), k = 1/2 [heuristic].
  A telescoped form [proof, section 2c of the note] avoids h = 0: if Z(h/2^j, z) has no zero for |z| < c0 |h/2^j|^k, k < 1/2, uniformly in the box and in beta, then
  e(h, eps) >= e(0, eps) - C |h|^2 - C log^2(1/eps) |h|^(1-2k) eps^2 - C eps^(1/k), which is the open inequality with any kappa < 2(1-2k)/(1+2k), for small |h|, eps <= 1/2 and, for ground states, one common sequence beta -> infinity. A referee check (19:28 EST) indicates that this hypothesis fails as well for the zero-sum fields that Gaussian domination
  needs: for a pattern that changes sign under the half-period translation T, U = T prod Z commutes with H0(h) + x V [proof], so the levels of neighbouring particle numbers can cross exactly;
  they do so at x = 0.105 to 0.115 (4 x 2), 0.115 (ring of 8), 0.075 to 0.115 (6 x 2) for h = 0.02 to 0.6, weakly dependent on h [numerics, `work/num/t_num10/ucross.py`, `out_ucross.txt`];
  failure in all large boxes uses x* ~ 1/N [heuristic]. So this route needs the density response of V removed to all relevant orders first, or a formulation without sector crossings [open]. A second caveat is the level crossings at fixed particle number (next lines).
  [numerics, half filling, no field, up to 18 sites: `work/num/t_num10/zerofree.py`, `crossing1d.py`, `crossing2d.py`] On the ring of 14 and on 4 x 4 the gap between the two lowest real parts changes by at most 2 percent for |z| <= 0.3 in the five directions tested.
  On the real axis the ground state first changes its label between 0.36 and 0.99 depending on the lattice (0.36 on the 6 x 3 torus, 0.47 on a ring of 16), and on 4 x 4 not up to 1.4 (there the two levels come within 0.028 at x = 0.58, an avoided crossing; `out_crossing2d.txt`). With a uniform field b and all particle numbers (`zf_field.py`) V itself gives first crossings at |z| = 0.08 to 0.20 for b <= 0.1 and 0.18 to 0.88 for b = 0.3 (rays at 22.5 to 90 degrees), through its density part.
- [paper, `work/design/gap_from_zeros.md`] Can the real stability of the XXZ amplitudes give the local gap (G)? It survives conditioning on a frozen exterior [proof], and the walk that exchanges any two sites has a uniform gap
  in all tests (exact identity, and gap >= 2 for one particle [proof]; reduction gap >= 2N x (gap of the down-up walk of psi^2) [proof]; smallest gap about 2 on up to 10 sites [numerics]; general case [conjecture]). It does not give (G): a real stable one-particle amplitude on a path can have nearest-neighbour gap <= e for any e > 0 [proof].
  [numerics, `work/num/t_num10/sq_lorentz.py`] The measure psi^2 is not real stable at Delta = 0.95 (a matrix of second derivatives has two positive eigenvalues);
  [proof, `gap_from_zeros.md`, section 4] exactly on the ring of 4 sites at half filling for every 0 < Delta <= 1 (there b/a = (Delta + sqrt(Delta^2 + 8))/2 > sqrt 2). A first version of this entry (18:22 EST) also claimed a zero-free sector that shrinks with the size;
  that came from a search that finds near-zeros, not zeros (it fails at Delta = 0, where psi^2 is determinantal), and is withdrawn.
- [paper, exact identity, `work/design/alternating_commutator.md`] For one ratio of the odd terms, alternating in sign, they are a commutator with the XXZ Hamiltonian plus a density term. The plaquette model has a different ratio, so this does not apply to it.
- [sketch, `work/design/stable_ground_state.md`, sections 2 and 3] If the XXZ model in the field b had a spectral gap >= c b^k with some k < 1, and if the perturbed model had the Lee-Yang property, the ground state of the spin model in a field would have block order beyond 1/eps.
  Both hypotheses are open, and so is the step to all states of low energy density, which the Hubbard ground state needs.
- [numerics, `work/num/t_num7/sign4.py`, output `out_sign4.txt`] The odd terms on three plaquettes are close to one fixed combination at U = 0.5, 1.5, 2.6347, 4.0, with a coefficient of the same sign, so a change of U does not remove them. On a 4 x 4 torus the response to a slow field changes
  only by about 1.5 eps^2 (relative) for eps <= 0.1 (`work/num/t_num8/concave.py`, output `out_concave.txt`, rerun at 18:50 EST). This says nothing about large volumes.
- [assessment] For `order` one would need long-range order for a small perturbation of a reflection positive model that is not reflection positive itself, as for hard-core bosons slightly away from half filling. I know no method for this with U(1) symmetry.
  The method of arXiv 2612.23527 uses SU(2) symmetry and exact positivity; both are absent here (`work/design/L4_assessment.md`). This is my judgement, not a proof that it cannot be done.
