# Notes: a ceiling on charge order at U = 8, doping 1/8

Every statement below carries one of these labels:

* **[Lean]** proved in `Solution.lean` and checked by the kernel
* **[paper]** argued on paper only
* **[numerical]** floating-point result or measurement, not certified
* **[conjecture]** expected, neither proved nor certified

## 1. Result

**[Lean]** `hubbard_charge_ceiling : Hubbard.ChargeCeiling (8 : ℝ) (1787569 / 100000000 : ℝ)`.

* The ceiling is `B = 0.01787569 = b^2` with `b = 0.1337`.
* The statement holds for every ground state of the tori `L = 4(m+1)` with `N_up = N_dn = 7L^2/16` and for every nonzero wave vector, up to an error that vanishes for large `L`.
* Milestone L3 (`0.005 < B <= 0.03`), score 61.7669.
* The proof uses only the axioms `propext`, `Classical.choice` and `Quot.sound`.
* Official checker on this machine: `"valid": true`, milestone L3, score 61.7669, 6122 s, peak memory 26.4 GB (limits 6600 s and 30 GB).

## 2. Idea of the proof

`W` is the limit superior of the largest charge weight of a ground state at a nonzero wave vector `q`. The proof bounds an amplitude `r <= b` and gives `W <= B = b^2`.

1. **From order to a modulated local ground state [Lean].** Take ground states of the finite tori with charge weight at least `r^2`. Add a weak potential `-h cos(q x - alpha)` in the
   best phase `alpha`, let the volume grow, then let `h` go to 0. The limits are *local ground states* on the infinite lattice at some chemical potential `mu`: they satisfy the
   anticommutation relations, positivity `w(A* A) >= 0`, and `w(A* [H - mu N, A]) >= 0` for every local `A`, also for those that change the particle number. Their density is
   modulated with amplitude `r = max_alpha avg_x cos(q x - alpha) n(x)`, and the mean density is exactly 7/8. (`field_of_amp`, `wbound_of_amp`, `FG.min`, `lf_gs`, `ALG.lim`)
2. **Chemical potential [Lean].** A translation-invariant local ground state of density 7/8 has `-4 <= mu <= 84/9` (`TI.mu_lo`, `TI.mu_hi`). Certificates exclude `mu` in `[-4, -1/2]`
   and `[5, 9.375]` (`ti_excl`).
3. **Pointwise family [Lean].** It covers wave vectors of order J >= 5, and order 4 for a part of the phases. Average the state over the point group about a site `x` and over the spin
   flip. For such states we certify, at five values `s` in [-1, 1], the inequality `s n(0) <= C(s) + Theta`. The local functional `Theta` is the same for all five and is at most 0 on
   translation-invariant states of density 7/8. The sum over `x` with `s = cos(q x - alpha)` removes `Theta`. What remains is the average of the piecewise linear function `C` over J
   equidistant phases. A polynomial majorant of `C` bounds this average (`pwf_int`).
4. **Restricted majorants [Lean].** For a wave of order J only points with `cos(J theta) = cos(J alpha)` occur. The majorant is therefore needed only where `cos(J theta)` lies in the
   range of the piece (`pcx_core`, `pwg_intx`). **[numerical]** With the same certificates this lowers the bound in `b` by up to 0.004 for J = 4 and by about 0.001 for J = 5.
5. **Periodic families [Lean].** For the orders 2, 3 and 4 the state is periodic and the certificates use all sites of a period: `(1,0)/2`, `(1,1)/2`, `(1,0)/3`, `(1,1)/3`, and for
   order 4 `(1,0)/4`, `(1,1)/4`, `(1,2)/4`. All other wave vectors of these orders are images under the point group (`cover4`). For order 4 the exact bound on `(n(0) - n(2))/4`
   replaces the pointwise certificate when the wave has a maximum near a lattice site (`pw4_exact`, `pw4_cov`).
6. **Intervals of the chemical potential [Lean].** Between two grid points `mu0 < mu1` the certificates are combined with the weights `(1-t)^2, t(1-t), t^2` (`quadF`). The ground-state
   form is affine in `mu`, so one additional "mixed" certificate per interval suffices, and the loss inside an interval is of second order in its length.

## 3. What a certificate is and how the kernel checks it

