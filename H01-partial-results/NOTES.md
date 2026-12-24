# Notes on partial progress

**The target is still open here.** Neither `Hubbard.DWaveOrder (8 : ℝ)` nor `Hubbard.NoDWaveOrder (8 : ℝ)` is proved.
The submission runs in mode `convention` (milestone L0, score 0). `Solution.lean` also contains the partial
results listed below. The checker compiles them but does not grade them.

**Short version** (all items [Lean], details in the sections given)

1. Unconditional, for the exact ground states at U = 8 and doping 1/8: `P ≤ 0.0243 + o(1)`, no eta-pairing order, and no d-wave order at any temperature `T > 0` (sections 1 and 6).
2. No d-wave order if the charge is insulating in a weak sense: a kink of the energy at this filling, a pair gap much larger than `1/V`, localized charge, or a static density response that vanishes at long wavelengths along one single direction (section 2).
3. Order would force the opposite: gapless density waves in all directions, extensively many low levels, a nonzero compressibility, and partners of opposite parity under the quarter turn at neighbouring pair numbers. For `U > 0` it would also force a sharp excitation of the staggered current at the high energy `U - 2μ` (section 3).
4. What cannot work: `DWaveOrder` does not follow from total energies that are known only up to O(1) (`twist_barrier`). `NoDWaveOrder` does not follow from energy densities or expectation values with a fixed error, nor from a finite certificate of the kind used here if its trial energy is not exact (`mixture_barrier`, `precision_barrier`, `certificate_pos`). Neither target follows from locality, filling and symmetry alone. The last point is shown by an exactly solvable finite-range model that has all symmetries of the Hubbard model, including the pseudospin symmetry, and in which every ground state at doping 1/8 is ordered (section 4). Free electrons have the same symmetries and no order. Uniform order is also not stable under weak changes of the interaction if these may have a long range: there is one fixed interaction `W` with the same symmetries (absolutely summable, norm at most 1 per site) such that `H + δW` has no uniform d-wave order for every `U`, every filling and every `δ > 0`, however small (`Kc.hubbard_wall_no_order`). The pure model is the end point `δ = 0` of this family. The same `W` works for every local model that conserves the electron number.
5. Exact restatements: both targets are one-sided slopes of ground energies on finite tori. If an infinitesimal uniform pair attraction does not induce order, then `NoDWaveOrder` holds (section 5).
6. Some related models are decided, all of them far from the target. (a) **Same U, same doping, same order parameter, but patterned hopping:** let half of the 2x2 plaquettes, chosen in any way (stripes, for example), have bonds of strength 1, the other plaquettes bonds of any strength `r < 1`, and let the bonds between plaquettes be very weak (`s ≤ (1-r)·4·10⁻⁶`). Then the statement of `NoDWaveOrder 8` is a theorem, and there is an exact charge gap at doping 1/8 on every torus (`Mt.pattern_no_order_all`, `Mt.pattern_gap_all`). The same is proved for a tiling with equal blocks: every 2x4 block carries an open path of eight sites with hopping 1, and all other bonds of the lattice are very weak (`0 ≤ s ≤ 1/256000`). Doping 1/8 then means one hole for each path (`Cn.path_no_order`, `Cn.path_gap`). Inside the blocks the other bonds may have any strength up to `1/25` if the links between the blocks are at most `1/600000` (`Cn.path_no_order2`). `Cn.family_no_order` states both ends of this family with one parameter `s`: the theorem for `s ≤ 1/256000`, and the target at `s = 1`. The target is the point where all bonds have strength 1 (`Mt.patNoOrder_uniform`, `Cn.chNoOrder_uniform`). The theorems only hold for very weak links, so they stay far from this point. (b) The weak-link model of the official file: at U = 8 both propositions about pair order at doping 1/4 are false (`Mt.not_plaquetteOrder`, `not_plaquetteIteratedOrder`). (c) The uniform model at **half filling** has an exact charge gap and no uniform d-wave order for `U ≥ 10⁴` (`Mt.mott_gap`, `Mt.mott_no_order`). None of this says anything about the uniform lattice at U = 8 and doping 1/8 (section 9).

Status tags: **[Lean]** proved in `Solution.lean` (axioms `propext`, `Classical.choice`, `Quot.sound` only),
**[Lean, dev only]** proved in Lean in the folder `dev/` with the same three axioms, but not contained in the checked `Solution.lean`,
**[paper]** argued on paper only, **[numerics]** floating-point evidence, **[conjecture]** believed, not proved.

Notation: `L = 4(m+1)`, `V = L²` (`vol m`), `Q = dWaveSum m`, `P = ‖Qψ‖²/(32V²)` (`pairDensity`), `N` = particles per spin,
`E(N)` = ground energy with `N` particles per spin, `H` = the uniform Hamiltonian, `n_x` = total density at the site `x`.
All names below live in the namespace `HubbardPartial`.

## 1. Results at U = 8, doping 1/8 [Lean]

| Name | Content |
| --- | --- |
| `pairCeiling_eight3` | **`PairCeiling 8 (243/10000)`**: every ground state has `P ≤ 0.0243 + o(1)`. Best ceiling so far |
| `lowEnergyCeiling_eight` | the same bound for **every** state at doping 1/8, not only ground states: `P ≤ 0.0243 + ε + C(ε) · (excess energy per site)` on large tori. It therefore covers all families of states whose energy density approaches the minimum |
| `amplitude_eight`, `jump_eight` | in the language of section 5: the amplitude of a possible symmetry breaking is at most `0.8806` per site, and an infinitesimal attraction can induce a pair density of at most `0.0243` |
| `pairCeiling_eight2`, `pairCeiling_eight'`, `pairCeiling_eight` | earlier proofs of the weaker ceilings `133/5000`, `19/500` and `3/50` |
| `noEtaOrder_eight`, `noEtaOrder_of_pos` | **No eta-pairing order, at U = 8 and for every U > 0.** With `K = ∑ₓ (-1)^{x₁+x₂} c_{x↑} c_{x↓}`, every ground state satisfies `‖Kψ‖² ≤ ε V²` on large tori, for every `ε > 0`. So one superconducting order is excluded unconditionally in the pure model at these parameters. It is not the d-wave order of the task. The proof for general U > 0 uses no numerics |
| `energy_lower` | ground energy at least `-0.941 V` for every m ≥ 7 (sum-of-squares certificate with 360 operators) |
| `energy_upper` | ground energy at most `-0.48 V` for every m ≥ 1 (explicit antiferromagnetic density matrix) |
| `energy_half2`, `circ_energy`, `circ_inSec` | half-filled ground energy at most `-0.5058 V` for every m ≥ 1. The trial state is built from the Neel state by four layers of one and the same two-site gate, one layer for each class of parallel bonds. Its density is exactly 1 on every site (`dens_one`) |
| `energy_half`, `half_trial` | earlier bound `-(56/125) V` for the same energy, from an antiferromagnetic density matrix |

How the ceiling 0.0243 is proved: in a small pair field `η` the ground states of `H - μN - η(Q+Qᵀ)` satisfy exact conditions,
and integer certificates checked by the kernel turn them into a bound on the pair amplitude for every `μ`
(`amp_eight3`). Each certificate is split into independent kernel checks (`split_sound`, `amp_segS`) to limit memory. `ceiling_of_amp` then transfers it to the canonical ground states. The conditions used are

* positivity of `⟨AᵀA⟩` for combinations of 180 odd operators per spin sector (50 with one, 114 with three, 16 with five letters);
* equations of motion `⟨[H - μN, X]⟩ = O(η)` for a charged polynomial `X` (`FieldGround.statX`);
* positivity of double commutators `⟨[Oᵀ,[H - μN, O]]⟩ ≥ -O(η)` for bilinears at momenta (π,π), (π,0), (0,π) (`FieldGround.fsum`);
* energy comparison with the empty state and with the half-filled circuit state (`le_vac'`, `le_circ'`). The earlier value 0.0266 used the same certificates with a weaker half-filled trial energy (`le_half'`).

The expectation values of the circuit state are rational numbers. They are computed layer by layer from tables for one or two sites, and the kernel checks each table (`chkSt`, `chkP1`, `chkP2`). The pairs of sites
needed from the previous layer are independent because the layers so far only connect sites within one row, one double column or one double row (`fac1`, `fac2C`, `fac3`).

How eta-pairing is excluded: `[H,K] = -U K`, so for a ground state with eta-pairing order the vectors `K^j ψ` with `j` up to a positive fraction of `V` are exact eigenstates with
energies `E - jU`. With the approximate convexity of the energy this forces `E(N₀) ≤ E(half filling) - (U/16) V + o(V)`, which the certified bounds
`-0.941` and `-0.448` contradict (`noEtaOrder_of_energy` for general U). For every U > 0 the same contradiction follows without certificates
from spin-reflection positivity in the form of Lieb and Kubo-Kishi (`reflection`, `reflection_energy`, `half_below_doped`, `noEtaOrder_of_pos`). This argument does not carry over directly to the d-wave pair operator `Q`: the vectors `Q^j ψ` are not
exact eigenstates, and from order in `Q` I only get a parabola above the energy (`compressible_of_dWaveOrder`), not a straight line.

`overview_eight` collects the main facts of this file at U = 8 in one statement, and `targets_exclusive` confirms that the two targets exclude each other.

## 2. Conditions that exclude order, any U [Lean]

