/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredCriterion
import GRWTSK.FunctionsOfAComplexVariable.JensenFiniteMultiplicity
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Fourier.Inversion

/-! # Distinct zero samples and fixed-window lower bounds

Martone, *Exhausting support windows by certified Schur bounds*, §4.
The sampling sum is the native zeta divisor. Compactness and separation of
the low-energy unit tests are distinct hypotheses in the fixed-window result.
-/
noncomputable section
open Set MeasureTheory Complex Metric MeromorphicOn Filter
open scoped Topology FourierTransform
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap
open WeilNegativeWitness WeilQuadraticForm.SourcePrimeCorrelation
private abbrev χ := (1 : DirichletCharacter ℂ 1)

private theorem entireLaplace {f : ℝ → ℂ} (hf : Continuous f) (hs : HasCompactSupport f) :
    Differentiable ℂ (fun z : ℂ => ∫ x : ℝ, f x * Complex.exp (z * (x : ℂ))) := by
  intro z0
  let F : ℂ → ℝ → ℂ := fun z x => (f x)*Complex.exp (z*(x : ℂ))
  let F' : ℂ → ℝ → ℂ := fun z x => (f x)*(Complex.exp (z*(x : ℂ))*(x : ℂ))
  let bound : ℝ → ℝ := fun x => ‖f x‖ * |x| * Real.exp ((‖z0‖+1) * |x|)
  have hF : ∀ z, Continuous (F z) := by intro z; dsimp [F]; fun_prop
  have hF' : Continuous (F' z0) := by dsimp [F']; fun_prop
  have hb : Continuous bound := by dsimp [bound]; fun_prop
  have hbs : HasCompactSupport bound :=
    (hs.norm.mul_right).mul_right
  have hi := hb.integrable_of_hasCompactSupport (μ := volume) hbs
  have hbound : ∀ᵐ x : ℝ ∂volume, ∀ z ∈ Metric.ball z0 1, ‖F' z x‖ ≤ bound x := by
    apply Eventually.of_forall
    intro x z hz
    have hnorm : ‖z‖ ≤ ‖z0‖+1 := by
      have hd : ‖z-z0‖ ≤ 1 := (mem_ball_iff_norm.mp hz).le
      calc
        ‖z‖ = ‖(z-z0)+z0‖ := by congr 1; ring
        _ ≤ ‖z-z0‖+‖z0‖ := norm_add_le _ _
        _ ≤ ‖z0‖+1 := by linarith
    have hex : ‖Complex.exp (z*(x : ℂ))‖ ≤ Real.exp ((‖z0‖+1) * |x|) := by
      refine (Complex.norm_exp_le_exp_norm _).trans (Real.exp_le_exp.mpr ?_)
      rw [norm_mul,Complex.norm_real,Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_right hnorm (abs_nonneg x)
    dsimp [F',bound]
    rw [norm_mul,norm_mul,Complex.norm_real,Real.norm_eq_abs]
    calc
      ‖f x‖*(‖Complex.exp (z*(x : ℂ))‖ * |x|) ≤
          ‖f x‖*(Real.exp ((‖z0‖+1) * |x|) * |x|) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hex (abs_nonneg x)) (norm_nonneg _)
      _ = _ := by ring
  have hdiff : ∀ᵐ x : ℝ ∂volume, ∀ z ∈ Metric.ball z0 1, HasDerivAt (F · x) (F' z x) z := by
    apply Eventually.of_forall
    intro x z _
    simpa only [F,F',id_eq,mul_one,one_mul] using
      (((hasDerivAt_id z).mul_const (x : ℂ)).cexp).const_mul (f x)
  have h := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (Metric.ball_mem_nhds z0 (by norm_num : (0 : ℝ)<1))
    (Eventually.of_forall fun z => (hF z).aestronglyMeasurable)
    ((hF z0).integrable_of_hasCompactSupport (μ := volume) hs.mul_right) hF'.aestronglyMeasurable
    hbound hi hdiff
  exact h.2.differentiableAt

/-- Compact support gives entire dependence for the actual centered transform of
a complex test, allowing Jensen's theorem at any nonvanishing center. -/
theorem transform_entire {f : ℝ → ℂ} (hf : Continuous f) (hs : HasCompactSupport f) :
    AnalyticOnNhd ℂ (transform f) univ := by
  apply Complex.analyticOnNhd_univ_iff_differentiable.mpr
  exact (entireLaplace hf hs).comp (differentiable_id.sub_const (1 / 2 : ℂ))

/-- Fixed support bounds the growth on every larger Jensen circle. The norm
factor uses L¹, so the estimate also applies before normalizing a smooth test. -/
theorem transform_bound_on_sphere {f : ℝ → ℂ} (hf : Continuous f) (hs : HasCompactSupport f)
    {A : ℝ} (hw : tsupport f ⊆ Icc (-A) A) (c : ℂ) (R : ℝ)
    {z : ℂ} (hz : z ∈ sphere c R) :
    ‖transform f z‖ ≤ (∫ x : ℝ, ‖f x‖) * Real.exp ((R + ‖c - 1/2‖) * A) := by
  have hdist : ‖z - c‖ = R := by simpa only [mem_sphere, dist_eq_norm] using hz
  have hnorm : ‖z - 1/2‖ ≤ R + ‖c - 1/2‖ := by
    simpa only [sub_add_sub_cancel, hdist] using norm_add_le (z-c) (c-1/2)
  rw [← integral_mul_const]
  apply norm_integral_le_of_norm_le ((hf.integrable_of_hasCompactSupport hs).norm.mul_const _)
  apply Eventually.of_forall
  intro x
  by_cases hx : f x = 0
  · simp [hx]
  have hxA : |x| ≤ A := abs_le.mpr (hw (subset_tsupport f hx))
  rw [norm_mul]
  apply mul_le_mul_of_nonneg_left _ (norm_nonneg _)
  refine (Complex.norm_exp_le_exp_norm _).trans (Real.exp_le_exp.mpr ?_)
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  exact mul_le_mul hnorm hxA (abs_nonneg x) ((norm_nonneg _).trans hnorm)

/-- Fourier inversion finds a nonvanishing center for each nonzero continuous
compact test in the centered exponential convention. -/
theorem exists_transform_ne_zero {f : ℝ → ℂ} (hf : Continuous f) (hs : HasCompactSupport f)
    (hne : f ≠ 0) : ∃ c : ℂ, transform f c ≠ 0 := by
  by_contra! h
  have hFT : 𝓕 f = 0 := by
    funext w
    rw [Real.fourier_real_eq_integral_exp_smul]
    convert h (1/2 + ((-2 * Real.pi * w : ℝ) : ℂ) * I) using 1
    unfold transform
    apply integral_congr_ae (Eventually.of_forall fun x => ?_)
    simp only [smul_eq_mul]
    rw [mul_comm]
    congr 2
    push_cast
    ring
  have hinv := hf.fourierInv_fourier_eq (hf.integrable_of_hasCompactSupport hs)
    (by rw [hFT]; exact integrable_zero _ _ _)
  rw [hFT] at hinv
  apply hne
  rw [← hinv]
  funext w
  simp [Real.fourierInv_eq_fourier_neg, Real.fourier_real_eq]

/-- Under RH the kernel consists precisely of the tests vanishing on the entire
actual divisor. Each analytic multiplicity is strictly positive. -/
theorem form_eq_zero_iff_vanish (hRH : _root_.RiemannHypothesis) {f : ℝ → ℂ}
    (hf : Admissible f) :
    form f = 0 ↔ ∀ ρ : ZetaZero, transform f ρ.val = 0 := by
  constructor
  · intro h ρ
    have hh := spectral_head_le_form hRH hf {ρ}
    simp only [Finset.sum_singleton, h] at hh
    have hm : (0 : ℝ) < zeroMultiplicity χ ρ := by exact_mod_cast zeroMultiplicity_pos χ ρ
    by_contra hn
    exact (not_lt_of_ge hh) (mul_pos hm (Complex.normSq_pos.mpr hn))
  · intro h
    have hh := (form_hasSum_squares hRH hf).tsum_eq.symm
    simpa only [h, Complex.normSq_zero, mul_zero, tsum_zero] using hh

/-- A set of distinct sample points inside the small disk cannot all be zeros
when its cardinality exceeds the Jensen budget on the larger disk. The
analytic center and the boundary bound concern this very same function. -/
theorem exists_nonzero_sample_of_jensen (F : ℂ → ℂ) (c : ℂ) (r R M : ℝ)
    (hr : 0 < r) (hrR : r < R) (hM : 1 ≤ M) (hF : AnalyticOnNhd ℂ F univ)
    (hc : F c ≠ 0) (hbound : ∀ z ∈ sphere c R, ‖F z‖ ≤ M)
    (S : Finset ℂ) (hS : ∀ z ∈ S, z ∈ closedBall c r)
    (hexcess : Real.log (M / ‖F c‖) / Real.log (R / r) < S.card) :
    ∃ z ∈ S, F z ≠ 0 := by
  classical
  by_contra! hvan
  have hsmall : AnalyticOnNhd ℂ F (closedBall c r) := hF.mono (subset_univ (closedBall c r))
  have hbig : AnalyticOnNhd ℂ F (closedBall c R) := hF.mono (subset_univ (closedBall c R))
  have hj := GRWTSK.Analysis.ComplexAnalysis.JensenFiniteMultiplicity.finite_divisor_sum_le_jensen
    F c r R M hr hrR hM hbig hc hbound S
  have h1 (z : ℂ) (hz : z ∈ S) : (1 : ℤ) ≤ MeromorphicOn.divisor F (closedBall c r) z := by
    have hzA := hF z (mem_univ _)
    have hcOrd : analyticOrderAt F c = 0 := (hF c (mem_univ _)).analyticOrderAt_eq_zero.mpr hc
    have hfinite := hF.analyticOrderAt_ne_top_of_isPreconnected (x := c) isPreconnected_univ
      (mem_univ c) (mem_univ z) (by rw [hcOrd]; exact ENat.zero_ne_top)
    have hpos : analyticOrderAt F z ≠ 0 := (analyticOrderAt_ne_zero).mpr ⟨hzA, hvan z hz⟩
    obtain ⟨k, hk⟩ := ENat.ne_top_iff_exists.mp hfinite
    rw [hsmall.divisor_apply (hS z hz), ← hk]
    change (1 : ℤ) ≤ k
    have hk' : k ≠ 0 := fun hk0 => hpos (by simp [← hk, hk0])
    exact_mod_cast Nat.one_le_iff_ne_zero.mpr hk'
  have hcard : (S.card : ℤ) ≤ ∑ z ∈ S, MeromorphicOn.divisor F (closedBall c r) z := by
    simpa only [Finset.sum_const, nsmul_eq_mul, Int.cast_ofNat_Int, mul_one] using
      (Finset.sum_le_sum h1)
  exact (not_lt_of_ge ((by exact_mod_cast hcard : (S.card : ℝ) ≤ _).trans hj)) hexcess

/-- Nonvanishing at one true zero forces strict positivity, with an explicit
lower bound provided by that zero and its actual multiplicity. -/
theorem form_pos_of_sample (hRH : _root_.RiemannHypothesis) {f : ℝ → ℂ}
    (hf : Admissible f) (ρ : ZetaZero) (hρ : transform f ρ.val ≠ 0) : 0 < form f := by
  have hh := spectral_head_le_form hRH hf {ρ}
  simp only [Finset.sum_singleton] at hh
  exact (mul_pos (by exact_mod_cast zeroMultiplicity_pos χ ρ) (Complex.normSq_pos.mpr hρ)).trans_le hh

/-- Jensen's obstruction to simultaneous vanishing specializes to a strictly
positive arithmetic form using distinct actual zeros, each counted once. -/
theorem form_pos_of_distinct_zeros (hRH : _root_.RiemannHypothesis) {f : ℝ → ℂ}
    (hf : Admissible f) (c : ℂ) (r R M : ℝ) (hr : 0 < r) (hrR : r < R) (hM : 1 ≤ M)
    (hc : transform f c ≠ 0) (hbound : ∀ z ∈ sphere c R, ‖transform f z‖ ≤ M)
    (S : Finset ZetaZero) (hS : ∀ ρ ∈ S, ρ.val ∈ closedBall c r)
    (hexcess : Real.log (M / ‖transform f c‖) / Real.log (R / r) < S.card) :
    0 < form f := by
  let e : ZetaZero ↪ ℂ := Function.Embedding.subtype _
  obtain ⟨z, hz, hn⟩ := exists_nonzero_sample_of_jensen (transform f) c r R M hr hrR hM
    (transform_entire hf.1.continuous hf.2) hc hbound (S.map e)
    (by simpa [e] using hS) (by simpa using hexcess)
  obtain ⟨ρ, _, rfl⟩ := Finset.mem_map.mp hz
  exact form_pos_of_sample hRH hf ρ hn

/-- Distinct zeta zeros outgrow every affine disk count. Conrey's simple-zero
density and the Riemann–von Mangoldt count supply this analytic input. -/
def DistinctZerosSuperlinear : Prop := ∀ (c : ℂ) (b d : ℝ), ∃ r ≥ (1 : ℝ),
    ∃ S : Finset ZetaZero, (∀ ρ ∈ S, ρ.val ∈ closedBall c r) ∧ b * r + d < S.card

/-- Under RH, superlinear growth of the actual distinct divisor implies
strict positivity of every nonzero smooth compactly supported window test. -/
theorem form_pos_of_distinct_growth (hRH : _root_.RiemannHypothesis) (hd : DistinctZerosSuperlinear)
    {f : ℝ → ℂ} (hf : Admissible f) (hne : f ≠ 0) {A : ℝ} (hA : 0 ≤ A)
    (hw : tsupport f ⊆ Icc (-A) A) : 0 < form f := by
  obtain ⟨c, hc⟩ := exists_transform_ne_zero hf.1.continuous hf.2 hne
  let L := max 1 (∫ x : ℝ, ‖f x‖)
  have hL : 1 ≤ L := le_max_left _ _
  have hLpos : 0 < L := zero_lt_one.trans_le hL
  obtain ⟨r, hr, S, hS, hmany⟩ := hd c (2*A / Real.log 2)
    ((Real.log L - Real.log ‖transform f c‖ + ‖c-1/2‖*A) / Real.log 2)
  have hrpos : 0 < r := zero_lt_one.trans_le hr
  let M := L * Real.exp ((2*r+‖c-1/2‖)*A)
  have hM : 1 ≤ M := one_le_mul_of_one_le_of_one_le hL
    (Real.one_le_exp (by positivity))
  apply form_pos_of_distinct_zeros hRH hf c r (2*r) M hrpos (by linarith) hM hc
    (fun z hz => (transform_bound_on_sphere hf.1.continuous hf.2 hw c (2*r) hz).trans
      (mul_le_mul_of_nonneg_right (le_max_right _ _) (Real.exp_pos _).le)) S hS
  change Real.log (L * Real.exp _ / _) / _ < _
  rw [Real.log_div (mul_pos hLpos (Real.exp_pos _)).ne' (norm_ne_zero_iff.mpr hc),
    Real.log_mul hLpos.ne' (Real.exp_pos _).ne', Real.log_exp,
    mul_div_cancel_right₀ _ hrpos.ne']
  convert hmany using 1
  ring

/-- On a compact family separated by the true zero evaluations, finitely
many distinct labels already separate the family with a uniform margin. -/
theorem finite_samples_of_compact_separation {X : Type*} [TopologicalSpace X] {K : Set X}
    (hK : IsCompact K) (sample : ZetaZero → X → ℂ) (hc : ∀ ρ, Continuous (sample ρ))
    (hsep : ∀ x ∈ K, ∃ ρ, sample ρ x ≠ 0) :
    ∃ (S : Finset ZetaZero) (k : ℝ), 0 < k ∧ ∀ x ∈ K,
      k ≤ ∑ ρ ∈ S, (zeroMultiplicity χ ρ : ℝ) * Complex.normSq (sample ρ x) := by
  classical
  let U (ρ : ZetaZero) := {x : X | sample ρ x ≠ 0}
  have hu (ρ : ZetaZero) : IsOpen (U ρ) := isOpen_ne_fun (hc ρ) continuous_const
  obtain ⟨S, hcover⟩ := hK.elim_finite_subcover U hu (by
    intro x hx
    obtain ⟨ρ, hρ⟩ := hsep x hx
    exact mem_iUnion.mpr ⟨ρ, hρ⟩)
  let B := fun x : X => ∑ ρ ∈ S, (zeroMultiplicity χ ρ : ℝ) * Complex.normSq (sample ρ x)
  have hbc : Continuous B := continuous_finsetSum _ (fun ρ _ =>
    continuous_const.mul (Complex.continuous_normSq.comp (hc ρ)))
  have hbp (x : X) (hx : x ∈ K) : 0 < B x := by
    obtain ⟨ρ, hr⟩ := mem_iUnion.mp (hcover hx)
    obtain ⟨hρS, hρx⟩ := mem_iUnion.mp hr
    exact Finset.sum_pos' (fun z _ => mul_nonneg (Nat.cast_nonneg _) (Complex.normSq_nonneg _))
      ⟨ρ, hρS, mul_pos (by exact_mod_cast zeroMultiplicity_pos χ ρ) (Complex.normSq_pos.mpr hρx)⟩
  obtain ⟨k, hk, hlow⟩ := hK.exists_forall_le' hbc.continuousOn hbp
  exact ⟨S, k, hk, hlow⟩

/-- Compactness is only needed for tests with Rayleigh quotient at most one.
The observations on the compact parameter space are the transforms of the
normalized physical tests. Strict separation of all limit points gives a
single positive constant on the *whole* smooth window. -/
theorem window_gap_of_compact_separation (hRH : _root_.RiemannHypothesis) (A : ℝ)
    {X : Type*} [TopologicalSpace X] {K : Set X} (hK : IsCompact K)
    (sample : ZetaZero → X → ℂ) (hc : ∀ ρ, Continuous (sample ρ))
    (hsep : ∀ x ∈ K, ∃ ρ, sample ρ x ≠ 0)
    (hwindow : ∀ f : ℝ → ℂ, Admissible f → tsupport f ⊆ Icc (-A) A →
      0 < energy f → form f ≤ energy f → ∃ x ∈ K, ∀ ρ : ZetaZero,
        sample ρ x = transform f ρ.val / (Real.sqrt (energy f) : ℝ)) :
    ∃ k : ℝ, 0 < k ∧ ∀ f : ℝ → ℂ, Admissible f → tsupport f ⊆ Icc (-A) A →
      k * energy f ≤ form f := by
  classical
  obtain ⟨S, k, hk, hhead⟩ := finite_samples_of_compact_separation hK sample hc hsep
  refine ⟨min 1 k, lt_min zero_lt_one hk, ?_⟩
  intro f hf hs
  have hE : 0 ≤ energy f := integral_nonneg (fun _ => sq_nonneg _)
  by_cases hpos : 0 < energy f
  · by_cases hlow : form f ≤ energy f
    · obtain ⟨x, hx, heval⟩ := hwindow f hf hs hpos hlow
      have h := hhead x hx
      simp only [heval, Complex.normSq_div, Complex.normSq_ofReal, ← sq,
        Real.sq_sqrt hE, ← mul_div_assoc, ← Finset.sum_div] at h
      exact ((mul_le_mul_of_nonneg_right (min_le_right 1 k) hE).trans
        ((le_div_iff₀ hpos).mp h)).trans (spectral_head_le_form hRH hf S)
    · exact (mul_le_of_le_one_left hE (min_le_left 1 k)).trans (le_of_not_ge hlow)
  · rw [show energy f = 0 by linarith, mul_zero]
    exact positive_of_riemannHypothesis hRH f hf.1 hf.2

end GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap
