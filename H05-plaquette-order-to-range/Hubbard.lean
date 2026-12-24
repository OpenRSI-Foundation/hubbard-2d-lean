import Mathlib.Algebra.Order.Star.Real
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Matrix.Symmetric
import Mathlib.Tactic.NormNum

/-!
Ground-state d-wave pair order in square-lattice Hubbard models.

All tori have side `4 * (m + 1)`. Hopping amplitudes and matrices are real.
Energies are in units of the nearest-neighbour hopping (inside a plaquette).
-/

namespace Hubbard

open scoped BigOperators Finset Matrix

/-- Annihilation of mode `i`, with the sign counting occupied modes of lower rank. -/
def annihilateEntry {ι : Type} [DecidableEq ι] (rank : ι → ℕ)
    (i : ι) (out input : Finset ι) : ℤ :=
  if i ∈ input ∧ out = input.erase i then
    (-1) ^ (input.filter (fun j => rank j < rank i)).card
  else 0

def side (m : ℕ) : ℕ := 4 * (m + 1)

abbrev Site (m : ℕ) := Fin (side m) × Fin (side m)
abbrev Mode (m : ℕ) := Site m × Fin 2
abbrev Occupation (m : ℕ) := Finset (Mode m)

def volume (m : ℕ) : ℕ := side m ^ 2

def modeRank {m : ℕ} (i : Mode m) : ℕ :=
  (i.1.1.val * side m + i.1.2.val) * 2 + i.2.val

def spinCount {m : ℕ} (s : Occupation m) (spin : Fin 2) : ℕ :=
  (s.filter (fun i => i.2 = spin)).card