* Operators: words `O_i` in the creation and annihilation operators near the origin. The matrices `w(O_i* O_j)` and `w(O_i* [H - mu N, O_j])` are positive semidefinite, and the
  antisymmetric part of the second one vanishes (stationarity). Both are split into symmetry blocks.
* A certificate is a pair of positive semidefinite matrices `U U^T` with thin integer factors `U`, plus an integer antisymmetric matrix. The claim is an identity between linear
  combinations of *classes* of words (words modulo symmetry). The rounding residual is bounded by the sum of its absolute values, because every word has expectation at most 1.
* All checks are integer arithmetic evaluated by the kernel (`by decide +kernel`). There is no floating point and no `native_decide`.
* **Tables.** There is one product table per symmetry group: normal ordering and class of every product `O_i* O_j` of the largest operator set. Smaller sets use the table of the large
  one. A second, flattened form of the table lets the kernel accumulate all class coefficients in a few large integers (`flOkU_of`, `acc_sound`). Six to twelve matrices are
  evaluated in one pass, packed into the same integers (`accN2`, `chkN_sound`, `PsOk`).
* **Periodic states.** Words are grouped by equal value in the periodic state. Each group is checked once per family with explicit symmetries (`chkU`, `cov_of`, `group_val`), and a
  relation is compared group by group (`sum_bound`, `rel_val`).

### Main lemmas, all [Lean]

| statement | name |
|---|---|
| certificates for all chemical potentials imply the ceiling | `ceiling_ofH` |
| reduction from the charge weight on finite tori to amplitudes in a weak field | `field_of_amp`, `wbound_of_amp` |
| limits of ground states in a weak field are local ground states | `exists_lim`, `ALG.lim`, `lf_gs`, `FG.min` |
| range of the chemical potential, exclusion of its ends | `mu_range`, `ti_excl` |
| combination of three certificates on an interval | `quadF`, `node_int` |
| average of a polynomial in the cosine over the sites of a wave of order J | `avg_maj` |
| pointwise bound from polynomial majorants, full and restricted | `pwf_int`, `pc_core`; `pwg_intx`, `pcx_core` |
| order 4: pointwise certificate and exact periodic bound together | `pw4_exact`, `pw4_cov`, `cover4` |
| orders 2, 3, 4: bounds on density differences on an interval | `up_ints`, `lo_ints`, `df_ints` |
| order 3 from upper and lower density bounds | `q3_of`, `q3_of_up` |
| class tables, product tables and flattened tables are correct | `chkPg_sound`, `chkGg_sound`, `flOkU_of` |
| packed evaluation of several relations | `accN_dgt`, `chkN_sound`, `chkN_of2` |
| grouped class sums of periodic states | `cov_of`, `group_val`, `sum_bound`, `rel_val`, `mp_of` |

### The bounds of the final proof [Lean]

The table lists, for every interval of `mu`, the certified bound on the amplitude `r` with all rounding losses included. The theorem uses the common value `b = 0.1337`.
The letters name the operator sets. Their numbers of word classes are:

* full point group (D4: pointwise family and the `(1,1)` waves): A 253, B 1251, F1 5637
* reflections only (D2: the `(1,0)` waves and `(1,2)/4`): A 477, BH 2176, H3 7964, X5 12193

For `(1,0)/3` the set is H3 on [0.5, 2.5] and A elsewhere. For `(1,1)/3` it is B on [0.5, 2.25] and A elsewhere.

