/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.Tactic

/-! # One-sided ramp bounds and a local absolute integral

A signed real observable with a pointwise upper bound and a lower bound on its
probability average has a controlled absolute integral on every dominated
measure. The interval result records the normalization of Lebesgue measure on
`[-1,1]` explicitly.
-/

open MeasureTheory Set
open scoped ENNReal

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.RampAveraging

/-- A comparison measure inherits an absolute integral bound from a probability
measure carrying the one-sided pointwise and mean bounds. -/
theorem integral_abs_le_of_domination {α : Type*} [MeasurableSpace α]
    {μ ν : Measure α} [IsProbabilityMeasure ν] {C : α → ℝ} {U L : ℝ}
    (hμ : μ ≤ ν) (hC : Integrable C ν) (hU : 0 ≤ U)
    (hupper : ∀ᵐ x ∂ν, C x ≤ U) (hlower : -L ≤ ∫ x, C x ∂ν) :
    ∫ x, |C x| ∂μ ≤ 2 * U + L := by
  have h_abs : Integrable (fun x => |C x|) ν := by
    simpa only [Real.norm_eq_abs] using hC.norm
  have hpoint : ∀ᵐ x ∂ν, |C x| ≤ 2 * U - C x := by
    filter_upwards [hupper] with x hx
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  calc
    _ ≤ ∫ x, |C x| ∂ν := integral_mono_measure hμ
      (Filter.Eventually.of_forall (fun x => abs_nonneg (C x))) h_abs
    _ ≤ ∫ x, 2 * U - C x ∂ν := integral_mono_ae h_abs ((integrable_const _).sub hC) hpoint
    _ = 2 * U - ∫ x, C x ∂ν := by rw [integral_sub (integrable_const _) hC]; simp
    _ ≤ _ := by linarith

/-- If the probability measure dominates `c` times uniform probability on
`[-1,1]`, the normalized local absolute integral is at most `(2U+L)/c`. -/
theorem unitInterval_average_abs_le {ν : Measure ℝ} [IsProbabilityMeasure ν]
    {C : ℝ → ℝ} {c U L : ℝ} (hc : 0 < c)
    (hdom : ENNReal.ofReal (c / 2) • volume.restrict (Icc (-1 : ℝ) 1) ≤ ν)
    (hC : Integrable C ν) (hU : 0 ≤ U) (hupper : ∀ᵐ x ∂ν, C x ≤ U)
    (hlower : -L ≤ ∫ x, C x ∂ν) :
    (∫ x in Icc (-1 : ℝ) 1, |C x|) / 2 ≤ (2 * U + L) / c := by
  have hb := integral_abs_le_of_domination hdom hC hU hupper hlower
  rw [integral_smul_measure, ENNReal.toReal_ofReal (by positivity), smul_eq_mul] at hb
  apply (le_div_iff₀ hc).2
  linarith only [hb]

/-- A pointwise density lower bound on the interval suffices for the comparison
with its normalized Lebesgue measure. -/
theorem unitInterval_average_abs_le_of_density {w : ℝ → ℝ≥0∞}
    [IsProbabilityMeasure (volume.withDensity w)] {C : ℝ → ℝ} {c U L : ℝ} (hc : 0 < c)
    (hdens : ∀ᵐ x ∂volume.restrict (Icc (-1 : ℝ) 1), ENNReal.ofReal (c / 2) ≤ w x)
    (hC : Integrable C (volume.withDensity w)) (hU : 0 ≤ U)
    (hupper : ∀ᵐ x ∂volume.withDensity w, C x ≤ U)
    (hlower : -L ≤ ∫ x, C x ∂volume.withDensity w) :
    (∫ x in Icc (-1 : ℝ) 1, |C x|) / 2 ≤ (2 * U + L) / c := by
  apply unitInterval_average_abs_le hc _ hC hU hupper hlower
  rw [← withDensity_const]
  exact (withDensity_mono hdens).trans (by
    rw [← restrict_withDensity measurableSet_Icc]
    exact Measure.restrict_le_self)

end GRWTSK.NumberTheory.WeilCenteredArithmetic.RampAveraging
