import Mathlib.Algebra.Order.Star.Real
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

end

/-- Finite check of the fermion sign convention. -/
def AnnihilationConvention : Prop :=
  annihilateEntry Fin.val (2 : Fin 4) ({0, 3} : Finset (Fin 4)) {0, 2, 3} = -1 ∧
  annihilateEntry Fin.val (2 : Fin 4) ({0, 3} : Finset (Fin 4)) {0, 3} = 0

end Hubbard
