/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaForms
import Mathlib.Analysis.Calculus.BumpFunction.InnerProduct

/-!
# Nontrivial exact gamma domain on every positive physical interval

Schwartz functions have finite energy for the actual full gamma multiplier.
A smooth compact bump supported in a centered positive interval therefore
gives a nonzero physical L² class in the exact form domain. Normalization
supplies the actual unit vector needed to define the spectral floor.
-/

noncomputable section

open MeasureTheory Filter FourierTransform
open scoped Topology FourierTransform ComplexInnerProductSpace

namespace GRWTSK.NumberTheory.WeilIntervalGammaNontrivial

open WeilIntervalSupport WeilIntervalGammaForms
open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesRefinement

/-- A fixed one-node head and its actual third-moment tail give a global
quadratic bound for the exact gamma symbol. -/
theorem exactSymbol_le_quadratic (ξ : ℝ) :
    exactSymbol ξ ≤ |lowerPlateau 1| + 2 * mass 1 * angularSquare ξ := by
  have he := (fullGamma_sub_lowerGamma_le (J := 1) (by decide)
    (sq_nonneg (2 * Real.pi * ξ)) le_rfl).2
  have hp := stageSymbol_le_plateau 0 ξ
  change lowerGamma 1 (angularSquare ξ) ≤ lowerPlateau 1 at hp
  change fullGamma (angularSquare ξ) - lowerGamma 1 (angularSquare ξ) ≤
    2 * mass 1 * angularSquare ξ at he
  change fullGamma (angularSquare ξ) ≤ _
  linarith [le_abs_self (lowerPlateau 1)]

/-- Schwartz functions belong to the literal finite-energy gamma domain.
The proof bounds the increasing actual stages by an integrable polynomial
Schwartz envelope and then uses the proved Fatou domain criterion. -/
theorem finiteGammaEnergy_toLp (f : SchwartzMap ℝ ℂ) :
    FiniteGammaEnergy (f.toLp 2 volume) := by
  let g : SchwartzMap ℝ ℂ := 𝓕 f
  let K : ℝ := ‖f.toLp 1 volume‖
  let A : ℝ := |lowerPlateau 1|
  let C : ℝ := 2 * mass 1 * (2 * Real.pi) ^ 2
  let envelope : ℝ → ℝ := fun ξ =>
    (A * K) * ‖g ξ‖ + (C * K) * (‖ξ‖ ^ 2 * ‖g ξ‖)
  have hi : Integrable envelope :=
    ((g.integrable.norm).const_mul (A * K)).add
      ((g.integrable_pow_mul volume 2).const_mul (C * K))
  have hae : (𝓕 (f.toLp 2 volume) : PhysicalL2) =ᵐ[volume] g := by
    rw [SchwartzMap.toLp_fourier_eq]
    exact g.coeFn_toLp 2 volume
  have hsymbol (J : ℕ) (ξ : ℝ) : stageSymbol J ξ ≤ A + C * ‖ξ‖ ^ 2 := by
    apply (stageSymbol_le_exact J ξ).trans
    convert exactSymbol_le_quadratic ξ using 1
    simp only [A, C, angularSquare, Real.norm_eq_abs, sq_abs]
    ring
  have hC : 0 ≤ C := by
    dsimp [C]
    have hm := mass_pos (J := 1) (by decide)
    positivity
  have hpoint (J : ℕ) (ξ : ℝ) :
      stageSymbol J ξ * ‖g ξ‖ ^ 2 ≤ envelope ξ := by
    have hk : ‖g ξ‖ ≤ K := SchwartzMap.norm_fourier_apply_le_toLp_one f ξ
    have hbound : 0 ≤ A + C * ‖ξ‖ ^ 2 :=
      add_nonneg (abs_nonneg _) (mul_nonneg hC (sq_nonneg _))
    calc
      stageSymbol J ξ * ‖g ξ‖ ^ 2 ≤
          (A + C * ‖ξ‖ ^ 2) * ‖g ξ‖ ^ 2 :=
        mul_le_mul_of_nonneg_right (hsymbol J ξ) (sq_nonneg _)
      _ ≤ (A + C * ‖ξ‖ ^ 2) * (K * ‖g ξ‖) :=
        mul_le_mul_of_nonneg_left
          (by nlinarith [norm_nonneg (g ξ)]) hbound
      _ = envelope ξ := by dsimp [envelope]; ring
  apply finiteGammaEnergy_of_bounded_stages (C := ∫ ξ : ℝ, envelope ξ)
  intro J
  rw [stageForm_eq_integral]
  have hh := stage_integrable J (f.toLp 2 volume)
  exact integral_mono_ae hh hi (by
    filter_upwards [hae] with ξ hξ
    rw [hξ]
    exact hpoint J ξ)