| wave vector / family | operator set: interval of mu: certified bound on the amplitude |
|---|---|
| pointwise, orders J >= 5 and part of J = 4 | A: [-0.5, 0]: 0.10815, A: [0, 0.5]: 0.13022, F1: [0.5, 1.25]: 0.13318, F1: [1.25, 1.5]: 0.13296, F1: [1.5, 1.75]: 0.13346, F1: [1.75, 2]: 0.13368, F1: [2, 2.5]: 0.13318, F1: [2.5, 3]: 0.12783, B: [3, 3.5]: 0.12932, A: [3.5, 4]: 0.12781, A: [4, 5]: 0.08032 |
| (1,0)/4, bound on (n(0)-n(2))/4 | BH: [0.5, 0.75]: 0.12236, BH: [0.75, 1]: 0.12485, BH: [1, 1.25]: 0.12464, BH: [1.25, 1.5]: 0.12293, BH: [1.5, 2.5]: 0.11933 |
| (1,2)/4, bound on (n(0)-n(2))/4 | A: [0.5, 1]: 0.11924, A: [1, 1.5]: 0.11860, A: [1.5, 2]: 0.11158, A: [2, 2.5]: 0.09981 |
| (1,1)/4, bound on (n(0)-n(2))/4 | B: [0.5, 1.5]: 0.12332, B: [1.5, 2.5]: 0.10997 |
| (1,0)/2 | A: [-0.5, 0]: 0.10650, A: [0, 0.5]: 0.12811, BH: [0.5, 1]: 0.13303, X5: [1, 1.375]: 0.13315, X5: [1.375, 1.5]: 0.13369, X5: [1.5, 1.75]: 0.13362, X5: [1.75, 2.5]: 0.13085, BH: [2.5, 3]: 0.12867, A: [3, 4]: 0.13312, A: [4, 5]: 0.07247 |
| (1,1)/2 | A: [-0.5, 0]: 0.09286, A: [0, 0.5]: 0.12276, B: [0.5, 1.75]: 0.12770, A: [1.75, 2]: 0.13193, A: [2, 3]: 0.12282, A: [3, 5]: 0.09227 |
| (1,0)/3 | [-0.5, 0]: 0.11245, [0, 0.5]: 0.12844 (from up 0.12918, down 0.25689), [0.5, 1]: 0.12689 (from up 0.13216, down 0.25370), [1, 1.5]: 0.13140 (from up 0.14776, down 0.26209), [1.5, 2.5]: 0.12857 (from up 0.16557, down 0.25318), [2.5, 3]: 0.12835 (from up 0.22019, down 0.22438), [3, 5]: 0.11502 (from up 0.21942, down 0.16954) |
| (1,1)/3 | [-0.5, 0]: 0.11873, [0, 0.5]: 0.12617 (from up 0.12892, down 0.25233), [0.5, 1]: 0.12823 (from up 0.13818, down 0.25620), [1, 1.5]: 0.13339 (from up 0.15750, down 0.26522), [1.5, 2.25]: 0.13278 (from up 0.18647, down 0.25698), [2.25, 2.5]: 0.13327 (from up 0.22360, down 0.23746), [2.5, 3]: 0.12864 (from up 0.23215, down 0.21210), [3, 5]: 0.11585 (from up 0.22446, down 0.16198) |

## 4. How the certificates were found [numerical, then certified]

A primal-dual interior-point solver written for this problem gives floating-point solutions (block arrow structure: one Schur complement per centre, coupled through few translation
classes). The solutions are polished to feasibility 1e-13 at their final rank, reduced in rank, and rounded column by column to 13 to 17 bits per entry. The factors are stored as
text in base 90. The numbers in the theorem are the certified ones.

## 5. Open gaps

* **The theorem is an upper bound only.** It does not say whether charge order exists. Numerical work finds filled stripes with a period of about eight sites as the lowest states at
  these parameters (Zheng et al., arXiv:1701.00054, and Qin et al., arXiv:1910.08931, both cited in the task). **[conjecture]** The true supremum is far below the certified ceiling.
* **L4 (`B <= 0.005`) was not reached.** **[numerical]** Doubling the number of word classes lowered `W` by about 5 to 7 percent in our experiments. At that rate this method would need
  far larger operator sets than fit into the limits. This is an extrapolation, not a proof.
* **The hardest case is the period-2 stripe `(1,0)/2` near `mu = 1.5`.** **[numerical]** The floating-point optimum of our largest operator set at `mu = 1.5` is `b = 0.13350`, almost
  the value in the theorem. The largest certified values of the families are close together: pointwise 0.13368, (1,0)/2 0.13369, (1,1)/2 0.13193, (1,0)/3 0.13140, (1,1)/3 0.13339. A real improvement therefore needs larger sets in several families at the same time.

## 6. A promising next step, found in the last half hour [numerical]

This is not part of the proof. The proof solves the two grid points of an interval first and the mixed certificate afterwards. It needs short intervals: ten intervals with 26 relations for the wave `(1,0)/2` alone.
A joint optimization of the three certificates for one common bound allows much longer intervals. A more general form also allows cross terms between the factors of the two ends,
`[[P0, X], [X^T, P1]] >= 0`.

Test with the small set A (477 word classes, D2) for the wave `(1,0)/2`. The largest bound found at a single point is 0.17146 (at `mu = 1.75`). At the ends of the first interval the single-point bounds are 0.1490 and 0.1328.

