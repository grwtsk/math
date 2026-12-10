/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Span.Basic
import Mathlib.Tactic.Linarith

namespace GRWTSK.QuantumComputation.SparseFrameEndpointSelector

variable {ι α K : Type*} [DecidableEq α] [Field K]

/-- Any vector in the span of the chosen columns vanishes off their union. -/
theorem vanishes_off_column_union (J : Finset ι) (col : ι → α → K)
    (support : ι → Finset α)
    (outside : ∀ j ∈ J, ∀ i ∉ support j, col j i = 0)
    {x : α → K} (hx : x ∈ Submodule.span K (col '' (J : Set ι)))
    {i : α} (hi : i ∉ J.biUnion support) : x i = 0 := by
  let ev : (α → K) →ₗ[K] K := LinearMap.proj i
  have sub : Submodule.span K (col '' (J : Set ι)) ≤ LinearMap.ker ev := by
    apply Submodule.span_le.mpr
    rintro _ ⟨j, hj, rfl⟩
    change col j i = 0
    exact outside j hj i (fun h => hi (Finset.mem_biUnion.mpr ⟨j, hj, h⟩))
  exact sub hx

/-- Selecting at most r columns of support size s exposes at most r*s rows. -/
theorem row_budget (J : Finset ι) (support : ι → Finset α) (r s : ℕ)
    (hJ : J.card ≤ r) (hs : ∀ j ∈ J, (support j).card ≤ s) :
    (J.biUnion support).card ≤ r * s :=
  (Finset.card_biUnion_le_card_mul J support s hs).trans (Nat.mul_le_mul_right _ hJ)

/-- Decision gap with a sparse approximation, a truncated witness and final rounding. -/
theorem threshold_margins {estimate exact : ℚ}
    (err : |estimate - exact| ≤ 3/16 + 1/32 + 1/8) :
    (exact ≤ 1/4 → estimate < 1) ∧ (7/4 ≤ exact → 1 < estimate) := by
  obtain ⟨lo, hi⟩ := abs_le.mp err
  constructor <;> intro h <;> linarith

end GRWTSK.QuantumComputation.SparseFrameEndpointSelector
