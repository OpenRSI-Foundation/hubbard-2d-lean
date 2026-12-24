# Notes: certified upper bound for the Hubbard model at U = 8, doping 1/8

**Result (checked by `check.py`: valid, milestone L4, score 100):** `hubbard_energy_upper_bound : Hubbard.EnergyUpperBound (8 : ℝ) (3606723 / 5000000 : ℝ)`,
that is, limsup e_L ≤ −0.7213446.

Marks used below: **[L]** proved in Lean in `Solution.lean`, **[P]** proved on paper only, **[C]** conjectured or floating-point numbers only.

## 1. The trial state

1. The torus is covered by open strips of 4 rows and 2L columns, L = 2404 (8 L sites each). Every second row of strips has the two spin directions
   exchanged. Larger tori need no new data: the side is a multiple of 2L and of 8, and only tori of this kind are needed because the limit of e_L exists. **[L]**
2. A strip carries a matrix product state with exact particle numbers N↑ = N↓ = 7L/2. It is the product of two halves; the right half is the image of the left half
   under the rotation by 180 degrees. The tensors carry labels (N↑, N↓). **[L]**
3. The chain of a half has h = 4L = 16 n + 16 sites: a left end of 8 sites, n = 600 copies of one cell of 16 sites (4 columns, 7 + 7 electrons), and a right end of
   8 sites. **[L]** The physical picture: stripes parallel to the strips, one per 4 rows. The antiferromagnetic order changes its sign between the second and the third row of
   every strip, where the hole density is larger. **[C]** (picture only, not used in the proof)
4. On every vertical bond between two strips acts a real orthogonal two-site gate that conserves both particle numbers. The gates act on disjoint pairs.
   Their entries are rational numbers; orthogonality and charge conservation are checked for them in Lean. **[L]** (The numbers were made from rational quaternions; the proof does not use this.)

## 2. Structure of the Lean proof (all **[L]**)

| Module | Content | Main statements |
| --- | --- | --- |
| `Base` | copied from the seed `eighth.lean`: Fock space, annihilation operators, convergence of the energy density | `energyDensity_tendsto` |
| `Asm` | trial states with energy ≤ −A per site on arbitrarily large tori imply the bound | `upper_of_trial` |
| `OpDef`, `OpAlg`, `OpEnv` | matrix product operators that create a strip from the vacuum; charge, locality; every one-site and two-site expectation value is a finite contraction | `phi_Z`, `phi_S`, `phi_P`, `phi_X` |
| `ProdSt`, `Gate`, `Flip` | product of commuting strip operators; layer of disjoint gates; exchange of the spin directions on a set of sites | `flip_product`, `flip_layer` |
| `EnDef`, `GeoA`, `Geo`, `EnVal` | tiling of the torus, all bonds, the energy `Ecl` of one strip as a finite formula | `env_state`, `geo_final` |
| `Err`, `Err2` | errors of a contraction with rounded tables; the bound grows linearly with the length because all errors are measured relative to the norm environment | `err2_Z`, `err2_S`, `err2_P`, `err2_X` |
| `KerDef`, `KerLong` | the contraction with integers: a matrix is one natural number, a matrix product is a few multiplications of natural numbers | definitions only |
| `KerSem`, `KerA`, `KerB1`, `KerB2`, `KerC` | the integer programs compute the contractions up to the stated error | `ker_wts`, `ker_run`, `ker_crs` |
| `Sym`, `EfDef`, `Ef1`, `Ef2` | symmetries; the energy as an inequality between integers | `cert_bound` |
| `KerPer` | a chain with a repeated cell needs checks only for 32 classes of sites and 9 classes of columns | `PD.Ok.ok`, `PD.Cert.cert`, `PD.bound` |
| data parts | tensors, tables, `decide +kernel` checks, final inequality | `Xok`, `heps`, `crt`, `bound` |

Three technical points matter for the running time. (1) The checker writes every number in decimal with quadratic cost, so all literals are at most a few thousand digits long; larger tables are joined or
unpacked when they are used. (2) Several contractions share one theorem, so that the kernel computes the common tables only once.
(3) All tables are declared `noncomputable`, so that no C code is written for them.

Every numerical statement is checked by the kernel in exact arithmetic: the contractions with integers (`decide +kernel`), the last rational inequalities with `norm_num`. There is no floating-point number in
the proof.

### Error budget
Environments have 61-bit digits (59 fractional bits), tensors of the cell 12 fractional bits, the two junction tensors 42 bits. The tables of the cell repeat only up to small
tolerances (sum over the whole chain: 467712 units of the last digit), which enter the error. Total error of the contraction values: at most 5.7·10⁻⁹. **[L]**
This error lowers the certified A by about 5·10⁻⁶, and the finite length of the strips costs about 1.4·10⁻⁴ compared with an infinite strip. **[C]** (floating-point comparison)

## 3. Numbers that are not part of the proof **[C]**

| State | Energy per site (floating point) |
| --- | --- |
| stripes across the strips, 4×16 strips, bond dimension 400 | −0.70586 |
| stripes across the strips, 4×32 strips, bond dimension 400 | −0.71275 |
| stripes along the strips with spin exchange, 4×32 strips, bond dimension 400 | −0.71547 |
| the same, infinitely long strips, bond dimension 292 / 394 | −0.72149 / −0.72371 |

Conjecture: with a bond dimension of 400 the same proof gives A ≈ 0.7235, and larger bond dimensions give more. The limit of this family (strips of width 4, one layer of
two-site gates) is not known; published numerical estimates of the energy are −0.755 to −0.77.

## 4. Open gaps
There is no gap in the proof of the stated bound. Open: a better constant (wider strips, a second layer of gates, larger bond dimension).

## 5. Approaches that failed or were dropped
- Bare clusters without gates: −0.63 to −0.66, because the bonds between the strips contribute nothing. **[C]**
- Hartree-Fock stripes: −0.588. **[C]**
- 4×8 strips with gates, bond dimension 400: −0.6918, too short. **[C]**
- Strips of width 5 (−0.679) and 6 (−0.678) with bond dimension up to 300: worse than width 4. **[C]**
- Alternating doped and undoped strips: −0.683. **[C]**
- Gates on three or four sites between the strips: gain below 0.005 at a much higher cost. **[C]**
- Shifting or rotating every second row of strips for the stripes across the strips: no gain. **[C]**
- The first error bound (`Err`, still in the file) contains a factor that grows exponentially with the length of the chain, so it was of no use for chains of thousands of sites. Replaced by `Err2`, which is linear in the
  length. **[L]** for both bounds.
- Tables of the cell that repeat exactly in integers: in my attempts the iteration with rounding never settled, the last few digits kept moving. I did not show that such tables cannot exist; the proof uses
  tolerances instead. **[C]**
- Evaluation of every copy of the cell separately: too slow and too large (limit of 1 GiB for the compiled file).
- Tables stored as single literals of up to 214000 decimal digits: the file compiles, but the export in the checker wrote only about 30 kB/s (stopped, estimated at several hours).
- Tables as ordinary definitions: `lake build` also writes C code for them, again with all digits in decimal. A first official check was stopped after 35 minutes, 23 of them in this step. All tables are now `noncomputable def`.
- Asynchronous elaboration of the kernel checks: the memory is not reused between theorems (65 GB); switched off in the data parts.
