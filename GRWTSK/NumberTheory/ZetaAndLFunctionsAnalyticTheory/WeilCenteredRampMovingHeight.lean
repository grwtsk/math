/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic

/-! # Finite zero layers at a moving height

For a finite ordinate band, cumulative counts at the lower real-part edges
majorize its exponentially weighted sum. The two exponent bounds give the
savings above a cutoff with logarithm at least one quarter of the time horizon
less an allowed shift.
-/

open scoped BigOperators

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.RampMovingHeight

/-- Majorize exponential weights by upper layer edges and the cumulative weights
strictly above the corresponding lower edges. The covering layers can overlap. -/
theorem sum_exp_le_cumulative_layers {ι κ : Type*}
    (Z : Finset ι) (J : Finset κ) (β w : ι → ℝ) (lo hi : κ → ℝ) {b : ℝ}
    (hb : 0 ≤ b) (hw : ∀ i ∈ Z, 0 ≤ w i)
    (hcover : ∀ i ∈ Z, ∃ j ∈ J, lo j < β i ∧ β i ≤ hi j) :
    ∑ i ∈ Z, w i * Real.exp (b * (β i - 1 / 2)) ≤
      ∑ j ∈ J, (∑ i ∈ Z with lo j < β i, w i) * Real.exp (b * (hi j - 1 / 2)) := by
  classical
  let term (i : ι) (j : κ) :=
    if lo j < β i then w i * Real.exp (b * (hi j - 1 / 2)) else 0
  calc
    _ ≤ ∑ i ∈ Z, ∑ j ∈ J, term i j := by
      apply Finset.sum_le_sum
      intro i hiZ
      obtain ⟨j, hj, hlo, hhi⟩ := hcover i hiZ
      have hterm : w i * Real.exp (b * (β i - 1 / 2)) ≤ term i j := by
        simp only [term, ite_eq_left hlo]
        exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr
          (mul_le_mul_of_nonneg_left (sub_le_sub_right hhi _) hb)) (hw i hiZ)
      apply hterm.trans (Finset.single_le_sum (fun k _ => ?_) hj)
      dsimp [term]
      split <;> positivity [hw i hiZ]
    _ = _ := by
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro j _
      rw [Finset.sum_mul, Finset.sum_filter]

/-- Exponent of the dyadic density term after allowing for a layer width and
an earlier start in log height. Here `b` is the upper end of the time window. -/
theorem upper_layer_exponent {b s x σ β δ : ℝ} (hb : 0 ≤ b) (hs : 0 ≤ s)
    (hσ : 1 / 4 ≤ σ) (hσ' : σ ≤ 1) (hx : b / 4 - s ≤ x) (hβ : β ≤ σ + δ) :
    b * (β - 1 / 2) + (8 / 3 * (1 - σ) - 2) * x ≤
      -(b / 3) * (1 - σ) + 2 * s + b * δ := by
  have hcoeff : 8 / 3 * (1 - σ) - 2 ≤ 0 := by linarith
  nlinarith [mul_le_mul_of_nonpos_left hx hcoeff, mul_le_mul_of_nonneg_left hβ hb,
    mul_nonneg hs (sub_nonneg.mpr hσ')]

/-- Ordinary counting suffices for the lower layer through real part seven tenths. -/
theorem lower_layer_exponent {b s x β : ℝ} (hb : 0 ≤ b)
    (hx : b / 4 - s ≤ x) (hβ : β ≤ 7 / 10) :
    b * (β - 1 / 2) - x ≤ -(b / 20) + s := by
  nlinarith [mul_le_mul_of_nonneg_left hβ hb]

end GRWTSK.NumberTheory.WeilCenteredArithmetic.RampMovingHeight
