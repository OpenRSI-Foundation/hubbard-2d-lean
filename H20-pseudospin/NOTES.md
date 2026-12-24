# Notes: minimal pseudospin of the 1/8-doped square-lattice Hubbard model

Target theorem in `Solution.lean`: `hubbard_minimal_pseudospin_from : Hubbard.MinimalPseudospinFrom (6293 / 1000 : ℝ)`
(for every U >= 6.293 and every torus of side L = 4(m+1) >= 32, every ground state with
N_up = N_dn = 7 L^2 / 16 is annihilated by K).

Marks: [L] proved in Lean, [P] proved on paper only, [C] conjectured or numerical evidence only.

## Proved in Lean [L] (all in `Solution.lean`, axioms propext, Quot.sound, Classical.choice)

1. *Reduction* (`minimal_of_no_stable`). If a ground state at density 7/8 (N_up = N_dn = 7 V / 16) is not annihilated by K,
   then on the same torus there is a normalised eigenvector `v` in a sector (a,b), a + b <= 7 V / 8, which is
   *stable*: adding or removing one electron of either spin costs at least +U/2, -U/2 respectively
   (`structure Stable`). The step uses the pseudospin algebra, the spectrum shift by U under K, and the
   minimisation of E - (U/2) N over all sectors below the filling.
2. *Consequences of stability* (`frm_N`, `frm_A`). For every operator psi in the span of words with charge -1 or +1,
   <psi^T psi> >= 0 and <psi^T [H - (U/2) N, psi]> >= 0, and the second form is symmetric.
3. *Functional* (`Lo`). Sum over translations, the point group of the square, spin flip; invariant under these and under
   transposition; |Lo(w)| <= Lo(1) for every normal-ordered word w.
4. *Rounded Gram matrices* (`rowsV_nonneg`, `N_nonneg`, `Z_nonneg`, `A_rows`). Integer rows, split by the irreducible
   representations of the point group, give nonnegative combinations of the forms in 2.
5. *Checked evaluation* (`ge_part`, `ge_rwF`, `ge_emF`, `ckF_sound`, `ge_rtF`, `ckPY_sound`). The kernel evaluates the
   combinations in normal order and compares them with stored lists of terms. Packed arithmetic is used throughout: one natural
   number holds one digit of 80 bits for every seed (inner products of rows), or one slot of 256 bits for every term
   (symmetry images, normal order, sorting network, merging). The matrix entries are the digits of packed columns
   (`mkZ`, `rowZ`); a vectorised test (`okYy`, `Vy_of`) bounds all digits of a column at once. The rows of the Gram matrices may be
   distributed over the theorems in any way (`rowsG_sum`, `ge_rtS`, `P_nonneg`). The functions that unpack the compressed data
   (`spR`, `glD`, `glB`) need no statement, because all tests are made for their results.
6. *Certificate for all U >= 6293/1000* (`no_stable`). Two exact integer identities
   (I)  8000 N0 + 4000 A_T + 6293 A_V = c0 + c1 n + (remainder bounded by tol),  16 c0 + 7 c1 + 16 tol < 0, c1 > 0,
   (II) N1 + A_V = c0' + c1' n + (remainder),  16 c0' + 7 c1' + 16 tol' <= 0,
   with N0, N1 and A_T + (U/4) A_V nonnegative; adding (I) and (1000 U - 6293) times (II) contradicts density <= 7/8.
   The numbers were found by semidefinite programming (interior point method, low-rank polishing, rounding). The proof
   uses only the integer data in the file.

## Proved on paper only [P]

* Below half filling F(N+2) <= F(N) for F(N) = min E(N) - (U/2) N. Proof: H - (U/2) N commutes with K^T, and K^T x != 0 for a
  state x with N < V electrons, because K K^T = K^T K + (V - N).
* Spin reflection positivity gives f(7/8) - f(1) >= U/128 for the energy densities at mu = U/2 and every U > 0. Proof: a
  particle-hole transformation of one spin species turns H - (U/2) N into T_up + T_dn + (U/2) sum_x (n_up - n_dn)^2 up to a constant.
  For a real field h the cross term of (n_up - n_dn - h)^2 is -2 Tr(W^T a W b) with the state matrix W, a = n - h/2, b = n + h/2; the
  Schwarz inequality for |W| and |W^T| gives E(h) >= E(0). For the uniform field h = -d and a state with density 1 - d this
  reads E(state) - E(half filling) >= (U/2) d^2 V; take d = 1/8. This excludes a macroscopic violation of the target, not a
  violation of order one on a single torus. It is not used in the Lean proof.
* If the target failed on a sequence of tori for some U, there would be stable states (in the sense of 1) at density
  at most 7/8, and the number of electrons that can be added at no cost would stay bounded along the sequence.

## Status of the target

* U >= 6293/1000 = 6.293: [L].
* 0 < U < 6293/1000: open here. [C] The semidefinite bound improves slowly with more operators (about 0.0157 in the density
  for one unit of U), so that this method alone does not reach U = 0.

## Approaches that did not work (numerical experience, no claims)

* Stability of the ground state against number-conserving local operators: gain in the density bound at most 0.00007.
* Stability against adding or removing two electrons: no gain once all three-letter words of a small region are included.
* Positivity of even operators, T2-type and mixed T2'-type conditions, spin-3/2 fields, two-field conditions with momentum
  relaxation (only useful for U < 0.4), cluster density matrices, commutator towers: gains near zero.
* First-order (ADMM) solutions: bounds too weak for a rigorous certificate.
* Reflection positivity, attractive-model picture, two-copy rotations, slowly varying pair operators, cutting and pasting,
  continuity in U: no contradiction with an order-one violation was found.

## Proof gaps

None in the submitted theorem. No statement about U < 6293/1000 is claimed.