/-- Every positive centered interval contains an actual nonzero Schwartz
function, interpreted as its physical L² class. -/
theorem exists_nonzero_schwartz_window {L : ℝ} (hL : 0 < L) :
    ∃ f : SchwartzMap ℝ ℂ,
      f.toLp 2 volume ∈ window L ∧ f.toLp 2 volume ≠ 0 := by
  let φ : ContDiffBump (0 : ℝ) :=
    ⟨L / 4, L / 2, by linarith, by linarith⟩
  have hc : HasCompactSupport (Complex.ofRealCLM ∘ φ) :=
    φ.hasCompactSupport.comp_left rfl
  let f : SchwartzMap ℝ ℂ :=
    hc.toSchwartzMap (Complex.ofRealCLM.contDiff.comp φ.contDiff)
  have hfzero : f 0 = 1 := by
    change (φ 0 : ℂ) = 1
    rw [φ.one_of_mem_closedBall (by simp [φ]; linarith)]
    norm_num
  have hs : f.toLp 2 volume ∈ window L := by
    show SupportedOn (Set.Icc (-L / 2) (L / 2)) (f.toLp 2 volume)
    filter_upwards [f.coeFn_toLp 2 volume] with x hx hout
    rw [hx]
    change (φ x : ℂ) = 0
    rw [φ.zero_of_le_dist ?_]
    · norm_num
    · change L / 2 ≤ dist x 0
      rw [dist_zero_right, Real.norm_eq_abs]
      by_contra! habs
      exact hout ⟨by linarith [(neg_abs_le x)], by linarith [le_abs_self x]⟩
  refine ⟨f, hs, ?_⟩
  intro hz
  have hzmap : (0 : SchwartzMap ℝ ℂ).toLp 2 volume = 0 :=
    (SchwartzMap.toLpCLM ℂ ℂ 2 volume).map_zero
  have hf : f = 0 := SchwartzMap.injective_toLp 2 volume (hz.trans hzmap.symm)
  have hzvalue : f 0 = 0 := by rw [hf]; rfl
  exact one_ne_zero (hfzero.symm.trans hzvalue)

/-- The exact gamma form on every positive physical interval has an actual
normalized finite-energy vector. No abstract domain nonemptiness is assumed. -/
theorem exists_unit_finiteGammaEnergy_window {L : ℝ} (hL : 0 < L) :
    ∃ f : PhysicalL2, f ∈ window L ∧ ‖f‖ = 1 ∧ FiniteGammaEnergy f := by
  obtain ⟨f, hsupport, hne⟩ := exists_nonzero_schwartz_window hL
  let c : ℂ := (‖f.toLp 2 volume‖ : ℂ)⁻¹
  have heq : (c • f).toLp 2 volume = c • f.toLp 2 volume :=
    (SchwartzMap.toLpCLM ℂ ℂ 2 volume).map_smul c f
  refine ⟨(c • f).toLp 2 volume, ?_, ?_, finiteGammaEnergy_toLp (c • f)⟩
  · rw [heq]
    exact (window L).smul_mem c hsupport
  · rw [heq]
    exact norm_smul_inv_norm hne

end GRWTSK.NumberTheory.WeilIntervalGammaNontrivial
