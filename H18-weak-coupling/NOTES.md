# Notes: weak-coupling d-wave order at doping 1/8

**Status: the target `Hubbard.WeakCouplingOrder` is NOT proved, and neither is `Hubbard.DWaveOrder U` for any U.**
The submission is valid in mode `convention` (milestone L0, score 0). `Solution.lean` also contains machine-checked partial
results in the namespace `HP`. None of them implies the target.

Labels: **[Lean]** proved in `Solution.lean` (no `sorry`, only `propext`, `Classical.choice`, `Quot.sound`); **[paper]** argued by
hand, not formalized; **[numerics]** floating point, evidence only; **[conjecture]** not proved.

Notation: L = `side m`, V = L^2, N = 7V/16 particles per spin, H_U the task's Hamiltonian, P = `pairDensity`,
eps(k) = -2cos k1 - 2cos k2, d(k) = 2cos k1 - 2cos k2, mu the free Fermi level (-.2376 <= mu <= -.2352, `level_sharp`).

## 0. Summary

Proved in Lean about the task's own Hamiltonian at doping 1/8, for small U > 0 and all L >= L0(U) (section 1):

1. The target is equivalent to a statement about total energies, with a resolution of order 1 for the whole system
   (`dWaveOrder_iff_response`, `response_scale_bounded`). The energy per site cannot decide it (`no_order_of_neg`).
2. Upper bound: for every eps > 0, P <= C U^(8/3 - eps) in every ground state (`pair_density_83`).
3. The ground-state energy to second order in U with error O(U^(8/3 - eps) V) for every eps > 0 (`second_order_83`); a Fermi surface that is sharp up to a width of order U,
   mode by mode (`fermi_surface`), and on average up to any width much larger than U^(4/3 - eps), which is smaller than U (`second_order_83`, `fermi_shell`); no strong
   order at non-zero momentum (`hubbard_waves`).
4. The repulsion attracts d-wave pairs. In a d-wave pair field h >= U^(1/8) (up to logarithms) the gain of energy exceeds the gain of
   free electrons by U^2 (h log(1/h))^2 V times a positive coefficient, and the exact Hamiltonian responds like the reduced model of section 3
   (`reduction_in_field_doping`, `hubbard_series`).
5. For fields U^(4/3 - eps) <= h <= h1 the gain of energy is (n2 +- eps) h^2 log(1/h) V, as for free electrons to leading order (`field_response4`). For every
   field, however small, it is at least (1 - eps) n2 h^2 log(1/(U + h)) V (`pair_susceptibility_sharp`).
6. In *every* state with these particle numbers U times the double occupancy differs from its value in the Fermi sea by at most half the kinetic
   excess plus C U^2 V (`dbl_sided`). With this bound the models below with an added pairing attraction keep their order in the presence of the exact
   on-site interaction as long as U is below the scale of the condensate. Above that the bound says nothing.
7. Consequences of the target, if it holds: states of broken symmetry at bounded energy cost, excitations within K/L of the ground state,
   E(n+1) + E(n-1) - 2E(n) <= K/V. At every positive temperature there is no order (`no_thermal_order`).

Proved in Lean about the task's Hamiltonian with an extra pairing term, H_U - g V P (section 2): for small g the pair density is
exp(-(16 + o(1)) / (n2 g)) as long as U <= exp(-(8 + eps) / (n2 g)) (`assisted_asymptotics`). So there is order for
g >= (8 + eps) / (n2 log(1/U)), for example for g >= 5.5 / log(1/U). At fixed chemical potential instead of fixed particle number, order is proved
even when U exceeds the scale of the condensate by a power, U <= exp(-(6 + eps) / (n2 g)) (`gc_asymptotics3`); the same holds at some fixed particle numbers with density close to 7/8 (`fixed_number_order`). The target is the case g = 0.

Proved in Lean about reduced models (section 3): with the exact second-order pair coupling the pair density is
exp(-(2 + o(1)) / (lambda U^2)), .0053 <= lambda <= .0258 (`sharp_exponent`), and lambda is a response coefficient of the task's Hamiltonian
(`exponent_from_response`). The order and its exponent survive an additional exact Hubbard interaction u sum n_up n_down with
abs(u) <= exp(-(1 + eps) / (lambda U^2)), the scale of the condensate (`reduced_with_hubbard`). The target would need u = U.

**Missing:** any control of the task's Hamiltonian at energies below a power of U (U^(4/3) at best in Lean; U^(3/2) on paper, section 9), down to the expected gap exp(-C/U^2), and of the slow
fluctuations of the phase. In terms of item 5, the target needs a gain linear in h for all h down to order 1/V (`order_linear_gain`). I know no method that gives this.

## 1. The task's Hamiltonian

