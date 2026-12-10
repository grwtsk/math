/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Combinatorics.Quiver.Path
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith

/-!
# Positive weights and strictly increasing height along typed paths

An actual quiver supplies the permitted edges and their typed finite paths.
Real edge scores produce strictly positive edge weights by exponentiation.
The path weight is the exponential of the sum of the scores; it is also the
product of those edge weights. Path composition adds scores and multiplies
weights. A separate strict height condition excludes nonempty directed cycles.

Uniform positive height gaps give quantitative length bounds. Strict increase
alone does not provide a uniform gap, termination, an undirected forest, or
positive definiteness of an associated matrix. Finite route-family sums below
concern only the supplied finite family. See the adjacent proof record.
-/

set_option autoImplicit false
noncomputable section

universe u v w

namespace GRWTSK.Combinatorics.PositiveHeightTraversal

open Quiver

variable {V : Type u} [Quiver.{v} V]

/-- T1. A real score is assigned only to an actual permitted typed edge. -/
abbrev EdgeScore := ∀ ⦃a b : V⦄, (a ⟶ b) → ℝ

/-- T2. The score of a finite path is the sum of its edge scores. -/
def pathScore (score : EdgeScore (V := V)) {a : V} : ∀ {b : V}, Path a b → ℝ
  | _, .nil => 0
  | _, .cons p e => pathScore score p + score e

/-- T3. An empty path has score zero. -/
@[simp] theorem pathScore_nil (score : EdgeScore (V := V)) (a : V) :
    pathScore score (Path.nil : Path a a) = 0 := rfl

/-- T4. Appending an edge adds its score. -/
@[simp] theorem pathScore_cons (score : EdgeScore (V := V)) {a b c : V}
    (p : Path a b) (e : b ⟶ c) :
    pathScore score (p.cons e) = pathScore score p + score e := rfl

/-- T5. Path composition adds the complete scores of the component paths. -/
theorem pathScore_comp (score : EdgeScore (V := V)) {a b c : V}
    (p : Path a b) (q : Path b c) :
    pathScore score (p.comp q) = pathScore score p + pathScore score q := by
  induction q with
  | nil => simp
  | cons q e ih => simp only [Path.comp_cons, pathScore_cons, ih, add_assoc]

/-- T6. Exponentiation constructs a strictly positive weight from any real path score. -/
def pathWeight (score : EdgeScore (V := V)) {a b : V} (p : Path a b) : ℝ :=
  Real.exp (pathScore score p)

/-- T7. The identity traversal has multiplicative weight one. -/
@[simp] theorem pathWeight_nil (score : EdgeScore (V := V)) (a : V) :
    pathWeight score (Path.nil : Path a a) = 1 := by
  simp [pathWeight]

/-- T8. Appending an edge multiplies by its strictly positive exponential weight. -/
theorem pathWeight_cons (score : EdgeScore (V := V)) {a b c : V}
    (p : Path a b) (e : b ⟶ c) :
    pathWeight score (p.cons e) = pathWeight score p * Real.exp (score e) := by
  simp only [pathWeight, pathScore_cons, Real.exp_add]

/-- T9. A single edge has exactly the prescribed exponential weight. -/
@[simp] theorem pathWeight_toPath (score : EdgeScore (V := V)) {a b : V}
    (e : a ⟶ b) : pathWeight score e.toPath = Real.exp (score e) := by
  simp [Hom.toPath, pathWeight_cons]

/-- T10. Every finite permitted path has strictly positive weight. -/
theorem pathWeight_pos (score : EdgeScore (V := V)) {a b : V} (p : Path a b) :
    0 < pathWeight score p := Real.exp_pos _

/-- T11. No finite permitted path receives weight zero. -/
theorem pathWeight_ne_zero (score : EdgeScore (V := V)) {a b : V} (p : Path a b) :
    pathWeight score p ≠ 0 := ne_of_gt (pathWeight_pos score p)

/-- T12. Composition of permitted traversals multiplies their exact weights. -/
theorem pathWeight_comp (score : EdgeScore (V := V)) {a b c : V}
    (p : Path a b) (q : Path b c) :
    pathWeight score (p.comp q) = pathWeight score p * pathWeight score q := by
  simp only [pathWeight, pathScore_comp, Real.exp_add]

/-- T13. Strict height increase is a condition on every actual permitted edge. -/
def HeightIncreasing (H : V → ℝ) : Prop :=
  ∀ ⦃a b : V⦄, (a ⟶ b) → H a < H b

/-- T14. Every finite permitted path is weakly increasing in height, including the empty path. -/
theorem height_le (H : V → ℝ) (hH : HeightIncreasing H) {a b : V} (p : Path a b) :
    H a ≤ H b := by
  induction p with
  | nil => exact le_rfl
  | cons p e ih => exact le_trans ih (hH e).le

/-- T15. Every nonempty permitted path strictly increases height. -/
theorem height_lt_of_length_pos (H : V → ℝ) (hH : HeightIncreasing H)
    {a b : V} (p : Path a b) (hp : 0 < p.length) : H a < H b := by
  cases p with
  | nil => simp at hp
  | cons p e => exact lt_of_le_of_lt (height_le H hH p) (hH e)