| interval of `mu` | joint, same form as in the proof | joint, with cross terms |
|---|---|---|
| [1, 3] | 0.171674 | 0.171466 |
| [0.5, 4] | 0.172148 | 0.171466 |
| [-0.5, 5] | 0.173436 | 0.171466 |

* With cross terms, one interval over the whole range costs nothing measurable in this test.
* In the form that the Lean engine already checks, one interval over the whole range costs 0.002 in `b`.
* Three relations instead of 26 per wave would free most of the text and kernel time for larger operator sets, which is what limits `B`.
* Not done: the test for the largest sets and for the pointwise family, polished and rounded joint certificates, and the Lean lemma for the cross terms. The joint problem has three times as many unknowns.

The code is `work/xterm/joint.py`, the logs are `work/xterm/j*.log`. As a check, an interval of length zero at `mu = 1.75` reproduces the single-point bound 0.171463.

Second test, with set B (1251 word classes, D4) for the wave `(1,1)/2`: one interval [-0.5, 5] gives 0.112448 with cross terms and 0.117990 without them. The largest bound
found at a single point is 0.111901 (at `mu = 1.125`). The proof uses six intervals for this wave, with bounds up to 0.13193.

## 7. Approaches that failed or gave little

All statements in this section are **[numerical]** unless marked otherwise.

Relaxation:

* Energy constraint: with the best numerical estimate of the ground-state energy as an upper bound, `W` dropped by only 0.3 percent.
* Spin reflection positivity of the modulated energy: useful only together with a nearly exact upper bound on the energy.
* SU(2) relations, extra stationarity relations `w([H, X]) = 0`, pair operators and even operators: below 0.5 percent each.
* A pseudospin double commutator: strong for long wavelengths, no gain at generic large `q` and for the orders 2 and 3.
* Relations between neighbouring sites through `(cos q1 + cos q2)/2`, and direction-resolved first harmonics in the pointwise family: little gain.
* Five-operator words: 0.3 to 1.7 percent for the stripes, less for the pointwise family.
* Certificates linear in the chemical potential: first-order loss inside an interval (`W` rises from 0.0246 to 0.0267 for length 0.25).
* Averaging the periodic states of order 2 and 4 over the full point group: only about 4 percent better than the pointwise family. The reflections alone (group D2) give much better
  values (order 4: 0.0144 instead of 0.0189 at `mu = 1.5`).
* Separate node certificates for every order: lower at a fixed `mu`, no gain for the maximum over `mu`.
* Selecting operators by the size of their dual weight, or one symmetry orbit at a time: the small weights matter in total (removing the 50 least important of 142 operators costs
  8 percent).
* Set B instead of the larger F1 in the pointwise family at `mu = 2.5`: `b = 0.143`.
* Order parameters tuned at one `mu` and reused far away: for set B at `mu = 3` this cost 0.012 in `b` (0.1356 instead of 0.1237).
* Tuning the order parameters separately for the three relations of an interval made the interval bound worse. With one common affine map per interval and order, the bound of set B on
  [3, 3.5] fell from 0.1343 to 0.1236.
* Extra grid points for period 2: 300 kB of text for 0.0002 in `b`. Moving two existing grid points, together with finer rounding of the period-2 and pointwise relations, gained
  0.0004 for about 100 kB.

Proof engineering:

* The first official check of the final proof (8 matrices per pass on the D2 table) stopped after 63 minutes at the memory limit of 30 GB. A pass that needs 22.6 GiB when compiled alone
  needs about 27 GiB inside the single file. With 6 matrices per pass the largest one needs about 19 GiB alone.
* The kernel hashes a big integer literal by its low 64 bits. Many large literals with equal low bits make its caches a linear search. A coverage check with a growing bit mask took 28 s
  for 4352 entries. A sum of powers of two with a count takes about 1 s.
* Comparing a relation class by class needs quadratic memory for the large tables (29 GB for one period-3 relation). The comparison by groups replaced it.
* `Elab.async` does not run kernel checks in parallel, so the proof has to fit twice into the time limit (elaboration and replay).
* Triangular factors: 12 to 15 percent fewer entries, but 10 to 25 percent more bits. Kronecker products for table rows: no gain.
* A single majorant for all orders J >= 4: 5 to 9 percent worse in `W` than one per order.