| Name | Content |
| --- | --- |
| `noDWaveOrder_of_decay`, `pairDensity_eq_corr` | **Decaying pair correlations exclude order.** `P` is the mean over all displacements `r` of `G(r) = V⁻¹ ∑ₓ ⟨Δₓ† Δ_{x+r}⟩`, the function measured in numerical work. If `G(r) ≤ f(|r|²)` for all ground states on all large tori, with one function `f → 0`, then `NoDWaveOrder U` |
| `noDWaveOrder_of_kink` | **An incompressible filling has no order.** If the ground-energy density as a function of the filling has a kink at doping 1/8, i.e. `E(N) ≥ E(N₀) + μ x + δ |x| - o(V)` for all fillings (`x` = change of the particle number, fixed `δ > 0`, `μ` may depend on the torus), then `NoDWaveOrder U`. Only energy densities enter |
| `robust_of_kink` | the same hypothesis excludes order in every family of states whose energy density approaches the minimum (`RobustNoOrder U`) |
| `ceiling_of_kink` | finite-precision version: with an error `ε` per site instead of `o(V)`, the ceiling is `ε (2048 + 1024|U| + 512(M+δ))/(128 δ²)` where `|μ| ≤ M` |
| `ceiling_of_compressibility` | if `E(N) ≥ E(N₀) + μ x + x²/(2κV) - o(V)`, then `P ≤ (156 + 24|U|) κ + o(1)`: the pair density is at most a constant times the compressibility |
| `noDWaveOrder_of_localizedCharge` | **Localized charge excludes order.** Suppose that at the wave vectors `2π(a,b)/L`, for fixed `a, b ≥ 1` and large L, the charge density of each ground state gets fluctuations at most `A(a²+b²)` after adding the lattice divergence of a field of local operators (uniform bound `κ`; the field may depend on the state and on `(a,b)`). Then `NoDWaveOrder U` |
| `noDWaveOrder_of_hyperuniform` | the same without dressing: `⟨|∑ₓ e^{2πi(a,b)·x/L} nₓ|²⟩ ≤ A(a²+b²)`, i.e. `S(q) = O(q²)` at the longest wavelengths (finite localization length) implies `NoDWaveOrder U` |
| `noDWaveOrder_of_mostlyHyperuniform` | **Exceptions are allowed.** It is enough that `⟨|∑ₓ e^{2πi(a,b)·x/L} nₓ|²⟩ ≤ A(a²+b²)` holds at all but `o(V)` wave vectors, where the exceptional set may depend on the state. So Bragg peaks and soft modes on finitely many lines of wave vectors do no harm |
| `noDWaveOrder_of_transverse` | **Stripes without coherent charge motion across them exclude order**, even if they are metallic along their direction. Precisely: every ground state is a sum of two vectors of bounded norm, and in the first (second) one the charge fluctuations per site at the wave vector `q` are at most `A|q₁|` (`A|q₂|`) after a local dressing. The two vectors allow for stripes in both orientations and superpositions of them |
| `noDWaveOrder_of_structure` | the most general of the charge criteria without local dressing: if `∑ 1/(1+S_k)`, summed over the wave numbers with `k₁+k₂ ≤ δL`, grows without bound in the ground states for every `δ > 0`, then `NoDWaveOrder U` (`S_k` = charge fluctuation at the wave number `k`, see section 3) |
| `noDWaveOrder_of_hole` | if the correlation holes `max(0, (7/8)² - ⟨nₓ n_y⟩)` of the ground states have second moments `∑ d(x,y)² · hole ≤ M V`, then `NoDWaveOrder U`. This holds for example when the density is uniform and connected charge correlations decay faster than `r⁻⁴` |
| `noDWaveOrder_of_waveGap` | if acting with the long-wavelength density modes on a ground state costs at least a fixed energy, then `NoDWaveOrder U` |
| `noDWaveOrder_of_sectorGap` | **A gap in a sector of directions is enough.** If density waves of small wave vector cost at least a fixed energy `γ` whenever the direction of the wave vector lies in some fixed open sector of the first quadrant, however narrow, then `NoDWaveOrder U`. Density waves in all other directions may be gapless |
| `noDWaveOrder_of_dispersion` | the general form: if the density-wave energies `ω(q)` are not summable against `1/q²` at small `q`, then `NoDWaveOrder U`. This includes gaps that close only like `1/log(1/q)` |
| `noDWaveOrder_of_subextensiveLevels` | **A gap above `o(V)` levels excludes order.** If for some fixed `γ > 0` the number of energy levels of the doping-1/8 sector (counted with multiplicity) within `γ` of the ground energy is `o(V)`, then `NoDWaveOrder U`. Degenerate ground states, as in a stripe pattern, are allowed. `noDWaveOrder_of_gap` is the special case of boundedly many levels. Phases with gapless spin waves are not covered by this criterion, but they are by the charge criteria in this table |
| `noDWaveOrder_of_fewSoftWaves` | the same with density waves instead of levels: it is enough that density waves of excitation energy below `γ` occur at only `o(V)` wave vectors |
| `noDWaveOrder_of_polarizability` | **Dielectric response excludes order.** If the weak potentials `l·cos(q·x)`, `l·sin(q·x)` with `q = 2π(a,b)/L` lower the ground energy of the sector by at most `α(a²+b²) l²` (small `l`, large L, any fixed `a, b ≥ 1`), then `NoDWaveOrder U`. The static density response then vanishes like `q²`, as in an insulator |
| `noDWaveOrder_of_static` | **A few wave numbers are enough.** Suppose that for every `n` and `ε > 0`, on all large tori, every ground state has at least `n` wave numbers with `k₁+k₂ ≤ εL` at which its static density response per site is at most `ε`. Then `NoDWaveOrder U`. The wave numbers may depend on the state. (The static response to `cos`, `sin` with wave number `k` is `⟨n_kψ, (H-E)⁻¹ n_kψ⟩`, in Lean `StatResp`.) The criteria above need a condition on a whole region of wave vectors |
| `noDWaveOrder_of_dielectricLine` | **One direction is enough, ground energies only.** Fix integers `p, q ≥ 0`, not both 0. If at each wave number `a·(p,q)`, `a = 1, 2, ...`, the weak potentials `l·cos`, `l·sin` lower the ground energy only by `o(V)·l²`, then `NoDWaveOrder U`. This contains `noDWaveOrder_of_polarizability` |
| `noDWaveOrder_of_gapLine` | the same with a gap: if along one direction the density waves of the ground states contain only excitations of energy at least `G/L`, for every `G` once `L` is large, then `NoDWaveOrder U` |
| `noDWaveOrder_of_insulatingStripes`, `noDWaveOrder_of_pieces` | **Stripes that are insulating along their direction exclude order, in any superposition of the two orientations.** Precisely: every ground state is a sum `v₁ + v₂` of two approximate ground vectors (norm at most `M`, energy residual at most `M/V`), and the static density response per site of `v₁` tends to 0 at the wave numbers `(0,a)`, that of `v₂` at `(a,0)`. The response across the stripes may be arbitrary, so the stripe distance need not be locked to the lattice. `noDWaveOrder_of_pieces` allows any fixed number of pieces |
| `noDWaveOrder_of_pairGap` | if `V·[E(N+1)+E(N-1)-2E(N)] → ∞` along the doping-1/8 sequence, then `NoDWaveOrder U`. This is essentially the theorem of Tasaki and Watanabe (arXiv:2105.10692) in the present setting |
| `noDWaveOrder_of_partners` | **Selection rules: the pair gap only counts for states with the right quantum numbers.** Let `ψ` be a ground state and call a state with `N₀±1` pairs a *partner* if every operator that commutes with `H` and maps `Q` to `χQ` has on it the eigenvalue `χ s`, where `s` is its eigenvalue on `ψ`. So a partner has the same total spin and the same reflection and translation eigenvalues as `ψ`, and the opposite sign under the quarter turn of the lattice. If the energies `e₊, e₋` of the partners satisfy `V·[e₊ + e₋ - 2E(N₀)] → ∞`, then `NoDWaveOrder U`. States with other quantum numbers may be degenerate, so this can also exclude d-wave order in compressible phases. It does not help for stripes that can lie in two directions, because combinations of the two with either sign under the quarter turn have nearly the same energy **[paper]** |
| `noDWaveOrder_of_currentSpectrum` | **No sharp mode in the staggered current, no order (U > 0).** Let `D` be the staggered d-wave current, a neutral operator at the wave vector (π,π), and let `ω = U - 2μ` be the energy of one eta pair (in Lean `EtaFreq`: `U - ω` is the slope of the ground energy per pair at doping 1/8). Suppose that in the ground states `Dψ = (H - E - ω)φ + rest` with `‖φ‖² ≤ M V` and a rest of arbitrarily small weight per site. This says that `D` has no sharp excitation at the one energy `ω`. Then `NoDWaveOrder U`. This criterion concerns high energies, and its proof uses the pseudospin symmetry, so it goes beyond the symmetries of the solvable example in section 4 |
| `noDWaveOrder_of_lowestWeight` | for `U > 0` only the ground states with `Kψ = 0` have to be controlled (`K` = eta pairing). The others are combinations with states that carry no order |
| `noDWaveOrder_of_pairCost` | **A fixed extra cost for one pair excludes order, any U.** If on all large tori one more pair, or one pair less, costs a fixed `γ > 0` more than the slope of the ground energy per pair, then `NoDWaveOrder U`. Unlike `noDWaveOrder_of_pairGap` this looks at one side only |
| `noDWaveOrder_of_response`, `noDWaveOrder_of_amp` | if the ground-energy response to a uniform pair field is sublinear, or the pair amplitude in small fields tends to 0, then `NoDWaveOrder U` |
| `robust_of_response_often`, `robust_of_kink_often` | **It is enough to check special tori.** The response criterion and the kink criterion give their conclusion on *all* large tori if they hold on arbitrarily large ones, for example only on those that fit a stripe pattern |
| `ceiling_of_one_torus` | **Finite-size criterion.** A lower energy bound in one pair field on one torus of side `L` gives, together with the ground energy per site of the infinite system at doping 1/8, a ceiling on all large tori, with a boundary error `8(2+4η)/L` |

