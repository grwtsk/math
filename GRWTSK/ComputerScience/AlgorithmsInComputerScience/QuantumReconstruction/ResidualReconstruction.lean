/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Topology.MetricSpace.Isometry
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Lean.Elab.Tactic.Omega
import Mathlib.Tactic.Ring

/-!
# Finite residual reconstruction

This file proves the error propagation and elementary width bookkeeping used by
the finite reconstruction discussion. A finite horizon is fixed explicitly; only
the transitions below that horizon are assumed to satisfy their equations.

The updates may be arbitrary nonexpansive maps of a pseudometric space. Unitary
evolution is covered when supplied with its isometry property. The observation
map must be supplied with a quantitative continuity bound. Neither efficient
construction of the reconstructed states, a geometric compiler, nor a complexity
class collapse follows from these estimates.
-/

open scoped BigOperators

namespace GRWTSK.QuantumReconstruction

section ResidualPropagation

variable {X : Type*} [PseudoMetricSpace X]

/-- Squared distance after a nonexpansive measurement map has observation
constant two on the closed unit ball. For a normed state space with origin zero
and an orthogonal projection fixing zero, this is the usual squared projected
norm probability estimate. The proof only needs the metric hypotheses below. -/
theorem squared_distance_observation_bound
    {Y : Type*} [PseudoMetricSpace Y]
    (measure : X → Y) (origin u v : X)
    (hmeasure : ∀ a b, dist (measure a) (measure b) ≤ dist a b)
    (hu : dist u origin ≤ 1) (hv : dist v origin ≤ 1) :
    |dist (measure u) (measure origin) ^ 2 -
      dist (measure v) (measure origin) ^ 2| ≤ 2 * dist u v := by
  let a := dist (measure u) (measure origin)
  let b := dist (measure v) (measure origin)
  have ha : 0 ≤ a := dist_nonneg
  have hb : 0 ≤ b := dist_nonneg
  have haupper : a ≤ 1 := (hmeasure u origin).trans hu
  have hbupper : b ≤ 1 := (hmeasure v origin).trans hv
  have hab : |a - b| ≤ dist u v :=
    (abs_dist_sub_le (measure u) (measure v) (measure origin)).trans (hmeasure u v)
  change |a ^ 2 - b ^ 2| ≤ 2 * dist u v
  calc
    |a ^ 2 - b ^ 2| = |a - b| * (a + b) := by
      rw [show a ^ 2 - b ^ 2 = (a - b) * (a + b) by ring,
        abs_mul, abs_of_nonneg (add_nonneg ha hb)]
    _ ≤ dist u v * 2 :=
      mul_le_mul hab (by linarith) (add_nonneg ha hb) dist_nonneg
    _ = 2 * dist u v := mul_comm _ _

/-- A finite sequence of local residual bounds accumulates additively under
nonexpansive updates. The initial reconstruction error is retained explicitly. -/
theorem residual_distance_bound
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, ∀ u v,
      dist (update i u) (update i v) ≤ dist u v)
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i) :
    dist (reconstructed m) (exact m) ≤
      dist (reconstructed 0) (exact 0) + ∑ i ∈ Finset.range m, error i := by
  have hprefix : ∀ k, k ≤ m →
      dist (reconstructed k) (exact k) ≤
        dist (reconstructed 0) (exact 0) + ∑ i ∈ Finset.range k, error i := by
    intro k
    induction k with
    | zero =>
        intro _
        simp
    | succ k ih =>
        intro hkm
        have hklt : k < m := by omega
        have hk : k ≤ m := by omega
        calc
          dist (reconstructed (k + 1)) (exact (k + 1)) =
              dist (reconstructed (k + 1)) (update k (exact k)) := by
                rw [hexact k hklt]
          _ ≤ dist (reconstructed (k + 1)) (update k (reconstructed k)) +
              dist (update k (reconstructed k)) (update k (exact k)) :=
                dist_triangle _ _ _
          _ ≤ error k + dist (reconstructed k) (exact k) :=
                add_le_add (hresidual k hklt) (hupdate k hklt _ _)
          _ ≤ error k +
              (dist (reconstructed 0) (exact 0) + ∑ i ∈ Finset.range k, error i) :=
                add_le_add le_rfl (ih hk)
          _ = dist (reconstructed 0) (exact 0) +
              ∑ i ∈ Finset.range (k + 1), error i := by
                rw [Finset.sum_range_succ]
                ring
  exact hprefix m le_rfl

/-- Exact agreement at time zero removes the initial-error term. -/
theorem residual_distance_bound_of_initial_eq
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ)
    (hinitial : reconstructed 0 = exact 0)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, ∀ u v,
      dist (update i u) (update i v) ≤ dist u v)
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i) :
    dist (reconstructed m) (exact m) ≤ ∑ i ∈ Finset.range m, error i := by
  simpa [hinitial] using
    residual_distance_bound m update exact reconstructed error hexact hupdate hresidual