### 1a. What the target means, and upper bounds

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `ham_eq`, `dwave_eq` | In the real plane-wave (Hartley) basis H_U = sum eps n + U D, and the pair operator is 2 sum d(k) a_{k,up} a_{k,down} | [Lean] |
| `exists_assistedGroundState` | Ground states exist, so the target is not vacuous | [Lean] |
| `dWaveOrder_iff_response` | `DWaveOrder U` holds iff there are c > 0, m0 such that for every m >= m0 some kappa > 0 satisfies E(gs) + c kappa <= E(phi) + kappa P(phi) for all normalized phi | [Lean] |
| `response_scale_bounded` | In that criterion kappa is bounded by a constant depending only on c, not on the volume or on U | [Lean] |
| `pairCeiling_log`, `order_constant_log` | For 0 < U <= 1/2 any constant c(U) admissible in the target satisfies c(U) <= 10^22 U^2 log(1/U) | [Lean] |
| `pair_density_94`, `pairCeiling_94`, `order_constant_94` | A better power. There are C, U0 > 0 such that for 0 < U <= U0, all large L and every ground state at doping 1/8: P <= C U^(9/4) log(1/U). So an admissible constant of the target satisfies c(U) <= C U^(9/4) log(1/U) | [Lean] |
| `pair_density_52`, `order_constant_52` | **Still better.** There are C, U0 > 0 such that for 0 < U <= U0, all large L and every ground state at doping 1/8: P <= C U^(5/2) log(1/U)^3. So an admissible constant of the target satisfies c(U) <= C U^(5/2) log(1/U)^3 | [Lean] |
| `pair_density_83`, `order_constant_83` | **Best power reached.** For every eps > 0 there are C, U0 > 0 such that for 0 < U <= U0, all large L and every ground state at doping 1/8: P <= C U^(8/3 - eps). So an admissible constant of the target satisfies c(U) <= C U^(8/3 - eps) | [Lean] |
| `noDWaveOrder_zero` | There is no order at U = 0 | [Lean] |
| `order_breaks_symmetry` | For every real U: if all ground states at doping 1/8 satisfy P >= c for all large L, then for every a with a^2 < 32 c there are normalized states with <D> >= a V whose energy exceeds the ground-state energy by at most a constant K, and whose particle number per spin lies between N - J and N. K and J do not depend on the volume (D = `dWaveSum`) | [Lean] |
| `order_linear_gain` | **The target needs a gain linear in the pair field.** For every real U: if all ground states at doping 1/8 satisfy P >= c for all large L, then for every a > 0 with a^2 < 32 c there is a constant K such that for all large L, every chemical potential nu and *every* h >= 0 the lowest energy of `fieldH U nu (h d)` (section 1c) is at most E - 2 nu N - a h V + K (1 + abs(nu)). Here E is the ground-state energy at doping 1/8, and K does not depend on h, nu or L | [Lean] |
| `order_uniform`, `broken_symmetry_iff` | For every real U: the target `DWaveOrder U` implies `UniformAssistedOrder U` (order in all ground states of H_U - g V P, with one lower bound c for all g > 0). That property is equivalent to `BrokenSymmetry U`: there are states of indefinite particle number with d-wave pair amplitude at least a V whose energy per site and density are as close as one likes to those of the ground state. The converse (broken symmetry implies the target) is not claimed, see section 6 | [Lean] |
| `thermal_pair_bound`, `thermal_pair_log`, `no_thermal_order` | **No order at positive temperature.** For every coupling, filling and inverse temperature beta the thermal average of P in the canonical ensemble is at most 100 (sqrt(beta / log L) + 1/L), so it tends to 0 (known type of result: Mermin-Wagner, Koma-Tasaki; proof with a finite-dimensional Bogoliubov inequality, `bogoliubov`) | [Lean] |
| `gap_pair_bound`, `gap_pair_log` | If a ground state is separated from the rest of its sector by a gap gamma, then P <= 100 (sqrt(1/(gamma log L)) + 1/L), for every coupling, filling and volume | [Lean] |
| `order_gapless` | The target `DWaveOrder U` implies: above every ground state of a large torus there is an orthogonal state of the same sector with excitation energy at most K / log L | [Lean] |
| `gap_pair_power` | A power law for the same question: with a gap gamma, P <= 62500 (8 + abs(U)) / (gamma r) + 3872 r^2 / V for every integer 1 <= r < L. The best r gives P of order (gamma L)^(-2/3) or smaller | [Lean] for every r, [paper] for the choice of r |
| `order_goldstone` | The target `DWaveOrder U` implies: above every ground state of a large torus there is an orthogonal state of the same sector with excitation energy at most K / L (a necessary condition of Goldstone type; improves `order_gapless`). The kind of statement is known, see arXiv:2201.13135; the proof here is my own | [Lean] |
| `pair_second_difference`, `order_pair_energy` | Let E(n) be the ground-state energy with n particles per spin. For V/4 <= n <= 3V/4: (E(n+1) + E(n-1) - 2E(n)) P <= 10^7 (8 + abs(U)) / V, with P the pair density of any ground state for n. So the target implies E(n+1) + E(n-1) - 2E(n) <= K / V at doping 1/8. The kind of statement is known, see arXiv:2105.10692; the proof here is my own | [Lean] |

### 1b. Second order in U

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `energy_lower`, `ground_state_energy` | For 0 < U <= 1: ground-state energy = free + U (first order) + O(U^2 V), uniformly for L >= 1/U. The kinetic excess over the Fermi sea is at most 2*10^16 U^2 V | [Lean] |
| `second_order_ground_state` | For 0 < U <= 1 and every ground state at doping 1/8, for all large L: energy = 2 sum_F eps + (49/256) U V - U^2 sea2 +- 10^22 U^(9/4) V, where sea2 is the explicit second-order sum. The same for the double occupancy and the kinetic energy | [Lean] |
| `energy_second_order2`, `dbl_second_order2` | **A smaller error.** The same formulas with error 5*10^22 n^2 U^(5/2) V for the energy and 4*10^22 n^2 U^(3/2) V for the double occupancy, for all U <= 1 and all L above an explicit bound. Here n is any integer with 2^n U >= 13, so n^2 is of order log(1/U)^2 | [Lean] |
| `dbl_sided` | **First-order bound in every state.** For every normalized state with 7V/16 particles per spin (not only ground states), 0 < U <= 1 and L >= 1/U, provided the Fermi level of the finite torus lies in [-3.1, -.005] (true for all large L): U times the deviation of the double occupancy from its value in the Fermi sea is, in absolute value, at most half the kinetic excess over the Fermi sea plus 2*10^16 U^2 V | [Lean] |
| `fermi_surface` | **The Fermi surface of the exact ground state is sharp up to a width of order U, mode by mode.** For 0 < U <= 1, every ground state at doping 1/8, all large L and every single real plane-wave mode at energy distance t >= 3*10^10 U from the free Fermi level: the occupation is at most 32 (U/t)^2 outside and at least 1 - 32 (U/t)^2 inside. (The band has width 8, so the range of t is empty unless U < 2*10^-10.) | [Lean] |
| `fermi_shell` | **Below the scale U, on average.** For 0 < U <= 10^-26, every ground state at doping 1/8, all large L and every lam > 0: the sum over all modes k of min(abs(eps(k) - mu), lam) times the deviation of the occupation (both spins) from the free Fermi sea is at most 4*10^24 (U^(5/2) log(1/U)^2 + lam U^2) V | [Lean] |
| `quasi_count` | **Number of electrons and holes in the ground state.** Under the same conditions the total deviation of the occupations from the free Fermi sea is at most 10^25 U^(5/4) log(1/U) V (before: C U V). A shell of width w at the Fermi level contains of order w V modes [paper], so in every shell with w much larger than U^(5/4) log(1/U) most modes are occupied as in the Fermi sea. This is a statement about averages, not about single modes | [Lean] |
| `second_order_83` | **Best exponents of this method.** For every eps > 0 there are C, U0 > 0 such that for 0 < U <= U0, all large L and every ground state at doping 1/8: the total deviation of the occupations from the free Fermi sea is at most C U^(4/3 - eps) V, and energy = 2 sum_F eps(k) + (49/256) U V - U^2 sea2 +- C U^(8/3 - eps) V | [Lean] |
| `hubbard_waves` | **No strong competing order.** For 0 < U <= 1, every ground state at doping 1/8 and all large L: every charge, spin or on-site pair wave of momentum p != 0 has squared amplitude at most 10^28 U^2 (3 + log(1/rho(p))) per volume squared, with rho(p) = 2 - cos p1 - cos p2 | [Lean] |
| `hubbard_modes` | The same with constant 10^24 for moves and pairs of modes with an arbitrary bounded form factor, for example bond and staggered-flux waves in the real plane-wave basis | [Lean] |

### 1c. The Hubbard Hamiltonian in a small d-wave pair field