/-- Configurations with exactly `N` particles of each spin. -/
abbrev Sector (m N : ℕ) :=
  {s : Occupation m // spinCount s 0 = N ∧ spinCount s 1 = N}

/-- Particles per spin at density 7/8, that is hole doping 1/8. The division is exact. -/
def eighthDoped (m : ℕ) : ℕ := 7 * (m + 1) ^ 2

/-- Particles per spin at density 3/4: one hole per plaquette on average. -/
def quarterDoped (m : ℕ) : ℕ := 6 * (m + 1) ^ 2

/-- Cyclic nearest neighbours on a ring of `side m` points. -/
def ringStep {m : ℕ} (i j : Fin (side m)) : Prop :=
  j.val = (i.val + 1) % side m ∨ i.val = (j.val + 1) % side m

instance {m : ℕ} (i j : Fin (side m)) : Decidable (ringStep i j) := by
  unfold ringStep; infer_instance

/-- The d-wave sign: `1` on horizontal bonds, `-1` on vertical bonds, `0` otherwise. -/
def bondSign {m : ℕ} (x y : Site m) : ℤ :=
  if ringStep x.1 y.1 ∧ x.2 = y.2 then 1
  else if ringStep x.2 y.2 ∧ x.1 = y.1 then -1
  else 0

/-- Both sites lie in the same 2 by 2 plaquette. -/
def samePlaquette {m : ℕ} (x y : Site m) : Prop :=
  x.1.val / 2 = y.1.val / 2 ∧ x.2.val / 2 = y.2.val / 2

instance {m : ℕ} (x y : Site m) : Decidable (samePlaquette x y) := by
  unfold samePlaquette; infer_instance

noncomputable section

def annihilate {m : ℕ} (i : Mode m) : Matrix (Occupation m) (Occupation m) ℝ :=
  fun out input => (annihilateEntry modeRank i out input : ℝ)

/-- Hopping amplitude: 1 inside plaquettes, `s` between them. `s = 1` is the uniform lattice. -/
def hopAmplitude {m : ℕ} (s : ℝ) (x y : Site m) : ℝ :=
  if bondSign x y = 0 then 0 else if samePlaquette x y then 1 else s

/-- `H = - ∑ hop (c†_x c_y) + U ∑ n↑ n↓` on the full Fock space. The first sum
runs over ordered pairs, so each undirected bond contributes both directions. -/
def fockHamiltonian (m : ℕ) (s U : ℝ) : Matrix (Occupation m) (Occupation m) ℝ :=
  (-∑ x : Site m, ∑ y : Site m, ∑ σ : Fin 2,
      hopAmplitude s x y • ((annihilate (x, σ)).transpose * annihilate (y, σ))) +
  U • Matrix.diagonal (fun c : Occupation m => ∑ x : Site m,
      if (x, (0 : Fin 2)) ∈ c ∧ (x, (1 : Fin 2)) ∈ c then (1 : ℝ) else 0)

/-- `Q = ∑ η_{xy} (c_{x↑} c_{y↓} - c_{x↓} c_{y↑})` over ordered neighbours. -/
def dWaveSum (m : ℕ) : Matrix (Occupation m) (Occupation m) ℝ :=
  ∑ x : Site m, ∑ y : Site m, (bondSign x y : ℝ) •
    (annihilate (x, 0) * annihilate (y, 1) - annihilate (x, 1) * annihilate (y, 0))

/-- The same sum restricted to bonds inside plaquettes. -/
def plaquetteDWaveSum (m : ℕ) : Matrix (Occupation m) (Occupation m) ℝ :=
  ∑ x : Site m, ∑ y : Site m, (if samePlaquette x y then (bondSign x y : ℝ) else 0) •
    (annihilate (x, 0) * annihilate (y, 1) - annihilate (x, 1) * annihilate (y, 0))

/-- Expectation of a full-Fock operator in a real vector supported on a sector. -/
def expectation {m N : ℕ} (A : Matrix (Occupation m) (Occupation m) ℝ)
    (ψ : Sector m N → ℝ) : ℝ :=
  ∑ a : Sector m N, ∑ b : Sector m N, ψ a * A a.val b.val * ψ b

/-- Normalized minimizers of the energy in the sector. Every one of them counts. -/
def IsGroundState {m N : ℕ} (s U : ℝ) (ψ : Sector m N → ℝ) : Prop :=
  (∑ a, ψ a ^ 2) = 1 ∧ ∀ φ : Sector m N → ℝ, (∑ a, φ a ^ 2) = 1 →
    expectation (fockHamiltonian m s U) ψ ≤ expectation (fockHamiltonian m s U) φ

/-- `P_L = L⁻⁴ ∑_{x,y} ⟨Δ_x† Δ_y⟩` with `Δ_x = (4√2)⁻¹ ∑_e η_e (c_{x↑}c_{x+e↓} - c_{x↓}c_{x+e↑})`. -/
def pairDensity {m N : ℕ} (ψ : Sector m N → ℝ) : ℝ :=
  expectation ((dWaveSum m).transpose * dWaveSum m) ψ / (32 * (volume m : ℝ) ^ 2)

/-- `M⁻⁴ ⟨(∑ B_P)† (∑ B_P)⟩` for `M = side / 2` plaquettes per direction.
`B_P` sums `η (c↑c↓ - c↓c↑)/√2` over the four undirected bonds of the plaquette. -/
def plaquettePairDensity {m N : ℕ} (ψ : Sector m N → ℝ) : ℝ :=
  expectation ((plaquetteDWaveSum m).transpose * plaquetteDWaveSum m) ψ /
    (8 * ((side m : ℝ) / 2) ^ 4)

/-- Long-range d-wave order in every ground state at doping 1/8, on all large tori. -/
def DWaveOrder (U : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
    ∀ ψ : Sector m (eighthDoped m) → ℝ, IsGroundState 1 U ψ → c ≤ pairDensity ψ

/-- Limiting ceiling `B` for the pair density of every ground state at doping 1/8. -/
def PairCeiling (U B : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
    ∀ ψ : Sector m (eighthDoped m) → ℝ, IsGroundState 1 U ψ → pairDensity ψ ≤ B + ε

/-- Absence of uniform long-range d-wave order at doping 1/8. -/
def NoDWaveOrder (U : ℝ) : Prop := PairCeiling U 0

/-- Order at doping 1/8 for all sufficiently weak repulsion. -/
def WeakCouplingOrder : Prop :=
  ∃ U₀ : ℝ, 0 < U₀ ∧ ∀ U : ℝ, 0 < U → U ≤ U₀ → DWaveOrder U

/-- Order in the plaquette Hubbard model at doping 1/4, for all weak links. -/
def PlaquetteOrder (U : ℝ) : Prop :=
  ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ s : ℝ, 0 < s → s ≤ s₀ →
    ∃ c : ℝ, 0 < c ∧ ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
      ∀ ψ : Sector m (quarterDoped m) → ℝ, IsGroundState s U ψ → c ≤ plaquettePairDensity ψ

/-- The weaker statement with the limits interchanged: weak links first, then volume. -/
def PlaquetteIteratedOrder (U : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
    ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ s : ℝ, 0 < s → s ≤ s₀ →
      ∀ ψ : Sector m (quarterDoped m) → ℝ, IsGroundState s U ψ → c ≤ plaquettePairDensity ψ

/-! ### Energy per site at doping 1/8 -/

/-- Energy per site on the uniform lattice. -/
def energyPerSite {m N : ℕ} (U : ℝ) (ψ : Sector m N → ℝ) : ℝ :=
  expectation (fockHamiltonian m 1 U) ψ / (volume m : ℝ)

/-- The limiting ground energy per site at doping 1/8 is at least `-A`. -/
def EnergyLowerBound (U A : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
    ∀ ψ : Sector m (eighthDoped m) → ℝ, IsGroundState 1 U ψ → -A - ε ≤ energyPerSite U ψ

/-- The limiting ground energy per site at doping 1/8 is at most `-A`. -/
def EnergyUpperBound (U A : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
    ∀ ψ : Sector m (eighthDoped m) → ℝ, IsGroundState 1 U ψ → energyPerSite U ψ ≤ -A + ε

/-! ### Charge order -/

/-- Number of electrons on the site `x`. -/
def siteCharge {m : ℕ} (c : Occupation m) (x : Site m) : ℝ :=
  (if (x, (0 : Fin 2)) ∈ c then 1 else 0) + (if (x, (1 : Fin 2)) ∈ c then 1 else 0)

/-- `2π (k₁ x₁ + k₂ x₂) / L`. -/
def wavePhase {m : ℕ} (k x : Site m) : ℝ :=
  2 * Real.pi * ((k.1.val * x.1.val + k.2.val * x.2.val : ℕ) : ℝ) / (side m : ℝ)

/-- `L⁻⁴ ⟨|∑ₓ e^{i k·x} nₓ|²⟩` for the wave vector `2π k / L`. -/
def chargeWeight {m N : ℕ} (k : Site m) (ψ : Sector m N → ℝ) : ℝ :=
  expectation (Matrix.diagonal (fun c : Occupation m =>
    (∑ x : Site m, Real.cos (wavePhase k x) * siteCharge c x) ^ 2 +
    (∑ x : Site m, Real.sin (wavePhase k x) * siteCharge c x) ^ 2)) ψ / (volume m : ℝ) ^ 2

/-- Limiting ceiling `B` for the charge weight at every nonzero wave vector, in every
ground state at doping 1/8. -/
def ChargeCeiling (U B : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
    ∀ ψ : Sector m (eighthDoped m) → ℝ, IsGroundState 1 U ψ →
      ∀ k : Site m, k.1.val + k.2.val ≠ 0 → chargeWeight k ψ ≤ B + ε

/-! ### Pseudospin -/

/-- `K = ∑ₓ (-1)^(x₁+x₂) c_{x↑} c_{x↓}`. -/
def etaSum (m : ℕ) : Matrix (Occupation m) (Occupation m) ℝ :=
  ∑ x : Site m, ((-1 : ℝ) ^ (x.1.val + x.2.val)) • (annihilate (x, 0) * annihilate (x, 1))

/-- On all large tori every ground state at doping 1/8 satisfies `‖K ψ‖² = 0`. -/
def MinimalPseudospinAt (U : ℝ) : Prop :=
  ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m → ∀ ψ : Sector m (eighthDoped m) → ℝ, IsGroundState 1 U ψ →
    expectation ((etaSum m).transpose * etaSum m) ψ = 0

/-- The same for every repulsion from `U₀` upwards. -/
def MinimalPseudospinFrom (U₀ : ℝ) : Prop := ∀ U : ℝ, U₀ ≤ U → MinimalPseudospinAt U

/-- The same for every positive repulsion. -/
def MinimalPseudospin : Prop := ∀ U : ℝ, 0 < U → MinimalPseudospinAt U

/-! ### Pair correlations at positive temperature -/

/-- Block of a full-Fock operator on the sector with `N` particles of each spin. -/
def sectorBlock (m N : ℕ) (A : Matrix (Occupation m) (Occupation m) ℝ) :
    Matrix (Sector m N) (Sector m N) ℝ :=
  A.submatrix Subtype.val Subtype.val

/-- `Tr (e^{-βH} A) / Tr e^{-βH}` in the sector, on the uniform lattice. -/
def thermalAverage (m N : ℕ) (U β : ℝ) (A : Matrix (Occupation m) (Occupation m) ℝ) : ℝ :=
  Matrix.trace (NormedSpace.exp ((-β) • sectorBlock m N (fockHamiltonian m 1 U)) *
      sectorBlock m N A) /
    Matrix.trace (NormedSpace.exp ((-β) • sectorBlock m N (fockHamiltonian m 1 U)))

/-- `D_x = ∑_y η_{xy} (c_{x↑} c_{y↓} - c_{x↓} c_{y↑})`, so that `dWaveSum = ∑ₓ D_x`. -/
def localPair {m : ℕ} (x : Site m) : Matrix (Occupation m) (Occupation m) ℝ :=
  ∑ y : Site m, (bondSign x y : ℝ) •
    (annihilate (x, 0) * annihilate (y, 1) - annihilate (x, 1) * annihilate (y, 0))

/-- Distance on a ring of `side m` points. -/
def ringDistance {m : ℕ} (i j : Fin (side m)) : ℕ :=
  let d := max i.val j.val - min i.val j.val
  min d (side m - d)

/-- Squared Euclidean distance on the torus. -/
def distanceSq {m : ℕ} (x y : Site m) : ℕ :=
  ringDistance x.1 y.1 ^ 2 + ringDistance x.2 y.2 ^ 2

/-- At every temperature `1/β ≥ T` the d-wave pair correlations at doping 1/8 are at most
`const * (1 + r²)^(-1/8)`, with one constant for all tori and all pairs of sites. -/
def PairDecayAbove (U T : ℝ) : Prop :=
  ∀ β : ℝ, 0 < β → β * T ≤ 1 → ∃ C : ℝ, ∀ m : ℕ, ∀ x y : Site m,
    |thermalAverage m (eighthDoped m) U β ((localPair x).transpose * localPair y)| ^ 8 *
      (1 + (distanceSq x y : ℝ)) ≤ C

/-! ### Weakly linked plaquettes -/

/-- Electrons in the plaquette `(a, b)`. -/
def plaquetteCharge {m : ℕ} (c : Occupation m) (a b : ℕ) : ℕ :=
  (c.filter (fun i => i.1.1.val / 2 = a ∧ i.1.2.val / 2 = b)).card

/-- Fraction of the plaquettes that hold neither two nor four electrons. -/
def unpairedFraction {m N : ℕ} (ψ : Sector m N → ℝ) : ℝ :=
  expectation (Matrix.diagonal (fun c : Occupation m =>
    ∑ a ∈ Finset.range (side m / 2), ∑ b ∈ Finset.range (side m / 2),
      if plaquetteCharge c a b = 2 ∨ plaquetteCharge c a b = 4 then (0 : ℝ) else 1)) ψ /
    ((side m : ℝ) / 2) ^ 2

/-- `2√2 B_P` for the plaquette `P = (a, b)`, with both indices taken modulo `side / 2`. -/
def plaquettePair (m a b : ℕ) : Matrix (Occupation m) (Occupation m) ℝ :=
  ∑ x : Site m, ∑ y : Site m,
    (if x.1.val / 2 = a % (side m / 2) ∧ x.2.val / 2 = b % (side m / 2) ∧ samePlaquette x y
      then (bondSign x y : ℝ) else 0) •
    (annihilate (x, 0) * annihilate (y, 1) - annihilate (x, 1) * annihilate (y, 0))

/-- Average of `⟨B_P† B_P'⟩` over the `2 M²` pairs of neighbouring plaquettes, `M = side / 2`. -/
def plaquetteCoherence {m N : ℕ} (ψ : Sector m N → ℝ) : ℝ :=
  expectation (∑ a ∈ Finset.range (side m / 2), ∑ b ∈ Finset.range (side m / 2),
      (plaquettePair m a b).transpose *
        (plaquettePair m (a + 1) b + plaquettePair m a (b + 1))) ψ /
    (16 * ((side m : ℝ) / 2) ^ 2)

/-- For weak links almost all plaquettes hold two or four electrons, uniformly in the volume. -/
def PlaquettePaired (U : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ s : ℝ, 0 < s → s ≤ s₀ →
    ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
      ∀ ψ : Sector m (quarterDoped m) → ℝ, IsGroundState s U ψ → unpairedFraction ψ ≤ ε

/-- For every fixed weak link, on all large tori, neighbouring plaquettes have d-wave pair
coherence at least `c` in every ground state at doping 1/4. -/
def PlaquetteCoherent (U c : ℝ) : Prop :=
  ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ s : ℝ, 0 < s → s ≤ s₀ →
    ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
      ∀ ψ : Sector m (quarterDoped m) → ℝ, IsGroundState s U ψ → c ≤ plaquetteCoherence ψ

/-- `2√2 ∑ B_P` over the `ℓ` by `ℓ` block of plaquettes with corner `(a, b)`, modulo `side / 2`. -/
def blockPair (m ℓ a b : ℕ) : Matrix (Occupation m) (Occupation m) ℝ :=
  ∑ i ∈ Finset.range ℓ, ∑ j ∈ Finset.range ℓ, plaquettePair m (a + i) (b + j)

/-- `ℓ⁻⁴ ⟨(∑ B_P)† (∑ B_P)⟩` with both sums over the same `ℓ` by `ℓ` block of plaquettes,
averaged over the `M²` positions of the block, `M = side / 2`. -/
def blockPairDensity {m N : ℕ} (ℓ : ℕ) (ψ : Sector m N → ℝ) : ℝ :=
  expectation (∑ a ∈ Finset.range (side m / 2), ∑ b ∈ Finset.range (side m / 2),
      (blockPair m ℓ a b).transpose * blockPair m ℓ a b) ψ /
    (8 * ((side m : ℝ) / 2) ^ 2 * (ℓ : ℝ) ^ 4)

/-- One constant `c` for blocks of every size `ℓ`: for weak links, with a range that may depend
on `ℓ`, every ground state on all large tori has block pair density at least `c`. -/
def PlaquetteOrderOnBlocks (U : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ ℓ : ℕ, 1 ≤ ℓ → ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ s : ℝ, 0 < s → s ≤ s₀ →
    ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
      ∀ ψ : Sector m (quarterDoped m) → ℝ, IsGroundState s U ψ → c ≤ blockPairDensity ℓ ψ

/-- The same at every fixed weak link for all blocks of size `ℓ ≤ s^(-a)` at once. -/
def PlaquetteOrderToRange (U a : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ s : ℝ, 0 < s → s ≤ s₀ →
    ∃ m₀ : ℕ, ∀ m : ℕ, m₀ ≤ m →
      ∀ ψ : Sector m (quarterDoped m) → ℝ, IsGroundState s U ψ →
        ∀ ℓ : ℕ, 1 ≤ ℓ → (ℓ : ℝ) * s ^ a ≤ 1 → c ≤ blockPairDensity ℓ ψ

end

/-- Finite check of the fermion sign convention. -/
def AnnihilationConvention : Prop :=
  annihilateEntry Fin.val (2 : Fin 4) ({0, 3} : Finset (Fin 4)) {0, 2, 3} = -1 ∧
  annihilateEntry Fin.val (2 : Fin 4) ({0, 3} : Finset (Fin 4)) {0, 3} = 0

end Hubbard
