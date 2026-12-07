/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTransferRemainder
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilGammaHeadIntegrability
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilOddKernelSineTransform

/-! # Stable transfer truncations of the complete centered Weil form
Martone, *Weil positivity from signed transfer slices*, (2.3)–(2.4) and Theorem 3.1.
Every stage retains the entire spatial half-line and exactly the same signed terms.
-/
noncomputable section
open MeasureTheory Set Filter
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open WeilQuadraticForm WeilQuadraticForm.OddRootProjection WeilQuadraticForm.SourcePrimeCorrelation
open WeilQuadraticForm.TransferRemainder WeilQuadraticForm.OddKernelSineTransform

/-- A complete exponential transfer slice, including the disjoint-support tail. -/
def slice (f : ℝ → ℂ) (j : ℕ) : ℝ :=
  ∫ u in Ioi (0 : ℝ), Real.exp (-(rate j * u)) * energy (fun t => f (t + u) - f t)

def truncated (f : ℝ → ℂ) (M : ℕ) : ℝ := signedPart f + ∑ j ∈ Finset.range M, slice f j

/-- Integrating the geometric expansion uses the actual gamma form domain. -/
theorem slice_hasSum_of_integrable {f : ℝ → ℂ} (hf : Continuous f)
    (hi : IntegrableOn (gammaCorrectionDensity 0 f) (Ioi 0)) :
    HasSum (slice f) (∫ r in Ioi (0 : ℝ), gammaCorrectionDensity 0 f r) := by
  let Δ := fun u : ℝ => energy (fun t => f (t + u) - f t)
  let F := fun (j : ℕ) (u : ℝ) => Real.exp (-(rate j * u)) * Δ u
  have hn (j : ℕ) (u : ℝ) : 0 ≤ F j u := mul_nonneg (Real.exp_nonneg _)
    (integral_nonneg (fun t => sq_nonneg _))
  have hpoint (u : ℝ) (hu : 0 < u) : HasSum (fun j => F j u) (gammaCorrectionDensity 0 f u) := by
    have h := (parityKernel_zero_exp_summable hu).hasSum.mul_right (Δ u)
    rw [← parityKernel_zero_eq_tsum hu] at h
    exact h
  have hm (j : ℕ) : Measurable (F j) :=
    (by fun_prop : Measurable (fun u : ℝ => Real.exp (-(rate j * u)))).mul
      (GammaHeadIntegrability.shiftEnergy_measurable hf)
  have hpos : ∀ᵐ u : ℝ ∂volume.restrict (Ioi 0), 0 < u := ae_restrict_mem measurableSet_Ioi
  exact hasSum_integral_of_dominated_convergence F (fun j => (hm j).aestronglyMeasurable)
    (fun j => Eventually.of_forall fun u => (Real.norm_of_nonneg (hn j u)).le)
    (hpos.mono fun u hu => (hpoint u hu).summable)
    (hi.congr (hpos.mono fun u hu => (hpoint u hu).tsum_eq.symm)) (hpos.mono hpoint)

/-- Compact C¹ tests belong to the gamma form domain. -/
theorem slice_hasSum {f : ℝ → ℂ} (hf : ContDiff ℝ 1 f) (hc : HasCompactSupport f) :
    HasSum (slice f) (∫ r in Ioi (0 : ℝ), gammaCorrectionDensity 0 f r) := by
  obtain ⟨A, hA, hball⟩ := hc.isCompact.isBounded.subset_closedBall_lt 0 (0 : ℝ)
  have hs : tsupport f ⊆ Icc (-A) A := by simpa [Real.closedBall_eq_Icc] using hball
  have hi := (GammaHeadIntegrability.gammaCorrection_integrableOn_of_contDiff 0 hf hA.le
    (fun t ht => image_eq_zero_of_notMem_tsupport (fun h => ht (hs h)))).2
  exact slice_hasSum_of_integrable hf.continuous hi

/-- The full infinite truncation residue for the actual function, with no assumed slice bounds. -/
theorem form_sub_truncated {f : ℝ → ℂ} (hf : ContDiff ℝ 1 f) (hc : HasCompactSupport f) (M : ℕ) :
    0 ≤ form f - truncated f M ∧
    form f - truncated f M ≤ epsilon M * energy (deriv f) := by
  have hb := slice_bounds (fun u => energy (fun t => f (t + u) - f t))
    (fun u _ => integral_nonneg (fun t => sq_nonneg _)) (shiftEnergy_le_derivative_energy hf hc)
  simpa only [form, truncated, (slice_hasSum hf hc).tsum_eq] using
    ordered_remainder (signedPart f) (slice f) (D := energy (deriv f)) (integral_nonneg (fun t => sq_nonneg _))
      (fun j => (hb j).1) (fun j => (hb j).2) M

end GRWTSK.NumberTheory.WeilCenteredArithmetic