`fieldH U nu g` = H_U - nu N + sum_k g(k) (a_{k,up} a_{k,down} + h.c.), with g odd under exchange of k1 and k2. This is the task's
interaction without any truncation; only the external field g is added. `far g` is the same field with the spin-down partner
displaced by L/2 in both directions. Both fields give the same quasi-particle energies.

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `field_energy`, `field_energy2` | Ground-state energy of `fieldH` to second order in U, uniform in the volume and in g. The error is O(U^(9/4) V) in the first version and O(U^(5/2) log(1/U)^2 V) in the second | [Lean] |
| `near_far` | E(far g) - E(g) = 2U^2 (pair part of `far g` - pair part of g) + O(U^(9/4) V) | [Lean] |
| `far_int` | The pair part of `far g` is o(V) | [Lean] |
| `vhove_attraction` | For a field of strength h on very small patches at the van Hove points: E(g) + c U^2 h^2 V <= E(far g) for 0 < h <= 1, 0 < U <= c h^8 and all large L | [Lean] |
| `cooper_log`, `cooper_log_doping` | **Cooper logarithm.** For a field of strength h on small patches around the antinodal points of the Fermi line, at the Fermi level of doping 1/8 (and for -1/4 <= mu <= -28/250): there are c, h0 > 0 such that E(g) + c U^2 (h log(1/h))^2 V <= E(far g) for 0 < h <= h0, 0 < U <= c (h log(1/h))^8 and all large L | [Lean] |
| `normal_loss` | The loss of ordinary second-order energy caused by the patch field is o((h log(1/h))^2 V), uniformly for all large L | [Lean] |
| `density_exact` | The density of every ground state of the interacting system without field is known up to a constant times U (at a chemical potential within U of the reference one) | [Lean] |
| `pair_response` | **Direct comparison with zero field.** Let nu = mu + U n(g), with n(g) the density per spin of the reference state in the field. There are c, h0 > 0 such that, for the same nu, E(g) + sum (E_k - abs(xi_k)) + c U^2 (h log(1/h))^2 V <= E(0) for 0 < h <= h0, 0 < U <= c (h log(1/h))^8 and all large L | [Lean] |
| `pair_response_free`, `pair_response_doping` | The same in the form: the energy gained from the field in the interacting system exceeds the gain of the free electrons by at least c U^2 (h log(1/h))^2 V. The second statement is at the Fermi level of doping 1/8 | [Lean] |
| `cooper_log_d`, `cooper_log_d_doping` | The Cooper logarithm for the **pair operator of the task** as the field, g(k) = h (2cos k1 - 2cos k2) on the whole torus. Same form as `cooper_log` | [Lean] |
| `pair_response_d`, `pair_response_d_doping` | The enhanced response for the task's own pair operator: in the exact Hubbard Hamiltonian the source (h/2)(D + D^T), D = `dWaveSum`, lowers the ground-state energy by at least the free-electron amount plus c U^2 (h log(1/h))^2 V, for 0 < h <= h0, 0 < U <= c (h log(1/h))^8 and all large L. The second statement is at the Fermi level of doping 1/8 | [Lean] |
| `pair_amplitude` | The energy gained from the field is at most the expectation of the field term in the ground state, so the bounds above are also lower bounds for the pair amplitude | [Lean] |
| `pair_susceptibility` | **Response of the exact ground states at arbitrarily small field.** Let 0 < U <= 10^-29, L >= L0(U), psi a ground state at doping 1/8 with energy E, abs(nu - mu) <= U. For *every* field 0 < h <= 10^-29 there is a normalized state whose energy in `fieldH U nu (h d)` is at most E - 2 nu N - 10^-10 h^2 log(1/(U + h)) V. L0 does not depend on h | [Lean] |
| `pair_susceptibility_sharp` | **The same with the sharp constant.** For every eps > 0 there are U1, h1 > 0 such that for 0 < U <= U1, all L >= L0(U), every ground state psi at doping 1/8, abs(nu - mu) <= U and *every* field 0 < h <= h1: some normalized state has energy at most E - 2 nu N - (1 - eps) n2 h^2 log(1/(U + h)) V in `fieldH U nu (h d)`. Here n2 = `msq mu dfun` is the mean square of d(k) on the free Fermi line, weighted with the density of states | [Lean] |
| `field_response` (`field_upper`, `free_gain_sharp`) | **Two-sided response above the scale U.** For every eps > 0, 0 < U <= U1, U <= h <= h1 and all large L: the lowest energy in the field h d, at nu = mu + U n(h), lies below the energy of every ground state at doping 1/8 by (n2 +- eps) h^2 log(1/h) V. To leading logarithmic order this is the gain of free electrons | [Lean] |
| `field_response2` (`gain_low`, `gain_up`, `free_gain_low`) | **The same below the scale U.** `field_response` holds for all fields h <= h1 with U^9 <= h^8, that is h >= U^(9/8). So the leading-order response stays that of free electrons for fields that are smaller than U by a power | [Lean] |
| `field_response3` (`gain_low2`, `gain_up2`) | The same for all fields h <= h1 with h^2 >= U^(5/2) log(1/U)^2, that is h >= U^(5/4) log(1/U) | [Lean] |
| `field_response4` (`gain_low3`, `gain_up3`) | The same for all fields h <= h1 with h^2 >= U^(8/3 - eps0), for every eps0 in (0, 1/3]: that is h >= U^(4/3 - eps0/2) | [Lean] |

**Comparison with the reduced model in the same field.** Here the interaction is written as U sum_x (n_up - n)(n_down - n) about the density n of
the free reference state (`hubF`), because at a fixed chemical potential the first-order density shift would dominate the terms of interest.
`redF` is the reduced second-order model of `exact_kernel_order` (section 3) in the same field.

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `sint_two`, `psi_swap` | The change of the second-order energy caused by a small d-wave field equals its pair part up to o((h log(1/h))^2 V); in that pair part the kernel with field may be replaced by the kernel without field | [Lean] |
| `hubbard_response` | **Leading-order response of the exact Hubbard Hamiltonian.** For every eps > 0, h <= h0, U <= c (h log(1/h))^8 and large L: energy gained from the field h d(k) = free-electron gain - U^2 (pair energy of the free reference state with the exact second-order kernel) +- eps U^2 (h log(1/h))^2 V | [Lean] |
| `reduced_response` | The same formula for the reduced model | [Lean] |
| `reduction_in_field`, `reduction_in_field_doping` | **In this window the Hubbard model and the reduced model respond alike.** The two gains agree up to eps U^2 (h log(1/h))^2 V, and both exceed the free-electron gain by at least U^2 (h log(1/h))^2 V / 2000. The window is h >= U^(1/8) up to logarithms and constants. It does not reach the gap scale exp(-C/U^2) or h = 0 | [Lean] |
| `odd_hfd`, `hubbard_response_f` | `hubbard_response` for the pair field h f(k) with any Lipschitz d-wave form factor f (even in k1 and in k2, odd under their exchange, bounded by 4) in place of 2cos k1 - 2cos k2 | [Lean] |
| `cstr_tendsto`, `cstr_rate`, `hubbard_series` | **Response coefficient.** For every Lipschitz d-wave form factor f that does not vanish on the Fermi line: energy gained from the field h f = free-electron gain + U^2 (h log(1/h))^2 V cstr(f) +- eps U^2 (h log(1/h))^2 V, in the same window of h and U. Here cstr(f) is the quadratic form of the static second-order kernel on the Fermi line, in the limit of zero infrared cut-off (the limit exists) | [Lean] |

