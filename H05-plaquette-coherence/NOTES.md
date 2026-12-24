# Notes: d-wave pair coherence between weakly linked plaquettes

Target: `Hubbard.PlaquetteCoherent (1 : ℝ) (4 / 5 : ℝ)`, that is U = 1 and c = 4/5 (`submission.json`: mode `coherent`).

Official checker on 2026-12-22, 19:59 EST: valid, milestone L4, score 100.0; 634 s, peak memory 17.3 GB.

Status labels: **[Lean]** proved in Lean (axioms `propext`, `Quot.sound`, `Classical.choice` only), **[paper]** proved on
paper only, **[num]** floating-point number, not certified, **[conj]** conjectured.

## Structure of the proof

Notation: M = L/2 plaquettes per direction, |links| = 2M², links have strength s. A plaquette with 4 (2) electrons is a spin
up (down). X = sum over links of ⟨S⁺S⁻ + S⁻S⁺⟩, Z = sum over links of ⟨σσ'⟩/2.

1. **Volume-uniform second-order perturbation theory** [Lean] `PlaqCoh.Gas.main` (modules GasA to GasD, Gas).
   Abstract setting: cells with energies ε ≥ 0 (gap γ above the unexcited states), symmetric hoppings V_l of norm ≤ v across links,
   which excite both endpoints or act on excited cells, commute when the links are disjoint, on a graph of bounded degree.
   Then there is C = C(γ, v), independent of the volume, so that for every s > 0 and every ground state f of H₀ + s ∑ V_l in an
   invariant sector, and every unit vector Φ of the sector without excitations,
   - number of excited cells: N(f) ≤ C s² |links|,
   - second-order forms: ∑_l S_l(f) ≤ ∑_l S_l(Φ) + C s |links|.
   Ingredients, each in Lean: `N_le` (N ≤ 36 v (v+1) t² |links| / γ²), `lower` (localised completing of the square:
   E(t) ≥ t² ∑ S_l(f) − 40 v t N(f)), `hop_le` (from ⟨f, [H_t, T_l] f⟩ = 0 with the first-order generator T_l:
   ⟨V⟩ ≤ 2 t ∑ S_l(f) + O(t² |links|)), `gronwall` (the two together give E'(t) ≤ 2 E(t)/t + K t² |links|, so E(t)/t² grows
   at most like K t |links| from its limit t → 0), `trial` (the limit t → 0 at fixed volume, from the first-order trial state).
   No cluster expansion and no exponentials are needed.
2. **From the Hubbard model to the gas** [Lean] `exists_labelBasis`, `labGas_good`, `labGas_sector`, `ground_transfer`.
   One-plaquette eigenbasis with definite particle numbers; the inter-plaquette hopping with its fermionic strings on all
   states (also odd ones) becomes a sum of link operators that satisfy the axioms of step 1; `plaquetteCoherence` becomes a sum
   over links.
3. **Second order as a spin model** [Lean] `S_lower`, `S_trial`: ∑ S_l(f) ≥ T X(f) + (V/2) Z(f) + const·M² − C N(f), with equality
   for product states, where T = smT < 0 and V = smV are the second-order matrix elements; anisotropy Δ = −V/(2T).
4. **Certified data at U = 1** [Lean] `data_one` (modules DataA, DataB): T < 0, 0 ≤ V ≤ −2·(99/100)·T, and
   (2√2 ⟨2|B|4⟩)² ≥ 144/5. Enclosures: T = −27.224818127881 ± 1e−9, V = 53.682307523461 ± 1e−9, so Δ = 0.98590...
5. **Two anisotropies instead of a sharp energy bound** [Lean] `final_exchange`, `spin_lower`, `XS_lower`. Let w be a ground state
   of the XXZ model at Δ' = 999/1000 > Δ, with X', Z'. Step 1 with Φ = w gives −X + ΔZ ≤ −X' + ΔZ' + O(s M²), and the variational
   principle at Δ' gives −X + Δ'Z ≥ −X' + Δ'Z'. Eliminating Z: X ≥ X' − O(s M²)/(Δ' − Δ). Reflection positivity (seed: `ground_zy`,
   `ground_xy`) gives |Z'| ≤ X'/2, so with the certified upper bound −1.33705 M² for the Heisenberg energy (seed: `energy_ceiling'`)
   X' ≥ 0.89 M² − O(M).
6. **Coherence** [Lean] `coh_lower`, `final_coherence`, `coherent_one`: plaquetteCoherence ≥ (2√2⟨2|B|4⟩)² X/(32 M²) − O(s), so it is
   at least (28.8/32)·0.889 − small > 4/5 for small s and M ≥ M₀.

Parts taken from the supplied file `plaquette.lean`: definitions, Fock-space transport `B`, product-state lemmas `D1`, `D2`,
the spin-model modules F, G, H1, I (Perron-Frobenius, reflection positivity) and the energy ceiling (JA, KA1, KA2, N, NA).
The data modules follow the seed's method (integer tables, `decide +kernel`) with tables regenerated at U = 1.

## What the argument gives beyond the submitted statement

- [paper] The same argument gives every c < (2√2⟨2|B|4⟩)² · (2/3) · 1.33705 / 32, which is about 0.870 at U = 1. In general it works
  at every U where the local ground states of 2 and 4 electrons are degenerate below the other states after a shift by the chemical
  potential and Δ(U) < 1.
- In the Lean proof of `coherent_one` the threshold m₀ does not depend on s; this is not stated as a separate theorem.
- [num] Δ(U) = 0.989, 0.987, 0.986, 0.993 at U = 0.5, 0.75, 1, 2; Δ reaches 1 at U = 2.6347... and is larger than 1 just above.
  (2√2⟨2|B|4⟩)² = 31.249 at U = 1.

## Approaches considered and dropped

- Unitary dressing e^{sT} with bounds on multiple commutators, finite-depth circuits, cluster expansions [paper, not carried out]:
  they need locality bounds for exponentials; the differential inequality in step 1 avoids them.
- Block product trial states and isolated-dimer trial states for the energy comparison [paper, not carried out]: they lose a fixed
  fraction of the energy.
- Direct lower bounds for the XXZ energy at Δ ≈ 0.986 [num]: they would need a relative accuracy of about 0.1 %; the comparison of two
  anisotropies in step 5 avoids every lower bound for the energy.
- The supplied data at U = 2.6347...: the argument would work there too (1 − Δ is about 3e−12, so s₀ would be tiny), but the pair amplitude
  is smaller and gives only c = 0.798 with the certified energy ceiling, and 0.799 with the literature value of the Heisenberg energy [num].
  This is why new data at U = 1 were needed.
- A first version of the interface used 0.891 M² for the exchange energy X'. The certified ceiling gives only 0.890997 M²; the constant is
  now 0.89 [Lean].

## Open

- Nothing is open for the submitted statement.
- Not covered by this argument: c above about 0.87, and couplings with Δ(U) ≥ 1. Long-range order at fixed s is a different and stronger
  statement; it is not claimed.
