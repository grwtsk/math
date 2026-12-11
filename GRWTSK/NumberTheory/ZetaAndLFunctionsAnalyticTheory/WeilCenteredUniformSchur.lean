/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredWindowCriteria
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilRadicalSemiboundedness

/-!
# A uniform negative allowance on cofinal corrected Weil matrices

A finite corrected matrix may lose a fixed multiple of the retained physical
mass. The same allowance then bounds the complete arithmetic form on compact
tests if certificates cover arbitrarily large support windows. The source
comparison is one-sided, so a lower gamma approximation is permitted. An
orthogonal physical splitting pays for the retained mass. Positivity additionally
requires cutoff convergence and a dense radical of an extension of the form.
-/

set_option autoImplicit false
noncomputable section
open Set Filter Matrix MeasureTheory
open scoped ContDiff Topology ComplexOrder

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.UniformSchur

open WeilQuadraticForm.SourcePrimeCorrelation
open GRWTSK.FunctionalAnalysis.EnergySchur hiding energy

/-- A corrected lower matrix in retained coordinates with their physical Gram matrix.
The same coordinate vector supplies both comparisons on each test. -/
structure WindowMatrix (A : ℕ) where
  rank : ℕ
  corrected : Matrix (Fin rank) (Fin rank) ℂ
  gram : Matrix (Fin rank) (Fin rank) ℂ
  gram_psd : gram.PosSemidef
  source : ∀ f : ℝ → ℂ, ContDiff ℝ ∞ f → HasCompactSupport f →
    tsupport f ⊆ Icc (-(A : ℝ)) A → ∃ x : Fin rank → ℂ,
      matrixValue corrected x ≤ form f ∧ matrixValue gram x ≤ energy f