/-- Isometric transitions, including unitary transitions once represented as
isometries, satisfy the same reconstruction estimate. -/
theorem residual_distance_bound_of_isometry
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ)
    (hinitial : reconstructed 0 = exact 0)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, Isometry (update i))
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i) :
    dist (reconstructed m) (exact m) ≤ ∑ i ∈ Finset.range m, error i := by
  apply residual_distance_bound_of_initial_eq m update exact reconstructed error
    hinitial hexact _ hresidual
  intro i hi u v
  exact le_of_eq ((hupdate i hi).dist_eq u v)

/-- A squared projected-distance measurement inherits twice the total residual
budget, provided both final states lie in the source unit ball. No assumption of
global Lipschitz continuity for a quadratic observation is needed. -/
theorem measurement_probability_error_bound
    {Y : Type*} [PseudoMetricSpace Y]
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ) (measure : X → Y) (origin : X)
    (hinitial : reconstructed 0 = exact 0)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, ∀ u v,
      dist (update i u) (update i v) ≤ dist u v)
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i)
    (hmeasure : ∀ u v, dist (measure u) (measure v) ≤ dist u v)
    (hreconstructed : dist (reconstructed m) origin ≤ 1)
    (hfinal : dist (exact m) origin ≤ 1) :
    |dist (measure (reconstructed m)) (measure origin) ^ 2 -
      dist (measure (exact m)) (measure origin) ^ 2| ≤
      2 * ∑ i ∈ Finset.range m, error i := by
  exact (squared_distance_observation_bound measure origin
    (reconstructed m) (exact m) hmeasure hreconstructed hfinal).trans
      (mul_le_mul_of_nonneg_left
        (residual_distance_bound_of_initial_eq m update exact reconstructed error
          hinitial hexact hupdate hresidual) (by norm_num))

/-- A quantitative observation bound transfers the accumulated state error to
an observable. The continuity constant is an explicit source condition. -/
theorem observable_error_bound
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ) (observe : X → ℝ) (constant : ℝ)
    (hconstant : 0 ≤ constant)
    (hinitial : reconstructed 0 = exact 0)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, ∀ u v,
      dist (update i u) (update i v) ≤ dist u v)
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i)
    (hobserve : ∀ u v, |observe u - observe v| ≤ constant * dist u v) :
    |observe (reconstructed m) - observe (exact m)| ≤
      constant * ∑ i ∈ Finset.range m, error i := by
  exact (hobserve _ _).trans
    (mul_le_mul_of_nonneg_left
      (residual_distance_bound_of_initial_eq m update exact reconstructed error
        hinitial hexact hupdate hresidual) hconstant)

/-- Evaluating the observation approximately incurs its own additive error.
This theorem does not silently assume exact final expectation evaluation. -/
theorem reported_observable_error_bound
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ) (observe : X → ℝ) (constant reported evaluationError : ℝ)
    (hconstant : 0 ≤ constant)
    (hinitial : reconstructed 0 = exact 0)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, ∀ u v,
      dist (update i u) (update i v) ≤ dist u v)
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i)
    (hobserve : ∀ u v, |observe u - observe v| ≤ constant * dist u v)
    (hevaluation : |reported - observe (reconstructed m)| ≤ evaluationError) :
    |reported - observe (exact m)| ≤
      evaluationError + constant * ∑ i ∈ Finset.range m, error i := by
  calc
    |reported - observe (exact m)| =
        |(reported - observe (reconstructed m)) +
          (observe (reconstructed m) - observe (exact m))| := by
            congr 1
            ring
    _ ≤ |reported - observe (reconstructed m)| +
        |observe (reconstructed m) - observe (exact m)| := abs_add_le _ _
    _ ≤ evaluationError + constant * ∑ i ∈ Finset.range m, error i :=
        add_le_add hevaluation
          (observable_error_bound m update exact reconstructed error observe constant
            hconstant hinitial hexact hupdate hresidual hobserve)

/-- The budget `sum error ≤ 1/64` gives observable error at most `1/32`
when the supplied observation bound has constant two. -/
theorem observable_error_one_thirty_second
    (m : ℕ) (update : ℕ → X → X) (exact reconstructed : ℕ → X)
    (error : ℕ → ℝ) (observe : X → ℝ)
    (hinitial : reconstructed 0 = exact 0)
    (hexact : ∀ i < m, exact (i + 1) = update i (exact i))
    (hupdate : ∀ i < m, ∀ u v,
      dist (update i u) (update i v) ≤ dist u v)
    (hresidual : ∀ i < m,
      dist (reconstructed (i + 1)) (update i (reconstructed i)) ≤ error i)
    (hobserve : ∀ u v, |observe u - observe v| ≤ 2 * dist u v)
    (hbudget : ∑ i ∈ Finset.range m, error i ≤ 1 / 64) :
    |observe (reconstructed m) - observe (exact m)| ≤ 1 / 32 := by
  have herror := observable_error_bound m update exact reconstructed error observe 2
    (by norm_num) hinitial hexact hupdate hresidual hobserve
  linarith