So to second order in U the repulsion produces an attraction between the two electrons of a d-wave pair at the Fermi line, its effect
grows with the square of the Cooper logarithm, and it increases the response of the ground state to a weak d-wave pair field. This is a
statement about the full Hubbard interaction.

Limits of these response theorems: the external field is needed, and h must be at least of the order U^(1/8) (up to a logarithm).
They say nothing about h = 0 or about the expected gap scale exp(-C/U^2), and they do not show order. The constants are not optimized.
`pair_susceptibility_sharp` holds for all small h, but it only gives the logarithm of free electrons, cut off at the energy U. It contains no
enhancement by the interaction. Order would need a gain linear in h, down to h of order 1/V (`order_linear_gain`).

Main steps, all [Lean]: `two_shell` (two Fermi shells of width w displaced by k overlap in a set smaller by a factor
(w/rho(k))^(1/8), rho(k) = 2 - cos k1 - cos k2); `near_pairs` (pairs with nearly equal momenta give a small part of the squared
logarithm); `psi_close`, `phl_close` (the exact second-order kernel is uniformly close to a static bubble with infrared cut-off T);
`Xq_small`, `three_point_B0` (bounds for that bubble, uniform in T); `pot_form`, `form_le`, `pot_log` (summation over the patches);
`pot_log_d` (the same summation for the full d-wave factor, using `static_dfun` of section 4); `rr_small` (the phase space for three excitations of total energy below 1/t is o(1/t^2)); `odd_bound` (the part of the loss that is
linear in h cancels between the two sides of the Fermi line, by summation by parts along the rows of momenta; `odd_hdd` is the version
for the full d-wave factor).

How the error U^(5/2) is reached, all [Lean]: `pair_ms` bounds the number of pairs of quasi-particles on the same site by a dyadic decomposition of their energies; `comm_dint_s` shows that the
error of the commutator of the interaction with the damped pair creation part decays like 1/t, so that the integration over times up to 1/U costs only a logarithm (`bt_dyadic`); `law_gen` combines the two.

How `fermi_shell` is proved, all [Lean]: the second-order lower bound for the energy also holds for a Hamiltonian in which the energies of the electrons and holes are lowered by a part of min(E, lam). Its
second-order sum changes only by O(lam V) (`sint_cmp`: the sum is a positive form in the damped occupations). The difference to the true ground-state energy leaves no room for many electrons or holes near the
Fermi level (`cap_energy`).

How `second_order_83` is proved, all [Lean]: the error of the second-order energy is U^2 sqrt(q) V, up to logarithms, if the ground states for all couplings up to U have at most q V electrons and holes (`law_q`,
`energy_can`, `energy_fr`). An energy known up to rho V in turn gives q <= C (lam + rho / lam) for every lam, so q <= C sqrt(rho) (`cap_step`, `step_arith`). Starting from q = C U and repeating the two steps k times
(`can_iter`, `fr_iter'`) gives q <= C U^t up to logarithms with t = 4/3 - 1/(3*4^k) (`pseq_le`). The fixed point of these two steps is q = U^(4/3), rho = U^(8/3).

## 2. The model with an extra mean-field pairing term

`AssistedOrder U g` is the task's order property for H_U - g V P (g > 0 favours, g < 0 penalizes uniform d-wave pairs).

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `assistedOrder_zero`, `assistedOrder_mono` | `AssistedOrder U 0` iff `DWaveOrder U`; order at g implies order at every larger g | [Lean] |
| `no_order_of_neg` | For every U and every g < 0 the pair density of all ground states tends to 0 | [Lean] |
| `assisted_order` | For every g > 0 there is U1 > 0 such that `AssistedOrder U g` holds for all 0 <= U <= U1 | [Lean] |
| `assisted_order_log` | There are C, U0 > 0 such that `AssistedOrder U g` holds for 0 < U <= U0 and g >= C / log(1/U) | [Lean] |
| `assisted_asymptotics` (`assisted_low`, `assisted_high`) | **Sharp exponent with the exact interaction.** For every eps in (0, 1] there is g1 > 0 such that for 0 < g <= g1, all large L, every u of either sign with abs(u) <= exp(-(8 + eps)/(n2 g)) and every ground state of H_u - g V P at doping 1/8: exp(-(16 + eps)/(n2 g)) <= P <= exp(-(16 - eps)/(n2 g)). Here n2 = `msq mu dfun` as in section 1c; n2 >= 1.48 is proved (`n2_ge`), numerically n2 is about 1.80 | [Lean] |
| `assisted_order_sharp`, `assisted_order_const` | For every eps > 0 and all sufficiently small U > 0: `AssistedOrder U g` holds for every g >= (8 + eps)/(n2 log(1/U)); in particular for every g >= 5.5/log(1/U) | [Lean] |
| `gc_order`, `gc_order_doping` | **Order with an interaction larger than the gap, at fixed chemical potential.** For every eps in (0, 1] there is g1 > 0 such that for 0 < g <= g1, 0 < U <= exp(-(64/9 + eps)/(n2 g)) and all large L there is a chemical potential nu = mu + (7/16 +- eps) U with the following property. Every ground state of H_U - g V P - nu N_tot in the whole Fock space (no restriction on the particle numbers) has 7/8 V particles up to 10^4 sqrt(g) V, and P >= exp(-(16 + eps)/(n2 g)). The mean-field scale of the gap is exp(-8/(n2 g)), so U may be as large as gap^(8/9 + eps/8) | [Lean] |
| `gc_asymptotics` | Two-sided bounds in the situation of `gc_order_doping`: exp(-(16 + eps)/(n2 g)) <= P <= exp(-(128/9 - eps)/(n2 g)), and 7/8 V particles up to exp(-(64/9 - eps)/(n2 g)) V | [Lean] |
| `gc_asymptotics2` | **A larger range.** For every eps in (0, 1] there is g1 > 0 such that for 0 < g <= g1, 0 < U <= exp(-(32/5 + eps)/(n2 g)) and all large L there is a chemical potential nu = mu + (7/16 +- eps) U such that every ground state of H_U - g V P - nu N_tot in the whole Fock space satisfies exp(-(16 + eps)/(n2 g)) <= P <= exp(eps/(n2 g)) (U^2 + exp(-16/(n2 g))) and has 7/8 V particles up to exp(eps/(n2 g)) (U + exp(-8/(n2 g))) V. So U may be as large as gap^(4/5 + eps/8) | [Lean] |
| `gc_asymptotics3` | The same statement for 0 < U <= exp(-(6 + eps)/(n2 g)). So U may be as large as gap^(3/4 + eps/8) | [Lean] |
| `fixed_number_order` (`sector_of_gc`) | **The same at fixed particle numbers, near doping 1/8 but not exactly there.** For every eps in (0, 1] there is g1 > 0 such that for 0 < g <= g1, 0 < U <= exp(-(6 + eps)/(n2 g)) and all large L there are particle numbers n_up, n_down with abs(n_up + n_down - 7/8 V) <= exp(eps/(n2 g)) (U + exp(-8/(n2 g))) V such that every ground state of H_U - g V P with exactly these particle numbers satisfies the two bounds for P of `gc_asymptotics2`. The theorem does not say that n_up = n_down, and it does not cover the particle numbers of the task. (By spin rotation symmetry one can choose abs(n_up - n_down) <= 1 [paper].) | [Lean] |
| `gc_order_of_linear_gain` | A converse of `order_linear_gain` at fixed chemical potential, in one volume: if the field h = a g/16 lowers the lowest energy of H_U - nu N_tot by at least a h V, then every ground state of H_U - g V P - nu N_tot in the whole Fock space has P >= a^2/32 | [Lean] |
| `assisted_order_large` | There is A > 0 such that `AssistedOrder U g` holds for all U >= 0 and g >= A (1 + U) | [Lean] |
| `exists_critical` | A critical coupling gc(U) >= 0 separates order (g > gc) from no order (g < gc) | [Lean] |