/-- Construct the lower matrix by subtracting observation error and the full
residual penalty. All inequalities refer to one set of coefficient coordinates. -/
def ofResidual {A k : ℕ} {E H : Type*}
    [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (embed : E →L[ℂ] H) (C : (Fin k → ℂ) →L⋆[ℂ] StrongDual ℂ E)
    (d : (Fin k → ℂ) → ℝ) (X : (Fin k → ℂ) →L[ℂ] E) (R : (Fin k → ℂ) → H)
    (J G D : Matrix (Fin k) (Fin k) ℂ) (hG : G.PosSemidef) (δ η : ℝ) (hδ : 0 < δ)
    (hfloor : ∀ z, δ * ‖embed z‖ ^ 2 ≤ ‖z‖ ^ 2)
    (hsource : ∀ f : ℝ → ℂ, ContDiff ℝ ∞ f → HasCompactSupport f →
      tsupport f ⊆ Icc (-(A : ℝ)) A → ∃ (z : E) (x : Fin k → ℂ),
        GRWTSK.FunctionalAnalysis.EnergySchur.energy C d z x ≤ form f ∧
          matrixValue G x ≤ energy f)
    (hrep : ∀ x z, residual C X x z = -inner ℂ (R x) (embed z))
    (hobs : ∀ x, |trial C d X x - matrixValue J x| ≤ η * matrixValue G x)
    (hmajorant : ∀ x, ‖R x‖ ^ 2 ≤ matrixValue D x) : WindowMatrix A where
  rank := k
  corrected := J - η • G - δ⁻¹ • D
  gram := G
  gram_psd := hG
  source := by
    intro f hf hc hw
    obtain ⟨z, x, hdom, hmass⟩ := hsource f hf hc hw
    refine ⟨x, ?_, hmass⟩
    have heval : matrixValue (J - η • G - δ⁻¹ • D) x =
        matrixValue J x - η * matrixValue G x - δ⁻¹ * matrixValue D x := by
      simp only [matrixValue, sub_mulVec, smul_mulVec, dotProduct_sub, dotProduct_smul,
        Complex.sub_re, Complex.smul_re, smul_eq_mul]
    have hp := (residual_penalty_le embed C X R hδ hfloor hrep x).trans
      (div_le_div_of_nonneg_right (hmajorant x) hδ.le)
    rw [div_eq_inv_mul] at hp
    have ht := trial_identity C d X x
    rw [square_completion] at hdom
    rw [heval]
    linarith [(abs_le.mp (hobs x)).1, sq_nonneg ‖correction C x + z‖]

/-- Finite acceptance allows the same nonnegative constant times retained mass
to be added to the corrected matrix at every support radius. -/
def CofinalAllowance (M : ℝ) : Prop :=
  ∀ j : ℕ, ∃ A ≥ j, ∃ W : WindowMatrix A, (W.corrected + M • W.gram).PosSemidef

/-- The bound is in the actual physical squared norm, independently of the
number of retained columns or the support radius chosen for the test. -/
theorem semibounded_of_cofinal {M : ℝ} (hM : 0 ≤ M) (h : CofinalAllowance M)
    (f : ℝ → ℂ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    -M * energy f ≤ form f := by
  obtain ⟨R, hR⟩ := hc.isCompact.isBounded.subset_closedBall (0 : ℝ)
  obtain ⟨j, hj⟩ := exists_nat_ge R
  obtain ⟨A, hA, W, hpass⟩ := h j
  have hRA : R ≤ (A : ℝ) := hj.trans (by exact_mod_cast hA)
  have hw : tsupport f ⊆ Icc (-(A : ℝ)) A := by
    refine hR.trans ?_
    rw [Real.closedBall_eq_Icc, zero_sub, zero_add]
    exact Icc_subset_Icc (neg_le_neg hRA) hRA
  obtain ⟨x, hlow, hmass⟩ := W.source f hf hc hw
  have hfinite := hpass.re_dotProduct_nonneg x
  change 0 ≤ (star x ⬝ᵥ (_ *ᵥ x)).re at hfinite
  simp only [add_mulVec, smul_mulVec, dotProduct_add, dotProduct_smul, Complex.add_re,
    Complex.smul_re, smul_eq_mul] at hfinite
  change 0 ≤ matrixValue W.corrected x + M * matrixValue W.gram x at hfinite
  linarith [mul_le_mul_of_nonneg_left hmass hM]

/-- Smooth compact complex tests in the native centered normalization. -/
abbrev compactTests : Set (ℝ → ℂ) := {f | ContDiff ℝ ∞ f ∧ HasCompactSupport f}

/-- Source-bound return from a cofinal finite loss to arithmetic positivity.
The extension agrees with the actual form on compact tests. Both cutoff
limits and invariance along the proposed radical remain separate hypotheses. -/
theorem positive_of_cofinal_and_dense_radical {M : ℝ} (hM : 0 ≤ M)
    (h : CofinalAllowance M) (Qext : (ℝ → ℂ) → ℝ) (radical : Set (ℝ → ℂ))
    (hagrees : ∀ f ∈ compactTests, Qext f = form f)
    (hpair : ∀ f ∈ compactTests, ∀ r ∈ radical, Qext (f - r) = Qext f)
    (hdense : ∀ f ∈ compactTests, ∃ r : ℕ → ℝ → ℂ,
      (∀ k, r k ∈ radical ∧ MemLp (r k) 2 volume) ∧
      Tendsto (fun k => energy (f - r k)) atTop (𝓝 0))
    (hcut : ∀ f ∈ compactTests, ∀ r ∈ radical, ∃ z : ℕ → ℝ → ℂ,
      (∀ n, z n ∈ compactTests) ∧
      Tendsto (fun n => energy (z n)) atTop (𝓝 (energy (f - r))) ∧
      Tendsto (fun n => form (z n)) atTop (𝓝 (Qext (f - r)))) : Positive := by
  have hfloor (f : ℝ → ℂ) (hf : f ∈ compactTests) : -M * energy f ≤ Qext f := by
    rw [hagrees f hf]
    exact semibounded_of_cofinal hM h f hf.1 hf.2
  intro f hf hc
  have hf' : f ∈ compactTests := ⟨hf, hc⟩
  rw [← hagrees f hf']
  apply WeilRadicalSemiboundedness.nonneg_of_semibounded_dense_radical Qext energy
    compactTests (radical ∩ {r | MemLp r 2 volume}) M hfloor
      (fun g hg r hr => hpair g hg r hr.1) hdense _ f hf'
  intro g hg r hr
  obtain ⟨z, hz, he, hq⟩ := hcut g hg r hr.1
  exact ⟨z, hz, he, hq.congr (fun n => (hagrees (z n) (hz n)).symm)⟩

end GRWTSK.NumberTheory.WeilCenteredArithmetic.UniformSchur