end ResidualPropagation

/-- An error radius of `1/32` yields an enclosing interval of width `1/16`. -/
theorem probability_interval_of_error
    (exact reported : ℝ) (herror : |reported - exact| ≤ 1 / 32) :
    reported - 1 / 32 ≤ exact ∧ exact ≤ reported + 1 / 32 ∧
      (reported + 1 / 32) - (reported - 1 / 32) = 1 / 16 := by
  obtain ⟨hlower, hupper⟩ := abs_le.mp herror
  constructor
  · linarith
  constructor
  · linarith
  · ring

/-- The reconstruction error is strictly smaller than the distance from the
usual bounded-error promise thresholds to the midpoint. -/
theorem promise_decision_of_error
    (exact reported : ℝ) (herror : |reported - exact| ≤ 1 / 32) :
    (exact ≤ 1 / 3 → reported < 1 / 2) ∧
      (2 / 3 ≤ exact → 1 / 2 < reported) := by
  obtain ⟨hlower, hupper⟩ := abs_le.mp herror
  constructor <;> intro hpromise <;> linarith

section ContractionWidth

/-- When a contraction removes `common` indices from each input, the union
scope has size `(left + right + result) / 2`. If all three boundary scopes
have size at most `width`, twice the union scope is at most `3 * width`.

The equality is the contraction-counting source condition. In particular, this
theorem does not infer that an arbitrary tensor network has bounded width. -/
theorem contraction_union_scope_bound
    (left right common result width : ℕ)
    (hcontraction : left + right = result + 2 * common)
    (hleft : left ≤ width) (hright : right ≤ width) (hresult : result ≤ width) :
    2 * (left + right - common) ≤ 3 * width := by
  omega

/-- The same contraction bound stated with the integer floor. -/
theorem contraction_union_scope_le_floor
    (left right common result width : ℕ)
    (hcontraction : left + right = result + 2 * common)
    (hleft : left ≤ width) (hright : right ≤ width) (hresult : result ≤ width) :
    left + right - common ≤ 3 * width / 2 := by
  have hbound := contraction_union_scope_bound left right common result width
    hcontraction hleft hright hresult
  omega

/-- Enumerating four values for each index in one union scope costs at most
`2 ^ (3 * width)` assignments under the three width hypotheses. -/
theorem contraction_four_state_count_bound
    (left right common result width : ℕ)
    (hcontraction : left + right = result + 2 * common)
    (hleft : left ≤ width) (hright : right ≤ width) (hresult : result ≤ width) :
    4 ^ (left + right - common) ≤ 2 ^ (3 * width) := by
  have hbound := contraction_union_scope_bound left right common result width
    hcontraction hleft hright hresult
  calc
    4 ^ (left + right - common) = (2 ^ 2) ^ (left + right - common) := by norm_num
    _ = 2 ^ (2 * (left + right - common)) := (pow_mul _ _ _).symm
    _ ≤ 2 ^ (3 * width) := pow_le_pow_right' (by decide) hbound

/-- Summing the preceding assignment counts over a finite schedule gives a
global bound. This counts assignments; arithmetic precision and the work of
finding a schedule are separate obligations. -/
theorem contraction_schedule_count_bound
    (steps width : ℕ) (left right common result : ℕ → ℕ)
    (hcontraction : ∀ i < steps, left i + right i = result i + 2 * common i)
    (hleft : ∀ i < steps, left i ≤ width)
    (hright : ∀ i < steps, right i ≤ width)
    (hresult : ∀ i < steps, result i ≤ width) :
    (∑ i ∈ Finset.range steps, 4 ^ (left i + right i - common i)) ≤
      steps * 2 ^ (3 * width) := by
  calc
    (∑ i ∈ Finset.range steps, 4 ^ (left i + right i - common i)) ≤
        ∑ _i ∈ Finset.range steps, 2 ^ (3 * width) := by
          apply Finset.sum_le_sum
          intro i hi
          have hilt : i < steps := Finset.mem_range.mp hi
          exact contraction_four_state_count_bound (left i) (right i) (common i)
            (result i) width (hcontraction i hilt) (hleft i hilt)
            (hright i hilt) (hresult i hilt)
    _ = steps * 2 ^ (3 * width) := by simp

end ContractionWidth

end GRWTSK.QuantumReconstruction
