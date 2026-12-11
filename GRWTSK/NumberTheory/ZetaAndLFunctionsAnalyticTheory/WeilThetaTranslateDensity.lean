/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Fourier.LpSpace
import Mathlib.Analysis.Distribution.AEEqOfIntegralContDiff
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.MeasureTheory.Topology
import Mathlib.Analysis.InnerProductSpace.Projection.Submodule

/-! # Density of physical translates used in the Weil radical argument

Fourier uniqueness here is with respect to Lebesgue measure on the real line.
The hypotheses concern the transform of the input packet, with no spectral
hypothesis on the Riemann zeta function. -/

open MeasureTheory Filter FourierTransform SchwartzMap
open scoped FourierTransform SchwartzMap ComplexInnerProductSpace ContDiff

namespace GRWTSK.NumberTheory.WeilThetaTranslateDensity

/-- The Fourier transform is injective on integrable functions modulo null sets. -/
theorem ae_zero_of_fourier_zero {f : ℝ → ℂ} (hf : Integrable f)
    (hzero : ∀ a, 𝓕 f a = 0) : ∀ᵐ x, f x = 0 := by
  apply ae_eq_zero_of_integral_contDiff_smul_eq_zero hf.locallyIntegrable
  intro g hg hgk
  have hc : HasCompactSupport (Complex.ofRealCLM ∘ g) := hgk.comp_left rfl
  have hd : ContDiff ℝ ∞ (Complex.ofRealCLM ∘ g) := by fun_prop
  let h : 𝓢(ℝ, ℂ) := hc.toSchwartzMap hd
  let k := 𝓕⁻ h
  have hswap : (∫ x, (𝓕 k x) * f x) = ∫ x, k x * (𝓕 f x) := by
    simpa using! VectorFourier.integral_bilin_fourierIntegral_eq_flip
      (ContinuousLinearMap.mul ℂ ℂ) (L := innerₗ ℝ)
      Real.continuous_fourierChar continuous_inner k.integrable hf
  have hk : 𝓕 k = h := fourier_fourierInv_eq h
  rw [hk] at hswap
  simpa [h, hzero, Complex.real_smul] using hswap

/-- A real-analytic Fourier transform which is nonzero at one point is nonzero a.e. -/
theorem ae_ne_zero_of_analytic {F : ℝ → ℂ} (ha : AnalyticOnNhd ℝ F Set.univ)
    {a : ℝ} (hne : F a ≠ 0) : ∀ᵐ x, F x ≠ 0 := by
  rcases ha.eqOn_zero_or_eventually_ne_zero_of_preconnected isPreconnected_univ with h | h
  · exact False.elim (hne (h (Set.mem_univ a)))
  · have he : ∀ᵐ x ∂(volume.restrict (Set.univ : Set ℝ)), F x ≠ 0 :=
      ae_restrict_le_codiscreteWithin MeasurableSet.univ h
    rwa [Measure.restrict_univ] at he

/-- The span of actual translates, in the physical complex L² norm, is dense. -/
theorem translateSpan_eq_top (φ : 𝓢(ℝ, ℂ)) (hn : ∀ᵐ x, 𝓕 φ x ≠ 0) :
    (Submodule.span ℂ (Set.range fun a : ℝ =>
      (φ.compSubConstCLM ℂ a).toLp 2)).topologicalClosure = ⊤ := by
  rw [Submodule.topologicalClosure_eq_top_iff, Submodule.eq_bot_iff]
  intro g hg
  let G := 𝓕 g
  let f : ℝ → ℂ := fun x => star (G x) * 𝓕 φ x
  have hprod : Integrable f := by
    apply (L2.integrable_inner (𝕜 := ℂ) G ((𝓕 φ).toLp 2)).congr
    filter_upwards [(𝓕 φ).coeFn_toLp 2 volume] with x hx
    simp [f, hx, RCLike.inner_apply, mul_comm]
  have hphase (a x : ℝ) : 𝓕 (φ.compSubConstCLM ℂ a) x =
      Real.fourierChar (- (x*a)) • 𝓕 φ x := by
    have hz := congrFun (VectorFourier.fourierIntegral_comp_add_right
      Real.fourierChar volume (innerₗ ℝ) (φ : ℝ → ℂ) (-a)) x
    change VectorFourier.fourierIntegral Real.fourierChar volume (innerₗ ℝ)
      (φ ∘ fun y => y - a) x = Real.fourierChar (-(x*a)) •
        VectorFourier.fourierIntegral Real.fourierChar volume (innerₗ ℝ) (φ : ℝ → ℂ) x
    simpa [← sub_eq_add_neg, Real.inner_apply, mul_comm] using hz
  have hu : ∀ a, 𝓕 f a = 0 := by
    intro a
    let s := φ.compSubConstCLM ℂ a
    have hperp : inner ℂ g (s.toLp 2) = 0 := inner_eq_zero_symm.mp
      (hg _ (Submodule.subset_span ⟨a,rfl⟩))
    rw [← Lp.inner_fourier_eq, SchwartzMap.toLp_fourier_eq, L2.inner_def] at hperp
    rw [Real.fourier_eq]
    refine (integral_congr_ae ?_).trans hperp
    filter_upwards [(𝓕 s).coeFn_toLp 2 volume] with x hx
    simp [f, G, hx, s, hphase, RCLike.inner_apply, Circle.smul_def,
      mul_comm, mul_left_comm]
  have hz : G = 0 := by
    rw [Lp.eq_zero_iff_ae_eq_zero]
    filter_upwards [ae_zero_of_fourier_zero hprod hu, hn] with x hx hn'
    have hx' : star (G x) = 0 := (mul_eq_zero.mp hx).resolve_right hn'
    simpa using hx'
  apply (Lp.fourierTransformₗᵢ ℝ ℂ).injective
  rw [map_zero]
  exact hz

/-- Finite linear combinations of the physical Schwartz translates, before passage to L². -/
noncomputable def translateSpan (φ : 𝓢(ℝ, ℂ)) : Submodule ℂ 𝓢(ℝ, ℂ) :=
  Submodule.span ℂ (Set.range fun a : ℝ => φ.compSubConstCLM ℂ a)

/-- Approximants can be chosen as actual Schwartz functions in the translate span. -/
theorem exists_translate_approximation (φ : 𝓢(ℝ, ℂ)) (hn : ∀ᵐ x, 𝓕 φ x ≠ 0)
    (g : Lp ℂ 2 (volume : Measure ℝ)) :
    ∃ r : ℕ → 𝓢(ℝ, ℂ), (∀ n, r n ∈ translateSpan φ) ∧
      Tendsto (fun n => (r n).toLp 2) atTop (nhds g) := by
  let T := (toLpCLM ℂ ℂ 2 (volume : Measure ℝ)).toLinearMap
  have hm : (translateSpan φ).map T = Submodule.span ℂ
      (Set.range fun a : ℝ => (φ.compSubConstCLM ℂ a).toLp 2) := by
    rw [translateSpan, Submodule.map_span, ← Set.range_comp']
    rfl
  have hd : g ∈ ((translateSpan φ).map T).topologicalClosure := by
    rw [hm, translateSpan_eq_top φ hn]
    trivial
  obtain ⟨y, hy, hlim⟩ := mem_closure_iff_seq_limit.mp hd
  choose r hr heq using hy
  refine ⟨r, hr, ?_⟩
  exact hlim.congr (fun n => (heq n).symm)

end GRWTSK.NumberTheory.WeilThetaTranslateDensity