/-- T16. A nonempty strictly increasing path cannot return to the same vertex. -/
theorem endpoints_ne_of_length_pos (H : V → ℝ) (hH : HeightIncreasing H)
    {a b : V} (p : Path a b) (hp : 0 < p.length) : a ≠ b := by
  intro hab
  subst b
  exact (lt_irrefl (H a)) (height_lt_of_length_pos H hH p hp)

/-- T17. Every closed path in a strictly height-increasing quiver has length zero. -/
theorem closedPath_length_zero (H : V → ℝ) (hH : HeightIncreasing H)
    {a : V} (p : Path a a) : p.length = 0 := by
  by_contra h
  exact endpoints_ne_of_length_pos H hH p (Nat.pos_of_ne_zero h) rfl

/-- T18. The only closed path in the permitted quiver is its empty identity path. -/
theorem closedPath_eq_nil (H : V → ℝ) (hH : HeightIncreasing H)
    {a : V} (p : Path a a) : p = Path.nil :=
  p.eq_nil_of_length_zero (closedPath_length_zero H hH p)

/-- T19. A uniform edge gap accumulates once per edge along a finite path. -/
theorem gap_mul_length_le (H : V → ℝ) (δ : ℝ)
    (hgap : ∀ ⦃a b : V⦄, (a ⟶ b) → δ ≤ H b - H a)
    {a b : V} (p : Path a b) : δ * (p.length : ℝ) ≤ H b - H a := by
  induction p with
  | nil => simp
  | cons p e ih =>
    have he := hgap e
    simp only [Path.length_cons, Nat.cast_add, Nat.cast_one]
    nlinarith

/-- T20. A strictly positive uniform gap bounds path length by the available height difference. -/
theorem length_le_height_gap (H : V → ℝ) (δ : ℝ) (hδ : 0 < δ)
    (hgap : ∀ ⦃a b : V⦄, (a ⟶ b) → δ ≤ H b - H a)
    {a b : V} (p : Path a b) : (p.length : ℝ) ≤ (H b - H a) / δ := by
  apply (le_div_iff₀ hδ).2
  simpa only [mul_comm] using gap_mul_length_le H δ hgap p

/-- T21. A positive uniform gap also supplies the strict per-edge height condition. -/
theorem heightIncreasing_of_gap (H : V → ℝ) (δ : ℝ) (hδ : 0 < δ)
    (hgap : ∀ ⦃a b : V⦄, (a ⟶ b) → δ ≤ H b - H a) : HeightIncreasing H := by
  intro a b e
  have he := hgap e
  linarith

/-- T22. Lower and upper endpoint heights give an explicit uniform path-length bound. -/
theorem length_le_of_height_bounds (H : V → ℝ) (δ : ℝ) (hδ : 0 < δ)
    (hgap : ∀ ⦃a b : V⦄, (a ⟶ b) → δ ≤ H b - H a)
    {a b : V} (p : Path a b) (L U : ℝ) (hL : L ≤ H a) (hU : H b ≤ U) :
    (p.length : ℝ) ≤ (U - L) / δ := by
  apply (le_div_iff₀ hδ).2
  have hpath := gap_mul_length_le H δ hgap p
  nlinarith

/-- T23. The mass of a specified finite indexed family is the sum of its path weights. -/
def routeMass {ι : Type w} (score : EdgeScore (V := V)) {a b : V}
    (paths : ι → Path a b) (s : Finset ι) : ℝ :=
  ∑ i ∈ s, pathWeight score (paths i)

/-- T24. A specified finite route family has nonnegative total weight. -/
theorem routeMass_nonneg {ι : Type w} (score : EdgeScore (V := V)) {a b : V}
    (paths : ι → Path a b) (s : Finset ι) : 0 ≤ routeMass score paths s :=
  Finset.sum_nonneg fun i _ => (pathWeight_pos score (paths i)).le

/-- T25. Its total weight is strictly positive exactly when that finite family is nonempty. -/
theorem routeMass_pos_iff {ι : Type w} (score : EdgeScore (V := V)) {a b : V}
    (paths : ι → Path a b) (s : Finset ι) :
    0 < routeMass score paths s ↔ s.Nonempty := by
  rw [routeMass, Finset.sum_pos_iff_of_nonneg (fun i _ => (pathWeight_pos score (paths i)).le)]
  constructor
  · rintro ⟨i, hi, _⟩
    exact ⟨i, hi⟩
  · rintro ⟨i, hi⟩
    exact ⟨i, hi, pathWeight_pos score (paths i)⟩

/-- T26. Zero total weight occurs exactly for an empty supplied finite family. -/
theorem routeMass_eq_zero_iff {ι : Type w} (score : EdgeScore (V := V)) {a b : V}
    (paths : ι → Path a b) (s : Finset ι) :
    routeMass score paths s = 0 ↔ s = ∅ := by
  constructor
  · intro hzero
    by_contra hne
    exact (ne_of_gt ((routeMass_pos_iff score paths s).2 (Finset.nonempty_iff_ne_empty.2 hne))) hzero
  · intro h
    subst s
    simp [routeMass]

end GRWTSK.Combinatorics.PositiveHeightTraversal