The kink and compressibility criteria rest on `response_of_two_slopes`: rotate a state by `exp(±r(Q-Qᵀ))` and compare its energy with two supporting
lines of different slope. The criteria on the charge density (`localizedCharge`, `hyperuniform`, `hole`, `waveGap`, `polarizability`) rest on `dressed_uncertainty`,
an uncertainty relation in the spirit of Pitaevskii and Stringari, valid for **every** normalized state of a
sector, every finite set of momenta and all weights `0 ≤ w ≤ 1`, `τ > 0`:
`64 P ∑ w_k ≤ 128 + 4096/τ + (512+256κ)(π/L) ∑ w_k (k₁+k₂) + τ ∑ w_k² S_k`, where `S_k` is the (dressed) charge fluctuation at `2πk/L`.
`localField_of_support` shows that strictly local operators of bounded norm are allowed as dressing.

## 3. What order would force, any U [Lean]

| Name | Content |
| --- | --- |
| `structure_sum_bare` | **Structure-factor inequality, for every state on every torus.** Let `S_k = ⟨|∑ₓ e^{2πik·x/L} nₓ|²⟩`. In every normalized state with fixed particle numbers and pair density `P > 0`, `∑ 1/(1+S_k) ≤ 4/P + 8/P²`, summed over the wave numbers with `32π(k₁+k₂) ≤ P L`. In the limit of large tori this says that `∫ d²q / S(q)` over small `q` (in a quadrant) is finite, with `S(q)` the charge structure factor per site. The constants are explicit but crude: at `P = 0.02` the condition only becomes nontrivial for `L` above about 10⁶, so it is a statement about the limit and not a tool for simulated lattices |
| `goldstone_sum` | **Quantitative Goldstone theorem, for the ground states of every sector on every torus.** If the density waves at the wave number `k` cost at least the energy `g_k`, then `∑ g_k/(g_k + 32π²(k₁+k₂)²) ≤ 4/P + 8/P²` over the same wave numbers. In the limit of large tori: `∫ ω(q) d²q/q²` over small `q` is finite |
| `static_bound`, `response_of_dWaveOrder` | **An ordered ground state responds at all but boundedly many long wavelengths.** Let `K` be any set of wave numbers with `k₁+k₂ ≤ δL` at which the static density response per site is at most `κ`. Then `P ≤ 2/|K| + 16 √((3+|U|)κ) + 8πδ`, for the ground states of every sector on every torus. So with order `P` the response per site is at least of order `P²/(3+|U|)` at all but about `2/P` of the small wave numbers. Several other results of this table only bound sums or averages over wave vectors |
| `sound_of_dWaveOrder` | **Order needs sound waves in every direction:** there are a velocity `s` and numbers `δ > 0`, `n` such that on all large tori and in every ground state the density waves at all but `n` of the wave numbers with `1 ≤ k₁+k₂ ≤ δL` contain an excitation of energy below `s(k₁+k₂)/L` |
| `loud_of_dWaveOrder` | charge fluctuations exceed `A(a²+b²)` at a positive fraction `θ(A)` of all wave vectors, for every `A`, on all large tori and in every ground state |
| `softWaves_of_dWaveOrder` | density waves are gapless: for every `γ > 0`, on all large tori and in every ground state, density waves of excitation energy below `γ` exist at a positive fraction `θ(γ)` of all wave vectors (`gapless_of_dWaveOrder` is an earlier, weaker version) |
| `etaMode_of_dWaveOrder` | **Order forces a sharp mode at a known high energy, for U > 0.** There is `a > 0` such that for every `ε > 0`, on all large tori, every ground state satisfies `Kψ = 0`, and some unit vector `χ` in the same sector has `‖(H - E - ω)χ‖ ≤ ε` and `⟨χ, Dψ⟩² ≥ a V`, with `D` the staggered d-wave current and `ω = U - 2μ ≥ U/16`. This is a proved version, for d-wave order and exact ground states on finite tori, of the collective mode that [Zhang 1990](https://www.osti.gov/biblio/6720278) derived from the pseudospin symmetry |
| `etaMode`, `mode_split` | the decomposition behind it, for `U > 0` and every ground state with `Kψ = 0`, ordered or not: `Dψ = η + r` with orthogonal parts, `Kr = 0`, `‖η‖² = 256 P V²/(V+16)`, and `‖(H - E - ω)η‖² ≤ ε V` on large tori. So `256 P` is the weight per site of this mode in the staggered current |
| `pair_eigen`, `approx_eigen` | **Adding or removing one uniform pair gives an approximate eigenvector, any U.** For every ground state on large tori `‖(H - E + s)Qψ‖² + ‖(H - E - s)Qᵀψ‖² ≤ ε V²`, where `s` is the slope of the ground energy per pair (`PairSlope`) |
| `extensiveLevels_of_dWaveOrder` | **order needs extensively many low levels:** for every `γ > 0` there is `θ > 0` such that on all large tori at least `θ V` energy levels with the same particle number lie within `γ` of the ground energy |
| `screening_of_dWaveOrder` | the static density response is not dielectric: for every `α` there are `(a,b)` such that on arbitrarily large tori some arbitrarily weak potential with these wave numbers lowers the energy by more than `α(a²+b²) l²` |
| `pairGap_of_dWaveOrder` | `V·[E(N+1)+E(N-1)-2E(N)]` stays bounded above |
| `parity_of_dWaveOrder`, `partners_of_dWaveOrder` | **The parity under the quarter turn alternates.** In an ordered model every ground state on every large torus has two partners (see `noDWaveOrder_of_partners`), with one pair more and one pair less, whose energies add up to at most `2E(N₀) + C/V`. If the ground state is even under the quarter turn, both partners are odd, and vice versa. `quarterTurn`, `latSym_Ham` and `spin_pairSym` give the symmetry operators |
| `pairGap_exact` | the inequality behind the last two rows without crude constants, for the ground states of every sector on every torus: `(E(N-1)-E(N))·32V²P + (E(N+1)-E(N))·‖Qᵀψ‖² ≤ ⟨[Qᵀ,[H,Q]]⟩`. The right side and `‖Qᵀψ‖² - 32V²P = -⟨[Qᵀ,Q]⟩` are sums of short-range correlations, so this can be evaluated with numerical data on finite lattices |
| `compressible_of_dWaveOrder` | compressibility bounded away from zero: for some `κ, ε > 0` no parabola of curvature `1/κ` supports the ground energies up to `ε V` on arbitrarily large tori |
| `ssb_of_dWaveOrder` | order implies symmetry breaking: there is a fixed `ζ > 0` such that for every uniform pair field `η > 0`, on arbitrarily large tori, some density-7/8 mixture of ground states in the field (at a suitable chemical potential) has pair amplitude above `ζ` per site |
| `ssb_all_of_dWaveOrder`, `noOrder_or_ssb` | the same on **all** large tori: for every `U` either there is no order, or there is `ζ > 0` such that in every pair field `η > 0`, on every sufficiently large torus, the amplitude bound `ζ` fails |
| `br_K_D`, `br_Ham_K`, `eta_bound` | `[K,D] = Q` for the eta-pairing operator `K` and the staggered d-wave current `D`; `[H,K] = -U K`; hence `‖Qψ‖² ≤ (V-2N+2)‖Dψ‖²` whenever `Kψ = 0` |
| `pseudospin_rotation`, `rotGround_iff`, `dWaveOrder_iff_current`, `noDWaveOrder_iff_current` | **Both targets restated at half filling, exactly.** An orthogonal operator `R` (a pseudospin rotation by a right angle) commutes with `H - (U/2)N`. It turns the hole doping into the uniform eta polarization `K + Kᵀ = V/8`, and turns the staggered d-wave current `D` into `(Q - Qᵀ)/2`. So the two targets say exactly that the lowest-energy unit vectors of `H - (U/2)N` with `K + Kᵀ = V/8` and `N↑ = N↓` have staggered-current density `‖Dφ‖²/(16V²)` bounded away from 0, respectively tending to 0. The two densities differ by at most `2/V`. This is a reformulation, not progress on the value |

## 4. What energy arguments cannot do, any U [Lean]

| Name | Content |
| --- | --- |
| `twist_barrier` | next to every ground state there is a normalized state of the same sector with at most a constant (volume-independent) extra total energy and `P ≤ ε`. So an energy estimate with O(1) total error cannot prove order |
| `mixture_barrier` | for every small ε there is a state with energy within `C ε V` of the ground energy and `P ≥ c ε`, with `c, C > 0`. So an energy-density estimate with a finite error cannot prove absence of order |
| `precision_barrier` | **finite precision is not enough:** for every ground state and every `0 ≤ θ ≤ 1/4` there is a normalized state of the same sector whose expectation values of *all* observables `A` agree with those of the ground state up to `4θ‖A‖`, whose energy per site is higher by at most `C θ²`, and whose pair density is at least `c θ²`. So an argument that uses expectation values only up to a fixed relative precision leaves a positive ceiling |
| `certificate_barrier`, `certificate_slack`, `certificate_pos` | **The method behind the ceiling 0.0243 cannot reach 0 with a finite certificate.** On every torus there is a bounded chemical potential `μ` at which ground vectors of `H - μN` average to the density 7/8; the method has to cover this `μ`. Take any certificate for it: value `z` (bound on the pair amplitude), trial energy `e` with weight `κ ≥ 0`, multiplier `ν` for the density, equation of motion of an operator `X`, double commutators of any operators `O_j` with weights `≥ 0`, and any nonnegative remainder. Then `z ≥ κ·(error of the trial energy)`. So `z > 0` if `κ > 0`, as in section 1, and the trial energy is not the exact ground energy of `H - μN` |
| `finite_range_certificate_pos` | the case `κ = 0` at the same `μ`: `z > 0` also holds if `X` is a sum of products of range at most `R`, the torus has side at least `2R+3`, and either `ν = 0` or the `O_j` conserve the particle number. (Not covered: `κ = 0` with both a density multiplier and double commutators of pair operators.) |
| `certificate_zero` | if the value is 0, the trial energy is exact or has weight 0, and the certificate operator annihilates every ground vector with the right particle number |
| `noOrder_penalized`, `pairDensity_penalized` | the target is a borderline case: the minimizers of `H + κ_m · (pair density)` have **no** order whenever `κ_m → ∞`, however slowly; for fixed `κ > 0` they satisfy `P ≤ ε + C(ε)/κ` for large tori |
| `chi_pair` | the condensate of d-wave dimers used there has `P` of order one |
| `dwave_model_uniform`, `dwave_model`, `not_noOrder_Hdw` | **Symmetry, finite range and filling do not decide the question.** An explicit lattice model of electrons (`Hdw`, a sum over sites of terms of range 2) whose ground states at doping 1/8 **all** have `P ≥ 1/1000`, on every torus of side at least 8. Its ground energy is exactly 0 and one ground state is the d-wave pair condensate `(Qᵀ)^n |0⟩` (`Psi`, `Hdw_Psi`). The `NoDWaveOrder`-type statement for this model is false |
| `br_Nop_Hdw`, `br_Smin_Hdw`, `latSym_trans`, `latSym_rot`, `latSym_ref`, `latSym_Hdw` | `Hdw` conserves both particle numbers, commutes with the spin lowering operator, and is invariant under translations, the quarter turn and the reflection of the lattice. I have not shown the pseudospin symmetry for `Hdw`; the next model has it |
| `Dom.domino_model`, `Dom.domino_order_of_ground`, `Dom.not_noOrder_Hdom` | **The same with all symmetries of the Hubbard model, including pseudospin.** A second explicit model (`Dom.Hdom`): real symmetric, finite range (`Dom.domino_range`), both particle numbers conserved, commuting with the generators of spin and of pseudospin rotations (`Dom.domino_symmetries`), invariant under all translations, rotations and reflections (`Dom.domino_lattice`). On every torus of side at least 8 it has a ground state at doping 1/8, and **every** ground state at doping 1/8 has `P ≥ 1/4194304`. Free electrons have the same properties and no order (`noDWaveOrder_zero`). So a proof of either target must use the form of the interaction or the value of `U`, not only locality, filling and symmetry. `Hdom` is not close to the Hubbard model, and its terms act on up to five sites at once |
| `Kc.weak_perturbation`, `Kc.order_unstable`, `Kc.kac_bound` | **Uniform order is not stable.** For every `U`, `δ > 0` and `ε > 0` there is a range `r` such that on all large tori there are local terms of norm at most `δ` and range `r`, whose sum has all symmetries of the Hubbard model (both particle numbers, spin, pseudospin, lattice), and **every** ground state of the Hubbard model plus these terms, at every filling, has `P ≤ ε`. The same holds for all states whose energy per site is within a fixed `γ > 0` of the minimum. Explicit bound: `P ≤ (1+512δ')π²/(256δ'j²) + 64j/r` for all `1 ≤ j ≤ m+1` and `1 ≤ r ≤ L`, for the ground states with the added term `δ'·Kac m r`. The added term is a repulsion between pairs smeared over boxes of side `r`; a slowly turning phase of the pairs avoids it at bounded cost. So a proof of `DWaveOrder 8` with an explicit constant cannot rest only on properties that survive all small symmetric finite-range changes of the model. The range grows as `δ` or `ε` becomes small, so nothing is said about changes of a fixed range, and nothing about which target is true at `U = 8`. As in the task, `P` only counts pairs with total momentum zero: the pairs of the changed model may still condense at a small nonzero momentum. Paper proof: `proofs.md`, section 18 |
| `Kc.no_stable_order`, `Kc.domino_unstable` | **The same for every local model.** Fix a radius and a norm bound for the local terms. One and the same choice of weak terms `Φ` (norm at most `δ`, all symmetries of the Hubbard model) works for all models with such local terms that conserve the electron number: in each of them the additional terms push `P` below `ε` for all states of nearly minimal energy per site. In particular the order of the domino model, `P ≥ 1/4194304` in every ground state, is destroyed by arbitrarily weak terms (`Kc.domino_unstable`) |
| `Kc.hubbard_wall_no_order`, `Kc.wall_no_order`, `Kc.local_wall_no_order` | **The pure model is the end point of a half-line of models without uniform d-wave order.** There is one fixed interaction `W` (`Kc.Wall`): a repulsion between pairs, a sum over `k` of local terms of range `Kc.wr k` with norm at most `1/2^(k+1)` (`Kc.wz_norm`, `Kc.wz_range`), with all symmetries of the Hubbard model (`Kc.wall_symmetries`, `Kc.wall_lattice`). For **every** `δ > 0` the ground states of `H + δW` have `P → 0`, uniformly in `U` and in the filling. The same `W` works for every local model that conserves the electron number, and for all states of nearly minimal energy per site. So the statement of `NoDWaveOrder` is a theorem for models as close to the Hubbard model at `U = 8` as one likes. The ranges are very long (already the first one is at least 2560 lattice spacings with the constants of the proof), so `W` is a tool for this statement and not a realistic term. Only uniform order (total momentum zero) is excluded. This does not carry over to the end point `δ = 0`, the model of the task |
| `Kc.robust_iff_stable` | **When the absence of order is stable.** `RobustNoOrder U` (section 5) holds if and only if for every `ε > 0` there is a `δ > 0` such that the ground states of *every* Hamiltonian within norm `δ` per site of the Hubbard model have `P ≤ ε` on large tori. So absence of order can be stable under all small changes, while presence of uniform order never is. (The changes that destroy it here have a long range. For changes of a fixed range nothing is shown.) |

How the solvable model works: with `b_{zσ} = ∑_e η_e c†_{z+e,σ}` (`bq`, `η_e` = d-wave signs) let `t⃗_x = ∑_{στ} b_{xσ} σ⃗_{στ} c_{xτ}` and `H_dw = ∑ₓ |t⃗_x|²`. The condensate is annihilated by every `t⃗_x`, because
`c_{z↑}(Qᵀ)^{n+1}|0⟩ = -2(n+1) b_{z↓}(Qᵀ)^n|0⟩` and `b_{z↓}² = 0`. For an arbitrary ground state the constraints at single sites generate constraints for all pairs of sites (`Ap_all`), and these give
`‖Qψ‖² ≥ 4N ∑_w ‖b_{w↓}ψ‖²` (`order_of_constraint`). The sum is at least `(3/100) V`, because at most 7/16 of the orbitals are filled (`holes_bound`).

How the second model works (`proofs.md`, section 17): its energy at doping 1/8 is at least `V/8`, with equality only for states without double occupancy in which every hole has exactly one hole as neighbour (a domino), dominoes repeat with the periods 4 (along) and 2 (across), and a domino can change places with a singlet bond of the same pattern with amplitude one. In such a state the relation between two bonds of a pattern is transitive (`Dom.Rel.trans`), so all bonds of the pattern exchange holes and singlets coherently (`Dom.Zero.rel'`). That is a pair condensate, and all its bonds point in the same direction, so they enter `Q` with the same sign (`Dom.Zero.order`). For the same reason these states also have extended s-wave order (all signs `+`) **[paper]**: the model shows that order in the sense of the task is possible, not that the d-wave channel is preferred. Written with `(n_x-1)²` instead of the hole projector, and with the three components of the pair operator (`A`, staggered current, `A†`), the same terms commute with the pseudospin generators (`Dom.gen_K`).

## 5. The pure model inside a one-parameter family, any U [Lean]

Add `-λ V P` to the energy, i.e. a uniform d-wave pair attraction of infinite range and strength `λ` (repulsion for `λ < 0`).

| Name | Content |
| --- | --- |
| `attr_mono` | the pair density of the minimizers increases with `λ` (all minimizers, every torus) |
| `noOrderAt_neg` | for **every** `λ < 0`, however small, there is no order |
| `orderAt_large` | for all large `λ` there is order |
| `noOrderAt_zero`, `orderAt_zero` | at `λ = 0` these are exactly the two target statements |
| `robust_iff`, `robust_iff_energy` | "No state of nearly minimal energy density is ordered" (`RobustNoOrder U`) holds if and only if the pair density of the minimizers tends to 0 as `λ → 0+`, and if and only if the ground-energy density has slope 0 in `λ` at `0+`. This is a statement about energy densities only |
| `noDWaveOrder_of_robust`, `robust_of_response` | `RobustNoOrder U` implies `NoDWaveOrder U`, and follows from a sublinear response to a uniform pair field |
| `noDWaveOrder_iff_slope`, `dWaveOrder_iff_slope` | **Both targets are statements about ground energies of finite tori.** Let `e_m(λ)` be the minimal energy per site with the attraction `λ`. `NoDWaveOrder U` holds if and only if for every `ε > 0`, on every large torus, some `λ > 0` gives `e_m(0) - e_m(λ) ≤ ελ`. `DWaveOrder U` holds if and only if for some `c > 0`, on every large torus, some `λ > 0` gives `e_m(-λ) - e_m(0) ≥ cλ`. The `λ` may depend on the torus. `RobustNoOrder U` is the same statement with `λ` chosen before the torus. So the difference between `NoDWaveOrder` and `RobustNoOrder` is the order of two limits |
| `dWaveOrder_of_shift` | a sufficient condition for order: adding `κ P` with one fixed `κ > 0` to the *total* energy raises the ground energy by at least a fixed amount on all large tori. By `twist_barrier` this amount is bounded independently of the volume |
| `strong_dichotomy`, `strong_dichotomy_excl` | **For every U exactly one of two things happens:** `RobustNoOrder U` (hence `NoDWaveOrder U`), or there is a fixed `p > 0` such that every attraction `λ > 0`, however weak, gives `P ≥ p` for all minimizers on **all** large tori |
| `robust_iff_perturbed` | `RobustNoOrder U` holds if and only if for **every** sequence `λ_m → 0` (`λ_m` depends on the torus) the minimizers of `H - λ_m V P` have `P → 0`. So it means absence of order that survives all perturbations of this kind that vanish per site |
| `borderline` | if `RobustNoOrder U` fails, there are positive `λ_m → 0` such that the minimizers of `H - λ_m V P` have `P ≥ p > 0` on all large tori, while those of `H + λ_m V P` have `P → 0`. All three models have the same energy density in the limit. So in this case no knowledge of energy densities can decide the target |
| `neither_of_not_robust` | in the same case there are also `λ_m → 0` (attraction on some tori, repulsion on the others) for which the minimizers satisfy **neither** of the two target statements. So the two targets are not a dichotomy even among models with the same energy density as the pure one |
| `orderAt_pos_of_not_noDWaveOrder` | if `NoDWaveOrder U` fails, then the model with any attraction `λ > 0` is ordered |
| `phase_function`, `density_tendsto` | **A limiting curve exists.** For every U there is a non-decreasing function `p(λ)`, zero for `λ < 0` and with at most countably many jumps, such that at each point of continuity the pair densities of all minimizers converge to `p(λ)` as the torus grows |
| `robust_iff_continuousAt` | `RobustNoOrder U` holds if and only if `p` is continuous at `λ = 0` |
| `pinf_zero_eq` | **The jump is the symmetry breaking.** `p(0) = a²/32`, where `a = amp U` is the infimum over `η > 0` of `(e(0) - e(η))/(2η)` and `e(η)` is the limiting energy per site in the uniform pair field `η`. So an infinitesimal attraction and an infinitesimal pair field detect the same order |
| `robust_tfae` | these four statements are equivalent for every U: `RobustNoOrder U`; `p` is continuous at 0; `amp U = 0`; the pair amplitude of ground states in weak pair fields becomes arbitrarily small on large tori |
| `robust_iff_torusCert`, `torusCert_sound`, `torusCert_complete` | **`RobustNoOrder U` is equivalent to a list of energy bounds on single tori, measured against the energy of the infinite system.** It holds if and only if for every `ζ > 0` there is one torus and one pair field in which a lower energy bound, with an explicit boundary term, comes within `2ηζ` per site of the infinite-volume energy. The method loses nothing: such bounds prove `amp U ≤ ζ` for every `ζ > amp U` and for no smaller `ζ`. If `amp U = 0`, every ceiling `ζ²/32 > 0` has its own certificate |
| `amp_usc`, `isClosed_robustOrder` | `amp U` is upper semicontinuous in `U`, and `{U : a ≤ amp U}` is closed for every `a`. A sequence of couplings tending to 8 with amplitudes at least `a` would therefore force `amp 8 ≥ a` |
| `mean_field_formula` | **Exact mean-field formula.** For `λ > 0` the limiting energy per site with the attraction is the minimum over `0 ≤ η ≤ λ/4` of `e(η) + 32 η²/λ`. The attraction model is thus solved by the pure model in a uniform pair field |
| `generic_dichotomy` | in every interval of couplings, either `RobustNoOrder U` holds for a dense set of `U`, or there is a subinterval on which `amp U` stays above a fixed positive value |
| `glue_exists` | the tool behind the dichotomy: two ground vectors in a pair field with too few and too many particles can be glued into one vector of almost minimal energy whose particle number is close to the target with certainty |
| `dichotomy` | earlier version of the dichotomy, on arbitrarily large tori only |

So the target asks for the value of a monotone function of `λ` at `λ = 0`, a point where it may jump. `NoDWaveOrder` can be decided by energy
densities if there is no jump. `DWaveOrder` cannot: it needs total energies up to O(1).

## 6. Positive temperature, any U, any filling [Lean]

| Name | Content |
| --- | --- |
| `no_order_positive_temperature` | **No d-wave order at any temperature `T > 0`.** The pair density of the canonical Gibbs state `e^{-βH}/Z` tends to 0 on large tori for every fixed `β`, uniformly in `U` and in the filling |
| `thermal_rate` | explicit rate for a torus of side `L`: `P_β ≤ (16+64π)/log L + 32π √(β/log L)`. So order at all is only possible when `β` is at least of order `log L` |
| `thermal_uncertainty` | finite-size form: `64 P_β ∑ W_k ≤ 128 + 2048 β/τ + 64π²τ ∑ W_k + (512π/L) ∑ W_k (k₁+k₂)` for every `τ > 0`, every finite set of momenta and weights `0 < W_k ≤ 1` with `W_k (k₁+k₂)² ≤ 2` |
| `exists_eigenbasis`, `bogoliubov` | trace formula `Tr(e^{-βH}A) = ∑ e^{-βE_i} ⟨φ_i, A φ_i⟩` on a sector, and the Bogoliubov inequality in an eigenbasis |

The statement is known in physics (Koma and Tasaki 1992 with a power-law bound, Su and Suzuki 1998); here it is a formal proof for the pair density of this task.
It shows that `T = 0` is the only open case. It says nothing about the ground states themselves: the bound gets worse like `β`.

## 7. Thermodynamic limit, any U [Lean]

| Name | Content |
| --- | --- |
| `block_bound` | a lower bound `-G` per site for the energy in a pair field on a torus of side `M` holds on every torus of side `L`, with error `8(2+4η)/M + O(M/L)` |
| `energyDensity_tendsto` | the ground energy per site at doping 1/8 converges along the tori of side 4, 8, 12, ... |
| `dval_tendsto`, `eat_tendsto` | the energy per site in a uniform pair field, and the minimal energy per site with the attraction of section 5, converge as well |
| `attr_upper`, `attr_lower` | the two halves of the mean-field formula of section 5 on finite tori, up to `ε V` |
| `resp_all_of_often` | a bound on the energy response to a pair field on arbitrarily large tori holds on all large tori |
| `lowTS_all`, `lowT_all` | how far the ground energy can drop when particles are added or removed, in any spin sector: from `N` pairs by at most `4+|U|` per particle, and with the attraction of section 5 from doping 1/8 by at most `4+|U|+5λ` per added particle |

## 8. Tools [Lean]

| Name | Content |
| --- | --- |
| `ceiling_of_response`, `ceiling_of_pairField`, `ceiling_of_amp` | explicit `PairCeiling U B` from an energy bound in a pair field, or from a bound on the pair amplitude of ground states in one small field (tower-of-states argument; `η` is fixed, and in `ceiling_of_response` the chemical potential `|μ| ≤ M` and the energies may depend on m) |
| `approx_convex`, `dual_fock` | on large tori the ground energy has a supporting line at density 7/8 up to `ε V`, with bounded slope; a bounded chemical potential exists with ground vectors of density at most and at least 7/8 |
| `sos_identity`, `sos_pairField` | exact sum-of-squares formula for `H - μN - η(Q+Qᵀ) + G V` |
| `hf_upper`, `slater_energy`, `one_body` | variational principle with density matrices `0 ≤ γ_σ ≤ 1`, any U, any filling |
| `chkF_sound`, `chkR_eq`, `amp_interval`, `amp_intervalF` | verified normal-ordering engine with translation reduction, and the soundness of the integer certificates on an interval of `μ` |
| `trans_rep`, `pair_card` | the translation group as orthogonal operators on the Fock space; from a ground state of definite momentum the density reaches the `D` lowest levels at no more than `D` wave vectors |
| `parseval`, `wave_energy` | Parseval identity on the torus; f-sum bound `16π²(a+b)²` for the total energy of a density wave |

## 9. Related models: other values of U, weakly linked plaquettes, patterned hopping, half filling at large U [Lean]

The results of this section earn no score and are recorded because the task asks for it.

**Other values of U.** `noDWaveOrder_zero : NoDWaveOrder 0` (free fermions) and `weak_ceiling : PairCeiling U (9/4 √U)` for every `U ≥ 0`.
`robust_zero : RobustNoOrder 0`, so the robust notion of section 5 is not void. For every `U ≥ 0` the amplitude satisfies `amp U ^ 4 ≤ 4800 U` (`amp_weak`),
and the jump is at most `(9/4) √U` (`pinf_weak`). These bounds are useless at U = 8.

**Weakly linked plaquettes.** The official file also defines a model `fockHamiltonian m s U` in which the bonds between 2x2 plaquettes have hopping `s` instead of 1, the pair density
`plaquettePairDensity` of the pairs inside the plaquettes, and two propositions at doping 1/4: `PlaquetteOrder U` (for each small `s` there is order on all large tori, with a constant that may depend on `s`)
and `PlaquetteIteratedOrder U` (one constant for all large tori, with links as weak as needed on each torus).
Numerical and perturbative work finds pairs with d-wave symmetry in this model for small `U` only ([Tsai and Kivelson 2006](https://arxiv.org/abs/cond-mat/0601113): pair binding for `U < 4.58`;
[Yao, Tsai and Kivelson 2007](https://arxiv.org/abs/0706.0761): phase diagram).

| Name | Content |
| --- | --- |
| `Mt.not_plaquetteOrder` | **`¬ PlaquetteOrder 8`** |
| `not_plaquetteIteratedOrder` | **`¬ PlaquetteIteratedOrder 8`** |
| `Mt.charge_gap` | **exact charge gap at U = 8**: let `0 ≤ s ≤ 4·10⁻⁶` and let `E` be the ground energy at doping 1/4. On every torus every state with `x` additional electrons has at least the energy `E + (19/20) x + |x|/50`. No error term |
| `Mt.plaquette_no_order` | at U = 8 and for `0 ≤ s ≤ 4·10⁻⁶`, on every torus, every ground state at doping 1/4 has plaquette pair density at most `13560/(m+1)²`. So it vanishes at fixed `s` as the torus grows |
| `plaquettePairDensity_le` | the bound behind `not_plaquetteIteratedOrder`: at U = 8 and doping 1/4, on every torus and for every `s ≥ 0`, every ground state has plaquette pair density at most `8/(m+1)² + 1280 √s` |
| `plaquettePairDensity_eighth` | the same at U = 8 and **doping 1/8**: at most `8/(m+1)² + 1812 √s` |
| `Plq.plaquette_bound` | one plaquette at U = 8 with `n` electrons: `e₃ + (19/20)(n-3) + (n-3)²/25 ≤ h` on all states, where `e₃` is the exact lowest energy of three electrons |
| `Plq.plaquette_bound2` | the same with the two supporting points 3 and 4: `e₃ + (e₄-e₃)(n-3) + (n-3)(n-4)/25 ≤ h`, exact for three and for four electrons |

Mechanism: at U = 8 the lowest energy of a plaquette is strictly convex at 3 and at 4 electrons, so two holes do not bind. For weak links almost all plaquettes then have 3 electrons (doping 1/4), or 3 or 4 electrons (doping 1/8).
A pair hop changes the numbers of two plaquettes by two and leads out of this set. The two plaquette inequalities are checked in the kernel by exact integer arithmetic, block by block (at most 36 states each).

**Exact charge gap for weakly coupled sites.** The bound `1280 √s` does not go to 0 at fixed `s` when the torus grows. The rows with `Mt.` use a different argument, which works on every finite system without error terms.

| Name | Content |
| --- | --- |
| `Mt.Sys.main` | **general theorem** (setting: `Mt.Sys`): sites with commuting on-site energies `h_x ≥ 0`, `h_x ≥ g` if the site is charged, coupled by hops that move one unit of charge, with total hop norm at most `g/312` per site and at most four neighbours. If every neutral state of the whole system has energy at least `l`, then every state has. It is assumed that every site can be put into a neutral state of energy zero by a local operator. A site may have many such states, and the neutral excitations may be gapless |
| `Mt.pattern_no_order_all` | **the statement of the target for patterned hopping**: U = 8, doping 1/8, the pair density `P` of the task. Half of the plaquettes, chosen in any way on each torus, have bonds of strength 1. The bonds inside the other plaquettes have strength `r` and the bonds between plaquettes `s`. For all `0 ≤ r < 1` and `0 ≤ s ≤ (1-r)·4·10⁻⁶` the pair density of all ground states tends to 0. On every torus `P ≤ 225/((1-r)(m+1)²)` (`Mt.pattern_pair_all`). `Mt.stripes_no_order` contains two examples: stripes and a checkerboard. For `r ≤ 4/5` the older version allows `s ≤ 4·10⁻⁶` and gives `P ≤ 212/(m+1)²` (`Mt.pattern_no_order`, `Mt.pattern_pair`) |
| `Mt.pattern_gap_all` | under the same assumptions, on every torus, every state with `x` electrons more than at doping 1/8 has at least the energy `E + z x + (1-r)|x|/50`, where `E` is the ground energy at doping 1/8. The chemical potential `z` lies between 9/10 and 21/20 and depends only on `r`. For `r ≤ 4/5` and `s ≤ 4·10⁻⁶`: `E + (19/20) x + |x|/50` (`Mt.pattern_gap`) |
| `Cn.chain_no_order` | **the same with equal blocks**: U = 8, doping 1/8, the pair density `P` of the task. Every 2x4 block carries an open path of eight sites with hopping 1, along one row and back along the other. The bonds between blocks have strength `0 ≤ s ≤ 4·10⁻⁶`, the other bonds inside the blocks strength 0. The pair density of all ground states tends to 0, and on every torus `P ≤ 57/(m+1)²` (`Cn.chain_pair`) |
| `Cn.chain_gap` | for the same model, on every torus, every state with `x` electrons more than at doping 1/8 has at least the energy `E + (31/25) x + (2/25)|x|` |
| `Cn.path_no_order` | **the same with all bonds of the lattice switched on**: hopping 1 on the paths, `0 ≤ r ≤ 1/256000` on the other bonds inside the blocks, `0 ≤ s ≤ 1/256000` on the bonds between blocks. On every torus `P ≤ 57/(m+1)²` (`Cn.path_pair`), and a state with `x` additional electrons has at least the energy `E + (31/25) x + (159/2000)|x|` (`Cn.path_gap`) |
| `Cn.path_no_order2` | **stronger bonds inside the blocks**: hopping 1 on the paths, any strength `0 ≤ r ≤ 1/25` on the other bonds inside the blocks, `0 ≤ s ≤ 1/600000` on the bonds between blocks. On every torus `P ≤ 124/(m+1)²` (`Cn.path_pair2`), and a state with `x` additional electrons has at least the energy `E + (127/100) x + (7/200)|x|` (`Cn.path_gap2`) |
| `Cn.block_criterion` | **criterion from one block**: take one open 2x4 block at U = 8 with hopping 1 on the path and any strength `0 ≤ r ≤ 1` on its other three bonds. Assume that seven electrons are a corner of its energy (`Cn.GData`), that is `e + μ₀(n-7) + κ|n-7| ≤ h` with `0 < κ ≤ 1` and `μ₀ ≥ 0`. Then the tiling by such blocks with links `0 ≤ s ≤ κ/39936` has no d-wave order at doping 1/8. The assumption is a statement about one matrix of size 65536. For `r = 1`, equal bonds inside the blocks, I have only numerical evidence for it (section 10) |
| `Cn.family_no_order` | the case `r = s` of `Cn.path_no_order`, with the target as the other end of the same family: hopping 1 on the paths and `s` on all other bonds. For `0 ≤ s ≤ 1/256000` the pair density of all ground states at U = 8 and doping 1/8 tends to 0. For `s = 1` the same statement is equivalent to `NoDWaveOrder 8`. The theorem does not decide the case `s = 1` |
| `Cn.exists_cdata` | the open chain of eight sites at U = 8: `e + (31/25)(n-7) + (4/25)|n-7| ≤ h` on all states with `n` electrons, where `e` is the exact lowest energy of seven electrons. The lower bounds come from a table of 65536 positive integers, checked in the kernel (`Cn.allC_ok`) |
| `Cn.exists_rdata` | the same chain with any additional hopping of strength at most `1/256000` between its sites: the bound holds with `159/1000` instead of `4/25` |
| `Cn.exists_rdata2` | the same chain with additional hopping of any strength up to `1/25` on the bonds that occur inside a block: `e + (127/100)(n-7) + (7/100)|n-7| ≤ h`. The proof drops the signs of these hops and uses a second table of 65536 positive integers (`Cn.allM_ok`) |
| `Zn.block_no_order` **[Lean, dev only]** | **a tiling in which every block keeps all of its bonds**: the lattice is cut into Z-shaped blocks of eight sites, four in one row and four in the next, shifted by three columns. On tori of side at least 8 such a block has exactly seven bonds, and they form a path (`Zn.bond_inner`). All bonds inside the blocks have hopping 1, and all bonds between blocks have hopping `s`. So this is the model of the official file with blocks of eight sites instead of plaquettes. For `0 ≤ s ≤ 4·10⁻⁶` the pair density `P` of all ground states at U = 8 and doping 1/8 tends to 0. For `s = 1` the same statement is `NoDWaveOrder U` (`Zn.zNoOrder_uniform`), and this case stays open. The files are `dev/Zt1.lean`, `dev/Zt2.lean` and `dev/Zt3.lean`. They were finished too late for an official check |
| `Mt.patNoOrder_uniform`, `Cn.chNoOrder_uniform` | for `r = s = 1` the lattice is uniform, and the same statement is `NoDWaveOrder U`. So the target is one corner of each family of models. For plaquettes the theorem covers every `r < 1`, but in `s` only a thin strip at `s = 0`, whose width goes to 0 as `r → 1`. For paths (with `r` for the other bonds inside the blocks) it covers only the small square `0 ≤ r, s ≤ 1/256000` and the strip `r ≤ 1/25`, `s ≤ 1/600000` |
| `Mt.mott_gap` | **the uniform Hubbard model at half filling and `U ≥ 10⁴`**: on every torus, every state with `x` electrons more than sites has at least the energy `e + (U/2) x + (U/4) |x|`, where `e` is the ground energy at half filling |
| `Mt.mott_no_order` | under the same assumptions the pair density `P` of all ground states at half filling tends to 0 as the torus grows |

Definitions of these models in Lean: `Mt.patAmp`, `Mt.patHam`, `Mt.PatNoOrder` for the plaquettes, `Cn.chAmp`, `Cn.chHam`, `Cn.ChNoOrder` for the paths. `Mt.IsGrd` says that a vector is a ground state for such a Hamiltonian.

Why the pattern fixes the charge: with bonds of strength 1 the fourth electron of a plaquette costs more energy than with bonds of strength `r < 1`. So for every `r < 1` there is a chemical potential at which a plaquette with bonds of strength 1 prefers three electrons and a plaquette with bonds of strength `r` prefers four (`Mt.near_data_all`; for `r ≤ 4/5` it can be 19/20, `Mt.strong_data` and `Mt.weak_data`). Half of each gives the filling 7/8. For the paths no difference between blocks is needed: seven electrons on eight sites are the cheapest number at a suitable chemical potential, because two holes on the same open chain repel each other (`E(6) + E(8) - 2E(7) = 0.360` [numerics], `Cn.exists_cdata`). In both cases the blocks are put in by hand. In the uniform model a charge pattern could only form by itself, and nothing in the argument shows that. The theorem also does not mean that hopping patterns exclude superconductivity in general: [Arrigoni, Fradkin and Kivelson 2004](https://arxiv.org/abs/cond-mat/0309572) (abstract only) find it, with asymptotic methods, in a striped Hubbard model of weakly coupled two-leg ladders. Their strong units are infinitely long ladders. Here every unit is a single plaquette with a fixed cost for each change of its charge.

Mechanism of the gap theorem: cut the imaginary time into windows. In a window a site is bad if it is touched by a hop or charged, and a bad site has a price: a charged site costs a factor `e⁻⁵` in every window, and a hop costs a small factor for the two sites that it connects. A charge has to be carried through all of the time by a connected chain of bad blocks. Exploring only this chain, step by step, gives a bound that does not depend on the size of the system. The rest of space is not expanded, so its gapless neutral excitations do no harm. Paper version: `proofs.md`, section 19.

Limits: the bounds `s ≤ 4·10⁻⁶` and `U ≥ 10⁴` are far from the values where one expects the statements to hold, and the bounds with `√s` say little unless `s` is below about `10⁻⁶`. The results on the weak-link model of the official file concern pairs inside plaquettes, not pairs across the links. The results on patterned hopping concern the pair density `P` of the task, which counts all pairs. The gap theorem needs cells with a fixed cost for every deviation from the given filling, coupled by hops that are much weaker than this cost. The uniform lattice at U = 8 and doping 1/8 has no such decomposition, so nothing here applies to the target. On a cluster of two plaquettes the gap closes at some `s` between 0.1 and 0.5, and at larger `s` two holes bind (section 10, [numerics]). So the results near `s = 0` are not evidence for either target.

## 10. Numerics [numerics]

Values of `B` at `μ = 1.25` from semidefinite programs with the conditions of section 1 (trial energy of the certificate):

| Operator set | 100 | 132 | 180 | 256 | 336 | 360 |
| --- | --- | --- | --- | --- | --- | --- |
| `B` | .0286 | .0268 | .0257 | .0252 | .0247 | .0245 |

Over the whole interval `μ ∈ [1,3]` the 180-operator set gives .0266 and the 360-operator set .0253. The trial energy matters more: replacing the
trial energy -0.60 by -0.68, -0.72, -0.76 per site at 132 operators lowers `B` from .0275 to .0248, .0228, .0204. The numerical ground energy
is -0.767 ± 0.004 ([Zheng et al. 2017](https://arxiv.org/abs/1701.00054)). Other extra conditions (even Gram blocks, single commutators, five-letter operators) gain 1-5% each. Projected (four-letter) currents in the
double-commutator blocks lower `B` from .02454 to .02442 with 360 operators and not at all with 180. Spin-3/2 operator blocks gain less than 0.1%.
The interval [1,2] alone gives .02624 with 180 operators.
A fit of the table in the number `n` of operators, `B ≈ .0233 + .43/n`, suggests that larger operator sets alone would stop near .023.
All values in this section up to here were computed with the half-filled trial energy -0.448. With the certified value -0.5058 of the circuit state the same integer certificates give .0243.
New certificates with 360 operators, optimized for -0.5065, would give about .0228 (`B` = .0226, .0228, .0222, .0183 at `μ` = 1, 1.25, 1.5, 2). I did not export them, because they would lengthen the check considerably.
On the whole interval `μ ∈ [1,3]`, re-optimized for -0.5058, integer certificates give .0242 with 180 operators and .0237 with 256 (`num/gen2.py`). So larger certificates of this kind improve the ceiling by a few percent only.

Half-filled trial energies per site at U = 8: Hartree-Fock -0.4659, Hartree-Fock with one layer of plaquette gates -0.4959, circuit state with the certified rational gate -0.50589,
best state found with one gate per bond on the Neel state -0.5067. The numerical ground energy at half filling is -0.5247(2) (quantum Monte Carlo value quoted in [arXiv:1705.03222](https://arxiv.org/abs/1705.03222)).

An exact inequality for the spin correlation of a site with its four neighbours is violated by the 100-operator solution and lowers `B` there from .02856 to .02819,
but the 180-operator solution already satisfies it, so it gives no gain. Requiring a full density matrix on a 2x2 plaquette lowers `B` with 132 operators only
from .02681 to .02646 (`num/clus.py`).

Exact diagonalization of the 4x4 torus with 7+7 electrons at U = 8 (`num/ed`): `E = -11.8688`, `P = 0.0157` (a finite lattice, no information about large tori).
The staggered d-wave current of this state has weight `‖Dψ‖²/V = 4.06` with mean excitation energy 6.50 and width 3.73. The component `η` of section 3 carries 2.01 of this weight, about half. On this small lattice it is not a sharp mode: only about 0.8 lies near the energy `E(6) + U - E(7) = 4.94` of one eta pair (60 Lanczos steps, not fully converged).

One 2x2 plaquette at U = 8 (`num/plaq/e4.py`): lowest energies for `n` = 0, ..., 8 electrons: 0, -2, -3.20775, -2.32456, -1.32023, 5.67544, 12.79225, 22, 32. This is strictly convex in `n`.
The lowest level of three electrons is fourfold degenerate (`num/plaq/degeneracy.py`). With hopping `r` inside the plaquette and U = 8, the difference of the lowest energies for four and three electrons grows with `r` and passes 19/20 at `r ≈ 0.90` (`num/plaq/weak_range.py`). So the chemical potential 19/20 of `Mt.pattern_no_order` does not work up to `r = 1`. `Mt.pattern_no_order_all` therefore uses one that depends on `r`.
One 2x4 block with open ends at U = 8 (`num/plaq/cells.py`): `E(6) + E(8) - 2E(7) = +0.037`. So seven electrons, doping 1/8, are a corner of its energy curve. If a certificate confirms this, then a tiling by such blocks with very weak links has no d-wave order at doping 1/8 either (`Cn.block_criterion`). I did not certify it, because the gap is small and the sectors have dimensions up to 4900.
An open path of eight sites is much easier (`num/chain/spec.py`): `E(6) = -4.90660`, `E(7) = -3.84373`, `E(8) = -2.42083`, so `E(6) + E(8) - 2E(7) = 0.360`, and in one dimension the hopping has no sign problem. `Cn.exists_cdata` proves the bounds with a table from `num/chain/mkdata.py`.
If the other three bonds of the block get the strength `r`, then `E(6) + E(8) - 2E(7)` falls from 0.360 at `r = 0` to 0.115 at `r = 0.5` and to 0.037 at `r = 1`, but it stays positive at all eleven values that I computed (`num/chain/block.py`). With all numbers of electrons included, seven electrons are a corner at `r = 0, 1/4, 1/2, 3/4, 1`, with `κ = 0.180, 0.113, 0.057, 0.025, 0.018` in the notation of `Cn.block_criterion` (`num/chain/corner.py`). So inside one block nothing seems to stop the family before `s = 1`. The obstacle is the bonds between the blocks. (`Cn.path_no_order2` proves this only up to `r = 1/25`. Its proof drops the signs of the additional hops, and by the numbers from `num/chain/signfree.py` this method ends near `r = 0.07`.)
One strong and one weaker plaquette (`r = 4/5`), joined by links of strength `s`, 8 sites (`num/plaq/two_cells.py`): the charge gap `E(6) + E(8) - 2E(7)` does not stay open on the way from `s = 0` to `s = 1`. Negative values mean that two holes bind:

| `s` | 0 | 0.1 | 0.2 | 0.4 | 0.6 | 0.8 | 1 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| open ends | .111 | .069 | .037 | .006 | -.013 | -.006 | .094 |
| periodic | .111 | .029 | -.024 | -.111 | -.099 | -.030 | .027 |

So on this tiny cluster the regime of `Mt.pattern_gap` ends at some `s` between 0.1 and 0.5, and the result near `s = 0` is no evidence for either target.

Second-order perturbation theory in the links for `U < 4.58` at doping 1/4 (`num/plaq/eff.py`): ratio of repulsion to pair hopping (1 = isotropic Heisenberg point)

| `U` | 0.5 | 1 | 1.5 | 2 | 2.5 | 3 | 3.5 | 4 | 4.4 | 4.5 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `V/(2J)` | .989 | .986 | .988 | .993 | .999 | 1.003 | 1.006 | 1.005 | 1.002 | 1.001 |

## 11. Open gaps

* **Main gap.** No argument here excludes, or produces, a small nonzero `P` at U = 8. A finite certificate of the kind in
  section 1 leaves a positive ceiling unless its trial energy is exact (`certificate_pos`). `mixture_barrier` and `precision_barrier` prove the same for energy densities and for expectation values
  that are known with a fixed error.
* **Resolution needed.** According to the numerical work quoted in the task, a d-wave state lies only 0.001 to 0.003 per site above the stripe state. An argument from energies has to resolve this difference.
  The certified bracket for the ground energy has width 0.46 per site, and the best lower bound here is about 0.17 below the numerical value. So the available rigorous energy bounds are too coarse by a factor of about 100.
* `NoDWaveOrder 8` would follow from any condition in section 2. In the stripe picture supported by numerical work the
  natural ones are `noDWaveOrder_of_kink` (stripes locked at doping 1/8), `noDWaveOrder_of_localizedCharge` (insulating stripes of any
  period have charge that can be localized by a local dressing), `noDWaveOrder_of_insulatingStripes` (filled stripes: no static charge response *along* the stripes)
  and `noDWaveOrder_of_transverse` (the charge only needs to be localized *across* the stripes).
  **[conjecture]** only; proving any of them for the exact ground states at U = 8 is missing.
* On tori with `L ≡ 4 mod 8` filled stripes of period 8 do not fit, so some defect must remain. The criteria tolerate this **[paper]**: a fixed number
  of gapless one-dimensional defects adds `O(L|q|)` to the total charge fluctuation, which at `q = 2πk/L` is `O(|k|)`, and adds only `O(L)` to the energies.
* `DWaveOrder 8` would need a lower bound on `P` for *every* ground state. By `twist_barrier` it must use more than the
  energy. No candidate argument survived.

## 12. Approaches that failed

* **Cluster (Anderson) bounds** [numerics]: mean-field ceilings from 2x2 and 2x3 clusters are weaker than the trivial 0.081.
* **Energy bounds alone** [Lean]: excluded as a complete method by `twist_barrier` and `mixture_barrier`.
* **Pseudospin symmetry** [paper]: it gives identities, finite bounds (`eta_bound`) and an exact restatement of the targets as staggered-current order at half filling (`dWaveOrder_iff_current`),
  but no argument that `P → 0`. In the rotated picture spin-reflection positivity would allow the current field, but the constraint `K + Kᵀ = V/8` breaks it.
* **Reflection positivity / Lieb's theorem** [paper]: at doping 1/8 the attractive representation has unequal spin numbers, so
  spin-reflection positivity only gives energy comparisons with half filling. This is enough to exclude eta-pairing (section 1). For the d-wave
  operator the same inequality bounds the order by an eta-type order with form factor `|cos kx - cos ky|` in half-filled partner states that are not ground states,
  and nothing excludes that.
* **Uncertainty relation without extra input** [paper]: in a compressible state `S(q)` is of order `|q|`, and then the momentum sum
  converges in two dimensions. So the relation needs an input on the charge: localization, at least across stripes or in a sector of directions (section 2).
* **Infrared bounds for order** [paper]: the known proofs use reflection positivity for the ordering field, which I do not have away from half filling.
* **A finite certificate with the value 0** [Lean]: excluded by `certificate_slack` and `certificate_pos` whenever the trial energy enters and comes from a state that is not itself a
  ground state of `H - μN`. With the exact ground energy, `certificate_zero` says that the certificate operator would annihilate the ground state exactly. This happens for special
  (frustration-free) models. I see no such relation for the Hubbard model, but I have no proof that there is none. So a proof of `NoDWaveOrder 8` along these lines needs either such an
  exact relation or a sequence of certificates with values tending to 0.
* **Finite local certificates for "localized charge"** [paper]: a dilute gas of mobile pairs on an insulating background changes every
  local expectation value by an arbitrarily small amount and could still condense. So local expectation values of finite precision cannot establish the hypothesis of
  `noDWaveOrder_of_localizedCharge` (compare `precision_barrier` in section 4).
* **Kink from certified energy densities** [paper]: `ceiling_of_kink` turns certified energy bounds into ceilings, but with errors of 0.1-0.2 per site and the
  best constants the result is no better than section 1, even for the numerically known energies.
* **Completeness of certificates** [paper]: ground states are characterised by `ω(X*[A,X]) ≥ 0` for all local `X`, so by compactness every ceiling above the
  largest symmetry-broken amplitude has a finite certificate. This would give `PairCeiling 8 ε` for each `ε` separately if there is no order, but not one proof for all `ε`.
* **Exact solution through local conservation laws** [literature, abstract read only]: Futami ([arXiv:2507.20106](https://arxiv.org/abs/2507.20106)) proves that the Hubbard model on the
  hypercubic lattice in two or more dimensions has no nontrivial local conserved quantities. So a solution of the kind known in one dimension is not available.
* **Defect constraints in the certificates** [paper]: the "defect bootstrap" ([arXiv:2511.20860](https://arxiv.org/abs/2511.20860), abstract read only) sharpens such certificates in phases with broken symmetry,
  but assumes that symmetry defects never lower the ground energy. For lattice electrons this diamagnetic property fails in general: at half filling a flux π per plaquette lowers the energy (Lieb 1994).
* **Larger operator sets** [numerics]: forward selection beyond 180 operators gains about 0.0001 per 16 operators.
* **Charge gap or kink from a finite computation** [paper]: the known finite-size criteria for gaps need a frustration-free Hamiltonian, or a gap above all states. Here the spin excitations
  are expected to be gapless. A kink at the filling 7/8 needs the exact energy density at 7/8: an error `δ` in it leaves all fillings closer than about `δ/slope` undecided.
* **Easier test cases**: for the uniform lattice at doping 1/8 I could not decide any `U ≠ 0` [paper]. With patterned hopping the case U = 8, doping 1/8 is decided for very weak links (section 9). For `U < 0` spin-reflection positivity bounds the d-wave order only by an s-type order, which is expected to be present there. At half filling the absence of order follows from a charge gap. I can prove such a gap for `U ≥ 10⁴` (`Mt.mott_gap` [Lean], section 9),
  but not for moderate `U`. The proof does not carry over to doping 1/8, because there the moving holes cost no fixed energy.
* **Mass imbalance** [paper]: if the spin-down electrons do not hop (Falicov-Kimball model), their positions are conserved. Then there are ground states with fixed positions, and these have `P ≤ 2/V`. So the analogue of
  `DWaveOrder` is false there. The analogue of `NoDWaveOrder` would also have to cover superpositions of degenerate configurations. The Hubbard model is the opposite end of this family (equal hopping), and I
  know of no argument that carries either result over.
* **Why sharper numerics do not help** [paper]: the numerical work quoted in the task has a d-wave state with `P ≈ 0.0015` only 0.001 to 0.003 per site above the lowest state. A proof through a trial energy must
  therefore know the energy density to that accuracy before the ceiling can fall below 0.0015. The certified bracket in section 1 is 0.46 wide, and the re-optimized certificates (section 10) improve by a few percent when the number of operators doubles.

* **Order in the weak-link model below the binding threshold** [paper, numerics]: for `U < 4.58` two holes bind on a plaquette, and `PlaquetteIteratedOrder U` would follow from order in the effective model of hard-core bosons,
  a spin-1/2 XXZ magnet on the square lattice at half filling. Its computed anisotropy (section 10) is within 1.5% of the isotropic point for `0.5 ≤ U ≤ 4.5`. The known proofs of order for spin 1/2 on the square lattice need an
  anisotropy `Δ < 0.20` ([Ozeki, Nishimori and Tomita 1989](https://www.jstage.jst.go.jp/article/jpsj1946/58/1/58_1_82/_article/-char/ja), abstract read only), so they do not apply.
* **From weak links to `s = 1`** [paper]: with larger clusters the link energy grows like the boundary `ℓ`, while the curvature of the cluster energy in the particle number falls like `1/ℓ²`. So the argument of section 9 gets worse with the cluster size and gives nothing at `s = 1`. The exact gap theorem (`Mt.Sys.main`) needs links whose total strength per cell is below `1/312` of the cost of a charge, and larger clusters move away from this condition for the same reason.

Numerical values in this file are floating-point evidence unless tagged [Lean].