The task's model g = 0 lies on or below the edge of the ordered region for every U. The interval 0 <= g < (8 + eps) / (n2 log(1/U)) is open: there
the condensate that the term -g V P alone would give has an energy scale exp(-8/(n2 g)) below U. `gc_asymptotics3` covers a part of this interval,
g >= (6 + eps) / (n2 log(1/U)), but for the grand-canonical ground states, whose particle number is only known up to the error in the table,
and for the ground states at some fixed particle numbers in that range (`fixed_number_order`).
The target needs gc(U) = 0 for all small U and, in addition, order at the edge itself.

## 3. Reduced models

These models keep the hopping and only the scattering of pairs with total momentum zero (`klHam`):
(1/V) sum_{k,k'} [U + U^2 chi(k + k')] b*(k') b(k), and optionally the zero-momentum spin exchange -(U/V) S+ S-. Their interaction has
infinite range. **They are not the Hubbard model.** That H_U reduces to such a model at the scale exp(-C/U^2) is not proved.

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `reduced_order`, `reduced_scale` | chi cut after nearest neighbours, attractive there: every ground state at doping 1/8 has uniform d-wave order for all small U > 0, with exp(-C/U^2) <= P <= exp(-c/U^2) | [Lean] |
| `chi_nn_neg`, `second_order_model`, `second_order_scale` | The same with chi computed from the free electrons (particle-hole energies cut off below w, 1/4 <= w <= 1, nearest neighbours only) | [Lean] |
| `kl_order`, `kl_order_stable`, `kl_order_exchange`, `kl_order_spin` | General kernel chi: if the d-wave channel on the Fermi line has strength l1 and all other channels are weaker, then P >= exp(-(2+eps)/(l1 U^2)). Stable under small additional terms and with the spin exchange term included | [Lean] |
| `kl_ceiling` | Matching upper bound P <= exp(-(2-eps)/(l U^2)) | [Lean] |
| `nn_criterion`, `closure_order` | A checkable condition on chi, and one explicit instance with P >= exp(-140/(g U^2)) | [Lean] |
| `static_order` | chi = the true static second-order kernel with infrared cut-off T, 0 < T <= 10^-8: pair order in every ground state, for one of finitely many relative displacements. The symmetry of this order is not identified by this theorem; `static_spin_order` does it for T <= 10^-12 | [Lean] |
| `static_spin_order` | **chi = the true second-order kernel in the zero-temperature limit** (static bubble with infrared cut-off T, any 0 < T <= 10^-12), with the spin exchange term: uniform d-wave order in every ground state at doping 1/8 for all 0 < U <= U1(T), P >= exp(-380/U^2) | [Lean] |
| `exact_kernel_order` (from `kernel_order`, `kernel_ceiling`) | **No infrared cut-off.** The coupling of the pairs k and k' is the exact finite-volume second-order amplitude of the free electrons (particle-hole sums with energy denominators, including the energies of the two electrons), with the spin exchange term. There is U1 > 0 such that for all 0 < U <= U1, all large L and every ground state at doping 1/8: exp(-380/U^2) <= P <= exp(-77/U^2) | [Lean] |
| `kernel_order`, `kernel_ceiling` | The same for any symmetric kernel that is bounded by the particle-hole phase space sum and close to the static kernel near the Fermi line (`StatKer`) | [Lean] |
| `competing_channels` (`competing_order`, `competing_ceiling`) | **Stability against all other channels at non-zero momentum.** To the model of `exact_kernel_order` add (1/V) sum_i lambda_i O_i^T O_i, with any number of charge, spin and on-site pair waves O_i of arbitrary momenta p_i != 0, of either sign, with sum_i abs(lambda_i) (3 + log(1/rho(p_i))) <= kappa0. The same two-sided bound exp(-380/U^2) <= P <= exp(-77/U^2) holds for every ground state. kappa0 does not depend on U, so these terms may be much larger than U^2 | [Lean] |
| `kl_order_err`, `kl_ceiling_err` | `kl_order` and `kl_ceiling` with a perturbation that may have an extra additive error of size (gap scale)^2 V | [Lean] |
| `dstr_all`, `sharp_exponent` | **Sharp exponent.** Let lambda(T) be the strength of the strongest d-wave channel of the static kernel with cut-off T. It has a limit lambda for T -> 0, with .0053 <= lambda <= .0258, and every ground state of the reduced model with the exact second-order kernel has P = exp(-(2 + o(1)) / (lambda U^2)) as U -> 0, uniformly in the volume (numerics: lambda about .0083) | [Lean] |
| `exponent_from_response` | **The exponent is a response coefficient of the Hubbard Hamiltonian.** The number lambda of `sharp_exponent` is the supremum of cstr(f) / msq(f) over the Lipschitz d-wave form factors f, where cstr(f) is the coefficient in `hubbard_series` and msq(f) the mean square of f on the Fermi line. (The pair density in this row is still the one of the reduced model.) | [Lean] |
| `reduced_with_hubbard`, `reduced_with_hubbard_explicit` | **The reduced model together with the exact on-site interaction.** Add u sum_x n_{x,up} n_{x,down} (all momenta, either sign) to the model of `sharp_exponent`. For every eps in (0, 1], all small U > 0, all large L and abs(u) <= exp(-(1 + eps)/(lambda U^2)), every ground state at doping 1/8 has exp(-(2 + eps)/(lambda U^2)) <= P <= exp(-(2 - eps)/(lambda U^2)). In numbers: abs(u) <= exp(-190/U^2) gives exp(-380/U^2) <= P <= exp(-77/U^2). In the target u = U and there is no reduced attraction | [Lean] |
| `kernel_order_low` | All eigenvectors of the reduced model with energy at most exp(-760/U^2) V above the ground state are ordered, P >= exp(-380/U^2) | [Lean] |
| `reduced_thermal_order` | The reduced model has thermal d-wave order, average of P at least exp(-380/U^2)/2, for all inverse temperatures beta >= exp(762/U^2) and all large L | [Lean] |
| `thermal_separation` | At each of these temperatures the reduced model is ordered while the thermal average of P in the Hubbard model tends to 0 | [Lean] |
| `thermal_order` | chi = the true second-order kernel at temperature 1/5 (in units of the hopping): uniform d-wave order in every ground state at doping 1/8 for all small U > 0, P >= exp(-350/U^2) | [Lean] |

## 4. The second-order kernel of the free electrons at doping 1/8

| Name in `HP` | Statement | Status |
| --- | --- | --- |
| `lindhard` | The static kernel with infrared cut-off T is the Fourier transform of an explicit function of position | [Lean] |
| `three_point`, `dan_attraction` | For every cut-off 0 < T <= 10^-8: 2 chi(K) >= chi(0) + chi(2k_an) + 1/100, where k_an is an antinodal Fermi point and K joins two neighbouring ones. So d-wave pairing between the antinodes is attractive | [Lean] |
| `static_trial` | For every such T there is a d-wave trial function on the whole Fermi line with positive pairing strength (the strength may depend on T) | [Lean] |
| `Xq_box`, `Xab_box`, `dv_ok` | Two-sided integer enclosures of the static bubble on boxes of momentum transfers, uniform in T: the bubble is an average of densities of states of anisotropic nearest-neighbour bands, each a complete elliptic integral, bounded by the arithmetic-geometric mean | [Lean] |
| `static_dfun` | For 0 < T <= 10^-10 the factor 2cos k1 - 2cos k2 itself has positive pairing strength, at least .001, uniformly in T | [Lean] |
| `static_channel` (`static_bound`, `static_dwave`) | **The nearest-neighbour d-wave is the strongest pairing channel of the static kernel in the zero-temperature limit**: for every 0 < T <= 10^-12 its strength is at least .0053, and every function on the Fermi line orthogonal to it, of any symmetry and including the odd (triplet) ones, has strength at most .0052 (units U^2) | [Lean] |
| `chH_table`, `thermal_channel` | At temperature 1/5 the d-wave channel is the strongest one on the whole Fermi line: at least .0059, all other channels at most .0054 (units U^2). The proof uses integer tables with a proved error | [Lean] |

How `exact_kernel_order` is proved: `psi_stat` compares the exact kernel with the static one near the Fermi line; the difference of the
two interactions is an operator on pairs whose norm is bounded by the kinetic energy above the gap scale (`pkr_abs`: a bound for an
arbitrary symmetric kernel by a Schur test, with the pair modes ordered by their distance from the Fermi line; `gb_rows`, `ker_schur`);
the remaining additive error is (gap scale)^2 V, which is smaller than the condensation energy by a factor log(1/gap) (`kernel_split`).

How `competing_channels` is proved: moving many electrons at once by a fixed momentum q != 0 gains little, because few particle-hole pairs
of total momentum q have small energy. `move_bound` bounds the norm of such an operator by the kinetic excess times a phase-space sum,
and `gb_log` shows that this sum grows only like log(1/rho(q)). So the added terms are at most a small multiple of the kinetic energy,
and `kl_order_err` applies. `siteOp_bound` is the resulting bound for a wave of on-site operators in any state.

How `static_channel` is proved: the Fermi line is cut into 64 cells per eighth; a table of 2080 x 8 integers with a proved error
gives the kernel at the eight images of every pair of cells (`img_all`); an arbitrary test function splits into three two-component
forms (`sum_even`, `sum_odd`, `nu_parts`); each form is bounded by an integer Cholesky factor of a 128 x 128 matrix (`psd_chol`,
`isG_cc`, `isG_ss`, `isG_od`) and the table error by a weighted Schur test (`schur_cells`), combined in `class_bound`. All integer
checks are evaluated by the Lean kernel. The bounds .0053 and .0052 are not sharp (numerics: .0083 and .0022).

## 5. Open gaps

1. **[conjecture]** `WeakCouplingOrder` itself, i.e. `AssistedOrder U 0` for all small U > 0.
2. **[conjecture]** `AssistedOrder U g` for all g > 0 at fixed small U. This is weaker than 1 and already needs control of the
   interacting Fermi surface down to energies exp(-C/g). Proved so far: g >= (8 + eps)/(n2 log(1/U)) (`assisted_order_sharp`).
3. No argument here controls the full Hubbard interaction at energies below a power of U. The expected gap is exp(-C/U^2).
4. (Closed.) In `static_spin_order` the allowed range U <= U1(T) depends on the cut-off T. `exact_kernel_order` has no cut-off, and one
   U1 for all volumes. The question which channel is the strongest one at temperature 0 is settled by `static_channel`.
5. (Partial link: `reduction_in_field` proves the step for the response to a pair field h >= U^(1/8).) The step from H_U to the reduced models of section 3 at the scale of the gap, including pairs with non-zero total momentum, all
   orders beyond U^2 and the phase fluctuations of the order parameter. `competing_channels` treats the channels at non-zero momentum
   only as infinite-range interactions with summable strength. In H_U all V momenta occur with the same strength U/V, so their sum is
   not small.

## 6. Approaches that failed, and why

* **Energy per site.** Winding the phase of the spin-up particles once around the torus costs total energy O(1) and removes
  zero-momentum order. Hence H_U + lambda V P and H_U have the same energy per site for every lambda > 0, and no comparison of energy
  densities can prove the target. Certificates: `twist_bound`, `response_scale_bounded`, `no_order_of_neg`. [Lean]
* **Spontaneous symmetry breaking is not enough.** `broken_symmetry_iff` turns the question for H_U - g V P (all g > 0) into one about energies per
  site. That is weaker than the target, because of the phase-twisted states of the previous item. [Lean for the equivalence, paper for the remark]
* **A constant c in the target that does not depend on U.** Excluded by `order_constant_log` and `order_constant_83`. [Lean]
* **Variational rotation of the exact ground state** (Cooper instability). The rotation exp(tB), with B a sum of theta_k times (pair
  creation - pair annihilation) in the mode k, changes the interaction energy to second order by at most 8 U sum theta_k^2, without a factor V
  (`flow_taylor`, `rot_dbl`, `rot_field` [Lean]). But the gain from it needs momentum occupations close to the Fermi sea in every shell above the
  gap scale. `fermi_surface` gives this only for shells at energies above a constant times U, and `second_order_83` on average down to U^(4/3 - eps). With shells down to an energy s < U the sum of
  theta_k^2 is of order h^2 V / s, and the bound 8 U sum theta_k^2 for the change of the interaction energy is larger than the gain. So the logarithm stops at log(1/U). This is
  the content of `pair_susceptibility_sharp`. [Lean for the bounds, paper for the remark that this estimate stops there.] A finer estimate of the interaction energy that uses `second_order_83` might allow
  shells down to a somewhat smaller power of U. That would only change the constant in front of the logarithm. [conjecture, not carried out]
* **The interaction as a perturbation of an ordered model** (`dbl_sided`, `assisted_asymptotics`, `reduced_with_hubbard`, `gc_order`). In every state U D is
  controlled by the kinetic energy up to an error C U^2 V. The condensation energy of a gap Delta is of order Delta^2 V (up to a logarithm), so the
  comparison works for U up to about Delta and fails above. Second-order perturbation theory in the pair field reaches U = Delta^(3/4 + eps)
  (`gc_asymptotics3`). The limit there is the remainder U^(8/3 - eps) V, which must stay below Delta^2 V. In the target Delta is expected to be exp(-C/U^2), far below U. Replacing the kinetic
  excess by the excess over a shell of width s of the exact ground state gives again an error of order U^2 V / s for the number of
  excitations, so it does not lower the limit. [Lean for the theorems, paper for the remarks]
* **Moving one electron in the exact ground state** (`fermi_surface`). The interaction changes the energy of such a move by up to 2U, so
  minimality of the energy says nothing about modes closer than about U to the Fermi level. The gap scale exp(-C/U^2) is far below. [paper]
* **Second-order perturbation theory in a pair field** (section 1c). The remainder U^(8/3 - eps) V is not small against U^2 h^2 V when h is
  below a power of U. The same remainder fixes the power in `pair_density_83`. The exponent 8/3 is the fixed point of the estimates used here: from the energy alone, up to an error rho V, one cannot exclude that all modes within
  sqrt(rho) of the Fermi level are occupied differently, and this many electrons and holes give back the error U^2 rho^(1/4) V. The expected number of electrons and holes is of order U^2 V. Section 9 shows on paper how to reach U^3.
  Beyond that one needs the terms of third and higher order in U explicitly. [paper]
* **Dressing the ground state by finitely many perturbative unitary rotations** only improves constants or powers of U. [paper]
* **Joint concavity of the energy in (U, g)** together with the known values at U = 0 gives no contradiction with gc(U) > 0. [paper]
* **Commutator identities** (equation of motion of the pair operator, f-sum type rules) close for the on-site pair operator but not for
  the d-wave one; I found no bound on P from them. [paper]
* **Reflection positivity and spin-reflection positivity.** The versions I know need half filling, or an attractive interaction with
  equal spin populations. A particle-hole transformation maps the doped repulsive model to an attractive one with unequal
  populations. A reflection combined with a particle-hole transformation changes the sign of the chemical potential, so doping breaks the
  symmetry that the infrared bounds need. [paper]
* **Comparison with the reduced model at positive temperature.** `thermal_separation` shows that the two models differ at every small positive
  temperature. A comparison that is uniform in the temperature, with the limit T -> 0 taken at the end, therefore cannot prove the target. [Lean for
  the two statements, paper for the remark]
* **Constructive renormalization.** The published control of symmetric 2D Fermi surfaces that I found stops at temperatures above
  exp(-a/|U|) (and, for this model, at low density). I found no published treatment of the broken-symmetry phase with its gapless phase
  mode, even for attractive models. I did not attempt it. [paper]
* **Lowering the temperature in the proof of `thermal_channel`.** That method (position-space tables) has no margin left at temperature
  1/6 with the constants I can prove [numerics]. The zero-temperature result `static_channel` uses a different representation. In that
  one, a grid of 24 cells, or of 64 cells with 48 mesh steps, was too coarse; the block near transfer (pi, pi) decides. [numerics]
* **An abstract reduction theorem** ("H_U equals the reduced model plus a small remainder"). I found no form of the hypothesis that I
  could verify, so I did not add one. [paper]
* **Point mode at large U.** Numerical literature points to stripes or ferromagnetism there, not to uniform d-wave order. A fully
  polarized multiplet has P = 0. [conjecture]

## 7. Numerics

All floating point, evidence only. Scripts in `work/num/`, not part of the submission.

* Pairing strengths of the static kernel at temperature 0 on the free Fermi line at density 7/8, in units of U^2: d-wave .0083, next
  even channel .0008, (odd, odd) .0022, triplet .0018. That d-wave is the leading channel agrees with Raghu,
  Kivelson and Scalapino as I recall their results. I did not compare the numbers with the paper.
* Static susceptibility at density 7/8: chi(0) = .214, chi(2k_an) = .260, chi(K) = .367, chi(pi,pi) = .408.
* For the pair operator of the task itself as the field (g = h d) the coefficient of (h log(1/h))^2 is also attractive: same-sign
  pairs contribute .039 and opposite-sign pairs .054. The sign is proved (`cooper_log_d`), the size is not.
* The signs and the momentum dependence of the second-order pair scattering amplitude were checked on 4x4 and 6x6 tori
  (`second_order_check.py`).

## 8. Possible next steps

Smaller problems on the way, in increasing difficulty. None of them is proved in Lean here. [Item 1: sketch on paper. Item 2: paper. The other statements: conjecture. Remarks: paper.]

1. `fixed_number_order` exactly at doping 1/8, with 7V/16 particles of each spin. Sketch [paper, not formalized]: one needs a trial state with exactly these particle numbers whose energy agrees with that of
   `gc_asymptotics3` up to an error small against Delta^2 V. Divide the torus into many blocks of a large fixed side l and take in each block a ground state of `fieldH` without the bonds between blocks. If the
   density jumps as a function of the chemical potential, use two kinds of blocks, with densities on both sides of 7/8. Then project the product state on the required particle numbers. The cuts cost O(V/l), and by
   a local limit theorem for the sum over the blocks the projection changes the energy per site and P only by O(l^2/V). The missing pieces in Lean are product states of regions and this limit theorem.
2. To formalize the remainder U^3 log(1/U)^3 V in the ground-state energy, instead of U^(8/3 - eps) V. Section 9 has a proof on paper. It would improve the powers in `pair_density_83`,
   `field_response4` and `gc_asymptotics3`, but it still stops at a power of U.
3. A convergent expansion of the ground-state energy in a pair field h for h down to exp(-c/U), with all powers of U log(1/h). The published results at positive
   temperature suggest that this is possible, but they do not cover this case.
4. The same down to h = exp(-C/U^2), where the pair-scattering terms must be summed to all orders. This is the scale at which the target becomes visible.
5. The step from a gain linear in h to order in the exact ground states at h = 0. It needs control of the phase mode, because phase-twisted states without order have
   energies within O(1) of the ground state (`twist_bound`).

## 9. Appendix: the remainder U^3 in the ground-state energy (paper, not formalized)

**Claim [paper].** There are C, U0 > 0 such that for 0 < U <= U0, all large L and every ground state at doping 1/8: energy = 2 sum_F eps(k) + (49/256) U V - U^2 sea2 +- C U^3 l^3 V, with l = log(1/U).
In Lean the error is C U^(8/3 - eps) V (`second_order_83`). I checked the argument below by hand once. The operator identities in it
(the expansions of [D, B(t)] and [D, X(t)], and the terms that vanish) hold numerically on a ring of 6 sites, `work/num/u3/check_wick.py` [numerics]. The bound would still stop at a power of U, so it does not bring the target into reach.

*Setting.* F is the free Fermi sea, E_k = abs(eps(k) - mu), K = sum E_k a_k^+ a_k the kinetic excess, a_k the quasi-particle operators (electrons outside F, holes inside F). There are four species i, namely an electron and
a hole for each spin; "partners" have the same spin. a_i(x) is the local annihilation operator of species i, b_i(x) = b_i(x, t) the same with weight exp(-t E_k). D = sum_x (n_up - n)(n_down - n) with n = 7/16. It is
normally ordered with respect to F. psi is a ground state of K + W D, 0 < W <= U, in the sector. Write Q_s for the expected number of quasi-particles with energy in [s, 2s) and Q for the expected total number. C changes from line to line.

*Inputs [Lean].*
(a) At most C s V modes have E_k < s, for s >= 1/L (`FewLow`). So the norm of b_i(x, t) is at most C (1 + t)^(-1/2) for t <= L.
(b) <K> <= C U^2 V, hence Q_s <= C U^2 V / s, and Q <= C U V (`qtot_le`).
(c) sum_x (norm of a a' psi)^2 <= p V with p = C U^2 l^2, for any two of the operators a_i(x), b_i(x) at the same site (`pair_ms` for the operators a_i(x); the same proof works with weights at most 1 [paper]).
(d) <[K + W D, X]> = 0 for every X that conserves the particle numbers.

*Kernels.* Moving an annihilation operator at x past a creation operator at y of the same species gives a kernel G(x - y). As a convolution its norm is at most 1. If one of the two operators is damped, sum_y G^2 <= C / (1 + t) and
abs(G) <= C / (1 + t). So a product of two such kernels has sum of absolute values at most C / (1 + t), and a product of three at most C / (1 + t)^2. A product of kernels is again an even convolution (up to one unpaired mode of F, which changes it by
O(1/V)). So sum_{x,y} M(x - y) a_i(x) a_j(y) = 0 if i and j are partners, because one lives outside F and the other inside.

*Step 1: pair creation.* Let B(t) = sum_y b_1^+ b_2^+ b_3^+ b_4^+ (y). Then [K, B(t)] = -d/dt B(t), so <B(0)> = <B(1/U)> - W int_0^{1/U} <[D, B(t)]> dt, and <B(1/U)> <= C U^2 V. In [D, B(t)] at least one of the four creation
operators at y is contracted with D(x):
* four contractions: the number S(t). By definition sea2 = int_0^L S(t) dt;
* three: M(x - y) b_i^+(y) times one operator at x. Its creation part is the partner and gives 0. The annihilation part gives at most C (1 + t)^(-2) Q;
* two: the two remaining creation operators at y act to the left. At most C (1 + t)^(-1) p^(1/2) V;
* one: G(x - y) (b^+ b^+ b^+)(y) times three operators at x, normally ordered. With at most one creation operator at x, both sides carry two annihilation operators: C (1 + t)^(-1/2) p V. With two or three creation operators at x these act to the
  left, and the operators at y are bounded by their norm, after moving the remaining annihilation operator at x to the left (this gives one more kernel): C (1 + t)^(-3/2) p^(1/2) V.
Integration gives <B(0)> = -W sea2 +- C U^2 l^2 V (the times between 1/U and L contribute C U^3 V, because S(t) <= C V t^(-3) for t <= L).

*Step 2: three creation operators and one annihilation operator.* These terms of D are +- sum_y a_i^+ a_j^+ a_k^+ a_k (y), with i, j partners and k of the other spin. Split the last operator into energy shells: s = U (with all energies below 2U)
and [s, 2s) for s = 2U, 4U, ... Let a' be one part and X(t) = sum_y b_i^+ b_j^+ b_k^+ (y) a'(y). Then <X(0)> = <X(1/s)> + int_0^{1/s} (<X_E(t)> - W <[D, X(t)]>) dt, where X_E contains E a' in place of a'. By (a), (b), (c)
abs(<X(t)>) <= C (1 + t)^(-1/2) p^(1/2) (U^2 / s)^(1/2) V, so <X(1/s)> and the integral of <X_E> are at most C U^2 l V. In [D, X(t)] the terms are:
* one contraction of D with a creation operator at y: G(x - y) (b^+ b^+)(y) (three operators at x) a'(y). With at most one creation operator at x, move a'(y) to the left: C p V. Otherwise the creation operators at x act to the left and a' to the
  right: C (1 + t)^(-1) p^(1/2) (Q V)^(1/2);
* two: b^+(y) (two operators at x) a'(y) with an absolutely summable kernel: C (1 + t)^(-1) Q;
* three: one operator at x and a'(y). The annihilation part is the partner of a' and gives 0, the creation part gives C (1 + t)^(-2) Q;
* contraction of a'(y) with D: as "one" in step 1, with G replaced by the kernel of the shell.
With Q <= C U V and times at most 1/U the integral of W <[D, X(t)]> is at most C U^2 l^2 V. There are at most C l shells. So these terms contribute at most C U^2 l^3 V.

*Step 3.* The terms with two creation and two annihilation operators are at most C p V by (c).

Together <D> = -2 W sea2 +- C U^2 l^3 V for all 0 < W <= U. The derivative of the ground-state energy in W is <D> (apart from the first-order constant), and integration over W from 0 to U gives the claim.

*Consequences [paper, sketch only].* The argument of `cap_energy` then gives at most C (U^3 l^3)^(1/2) V electrons and holes. In a pair field of strength h <= U the only new type of error term is a pair of quasi-particles of total momentum zero.
It is at most C (h V Q)^(1/2) <= C U V in <[D, B(t)]> and <[D, X(t)]>, so the claim should hold there too. With the arguments of `pair_density_83`, `field_response4` and `gc_asymptotics3` one gets P <= C U^3 log(1/U)^k, the free response for h >= U^(3/2) log(1/U)^k, and order in
H_U - g V P - nu N_tot for U <= gap^(2/3 + eps).
