/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Analysis.CStarAlgebra.Unitary.Maps
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Normed.Operator.NormedSpace
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Discarded-term certificates for backward observable propagation

In the operator norm, unitary conjugation preserves distances and each Pauli
string has norm one. For a normalized input state its expectation is a
one-Lipschitz real functional, as proved below for the real part of the
expectation on bounded complex-linear operators. The final bound takes the
exact conjugation recurrence and discarded decomposition as hypotheses.

At one step the exact pullback of the retained observable differs from the
new retained observable by the sum of the discarded terms. The triangle
inequality bounds its norm by the sum of the absolute coefficients.
Transport preserves the accumulated error, so these one-step costs add.
For output bit one, the affine map from a Z expectation to a probability
halves the resulting bound. Overcounting cancellations in the discarded
sum is safe; the converse inference from a large sum to large actual error
fails even for two terms with opposite coefficients on identical atoms.

The theorem certifies an interval given the stated recurrence and coefficients.
It does not bound the work to construct an interval of a specified width.
-/

namespace GRWTSK.QuantumComputation.ObservableTruncation

variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- A discarded finite sum of norm-at-most-one atoms has an ℓ¹ error bound. -/
theorem discarded_norm_le (s : Finset ι) (c : ι → ℝ) (atom : ι → E)
    (h : ∀ i ∈ s, ‖atom i‖ ≤ 1) :
    ‖∑ i ∈ s, c i • atom i‖ ≤ ∑ i ∈ s, |c i| := by
  apply (norm_sum_le _ _).trans
  apply Finset.sum_le_sum
  intro i hi
  rw [norm_smul, Real.norm_eq_abs]
  exact (mul_le_mul_of_nonneg_left (h i hi) (abs_nonneg _)).trans_eq (mul_one _)

/-- Isometric evolution with bounded per-step truncation errors. -/
theorem propagated_distance_le (n : ℕ) (truth kept : ℕ → E)
    (step : ℕ → E →ₗᵢ[ℝ] E) (cost : ℕ → ℝ) (h₀ : truth 0 = kept 0)
    (htruth : ∀ j < n, truth (j + 1) = step j (truth j))
    (hcost : ∀ j < n, dist (step j (kept j)) (kept (j + 1)) ≤ cost j) :
    dist (truth n) (kept n) ≤ ∑ j ∈ Finset.range n, cost j := by
  have hprefix (m : ℕ) (hm : m ≤ n) :
      dist (truth m) (kept m) ≤ ∑ j ∈ Finset.range m, cost j := by
    induction m with
    | zero => simp [h₀]
    | succ m ih =>
      have hmn : m < n := hm
      rw [Finset.sum_range_succ, htruth m hmn]
      calc
        _ ≤ dist (step m (truth m)) (step m (kept m)) +
              dist (step m (kept m)) (kept (m + 1)) := dist_triangle _ _ _
        _ ≤ _ := by
          rw [(step m).isometry.dist_eq]
          exact add_le_add (ih hmn.le) (hcost m hmn)
  exact hprefix n le_rfl

/-- A normalized vector state is one-Lipschitz for the operator norm. -/
theorem vector_readout_lipschitz {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (ψ : H) (hψ : ‖ψ‖ = 1) :
    LipschitzWith 1 (fun A : H →L[ℂ] H => (inner ℂ ψ (A ψ)).re) := by
  apply LipschitzWith.of_dist_le_mul
  intro A B
  rw [Real.dist_eq, dist_eq_norm, NNReal.coe_one, one_mul, ← Complex.sub_re, ← inner_sub_right]
  calc
    _ ≤ ‖inner ℂ ψ ((A - B) ψ)‖ := Complex.abs_re_le_norm _
    _ ≤ ‖ψ‖ * ‖(A - B) ψ‖ := norm_inner_le_norm _ _
    _ ≤ ‖A - B‖ := by
      rw [hψ, one_mul]
      simpa [hψ] using (A - B).le_opNorm ψ

/-- The exact output-one probability lies within half the total discarded mass
of the probability computed from the retained expectation. -/
theorem probability_error_le (n : ℕ) (truth kept : ℕ → E)
    (step : ℕ → E →ₗᵢ[ℝ] E) (dropped : ℕ → Finset ι) (c : ℕ → ι → ℝ)
    (atom : ι → E) (readout : E → ℝ) (hread : LipschitzWith 1 readout)
    (h₀ : truth 0 = kept 0)
    (htruth : ∀ j < n, truth (j + 1) = step j (truth j))
    (hdiff : ∀ j < n, step j (kept j) - kept (j + 1) =
      ∑ i ∈ dropped j, c j i • atom i)
    (hatom : ∀ j < n, ∀ i ∈ dropped j, ‖atom i‖ ≤ 1) :
    |(1 - readout (truth n)) / 2 - (1 - readout (kept n)) / 2| ≤
      (∑ j ∈ Finset.range n, ∑ i ∈ dropped j, |c j i|) / 2 := by
  have hprop := propagated_distance_le n truth kept step
    (fun j => ∑ i ∈ dropped j, |c j i|) h₀ htruth (fun j hj => by
      rw [dist_eq_norm, hdiff j hj]
      exact discarded_norm_le _ _ _ (hatom j hj))
  have he : |readout (truth n) - readout (kept n)| ≤ dist (truth n) (kept n) := by
    simpa [Real.dist_eq] using hread.dist_le_mul (truth n) (kept n)
  rw [show (1 - readout (truth n)) / 2 - (1 - readout (kept n)) / 2 =
    -(readout (truth n) - readout (kept n)) / 2 by ring, abs_div, abs_neg,
    abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  linarith

/-- Specialization to actual unitary gates and unitary atoms, including Pauli
strings. Unitary conjugation is isometric and each atom has norm one. -/
theorem unitary_probability_error_le {A : Type*} [NormedRing A] [StarRing A] [CStarRing A]
    [NormedAlgebra ℝ A] [Nontrivial A] (n : ℕ) (truth kept : ℕ → A)
    (gate : ℕ → unitary A) (dropped : ℕ → Finset ι) (c : ℕ → ι → ℝ)
    (atom : ι → unitary A) (readout : A → ℝ) (hread : LipschitzWith 1 readout)
    (h₀ : truth 0 = kept 0)
    (htruth : ∀ j < n, truth (j + 1) = star (gate j : A) * truth j * gate j)
    (hdiff : ∀ j < n, star (gate j : A) * kept j * gate j - kept (j + 1) =
      ∑ i ∈ dropped j, c j i • (atom i : A)) :
    |(1 - readout (truth n)) / 2 - (1 - readout (kept n)) / 2| ≤
      (∑ j ∈ Finset.range n, ∑ i ∈ dropped j, |c j i|) / 2 := by
  let step (j : ℕ) : A →ₗᵢ[ℝ] A :=
    ((Unitary.mulLeft ℝ A (star (gate j))).trans (Unitary.mulRight ℝ (gate j))).toLinearIsometry
  exact probability_error_le n truth kept step dropped c (fun i => (atom i : A))
    readout hread h₀ htruth hdiff (fun _ _ i _ => (CStarRing.norm_coe_unitary (atom i)).le)

end GRWTSK.QuantumComputation.ObservableTruncation
