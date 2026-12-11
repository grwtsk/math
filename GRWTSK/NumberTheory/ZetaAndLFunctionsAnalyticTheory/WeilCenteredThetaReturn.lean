/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredUniformSchur
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilThetaTranslateDensity

/-! # Returning the cofinal Schur bound through physical Schwartz translates

The Fourier-density step takes place in Lebesgue L². The remaining radical and
cutoff identities refer to the native signed arithmetic form on the actual
functions. A cutoff only needs to approximate a compact test minus one finite
linear combination of translates. -/

open MeasureTheory Filter FourierTransform SchwartzMap
open scoped SchwartzMap FourierTransform ContDiff Topology

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.UniformSchur

open GRWTSK.NumberTheory.WeilThetaTranslateDensity
open WeilQuadraticForm.SourcePrimeCorrelation

section

variable {M : ℝ} (hM : 0 ≤ M)
    (hw : CofinalAllowance M) (φ : 𝓢(ℝ, ℂ))
    (ha : AnalyticOnNhd ℝ (fun x : ℝ => 𝓕 φ x) Set.univ)
    {a : ℝ} (hne : 𝓕 φ a ≠ 0)
    (hpair : ∀ f ∈ compactTests, ∀ r ∈ translateSpan φ,
      form (f - (r : ℝ → ℂ)) = form f)
    (hcut : ∀ f ∈ compactTests, ∀ r ∈ translateSpan φ,
      ∃ z : ℕ → ℝ → ℂ, (∀ n, z n ∈ compactTests) ∧
        Tendsto (fun n => energy (z n)) atTop (𝓝 (energy (f - (r : ℝ → ℂ)))) ∧
        Tendsto (fun n => form (z n)) atTop (𝓝 (form (f - (r : ℝ → ℂ)))))

include hM hw ha hne hpair hcut

/-- The native return for a Schwartz packet with real-analytic transform and one
nonzero Fourier value. The cofinal matrix allowance, radical invariance, and
continuity under physical cutoffs are independent inputs. -/
theorem positive_of_cofinal_on_schwartz_translates :
    Positive := by
  let R : Set (ℝ → ℂ) := (fun r : 𝓢(ℝ, ℂ) => (r : ℝ → ℂ)) '' (translateSpan φ : Set _)
  apply positive_of_cofinal_and_dense_radical hM hw form R (fun _ _ => rfl)
  · rintro f hf _ ⟨r, hr, rfl⟩
    exact hpair f hf r hr
  · intro f hf
    let s : 𝓢(ℝ, ℂ) := hf.2.toSchwartzMap hf.1
    obtain ⟨r, hr, hlim⟩ := exists_translate_approximation φ (ae_ne_zero_of_analytic ha hne)
      (s.toLp 2 volume)
    refine ⟨fun n => (r n : ℝ → ℂ), fun n => ⟨⟨r n, hr n, rfl⟩, (r n).memLp 2 volume⟩, ?_⟩
    have he (n : ℕ) : energy (f - (r n : ℝ → ℂ)) = ‖s.toLp 2 volume - (r n).toLp 2 volume‖ ^ 2 := by
      change energy (⇑(s - r n)) = _
      exact energy_eq_norm_toLp_sq ((s - r n).memLp 2 volume)
    simp_rw [he]
    have hsub := (tendsto_const_nhds (x := s.toLp 2 volume)).sub hlim
    simpa using hsub.norm.pow 2
  · rintro f hf _ ⟨r, hr, rfl⟩
    exact hcut f hf r hr

/-- A variational return to strict finite-stage floors. The interval bottoms admit
compact smooth near-minimizers for the native arithmetic form. Strict nesting and
convergence of certified lower bottoms are spectral inputs. The operators below
act on Lebesgue L² of their actual intervals. -/
theorem exists_strict_window_stages
    (bottom : ℕ → ℝ) (lower : ℕ → ℕ → ℝ)
    (H : (L : ℕ) → ℕ → Lp ℂ 2 (volume.restrict (Set.Icc (-(L : ℝ)/2) (L/2 : ℝ))) →L[ℂ]
      Lp ℂ 2 (volume.restrict (Set.Icc (-(L : ℝ)/2) (L/2 : ℝ))))
    (happrox : ∀ L : ℕ, 1 ≤ L → ∀ ε : ℝ, 0 < ε → ∃ f ∈ compactTests,
      tsupport f ⊆ Set.Icc (-(L : ℝ)/2) (L/2 : ℝ) ∧ energy f = 1 ∧ form f < bottom L + ε)
    (hnest : ∀ L, 1 ≤ L → bottom (L + 1) < bottom L)
    (hlim : ∀ L, 1 ≤ L → Tendsto (lower L) atTop (𝓝 (bottom L)))
    (hstage : ∀ L J f, lower L J * ‖f‖ ^ 2 ≤ (inner ℂ f (H L J f)).re) :
    ∀ L : ℕ, 1 ≤ L → ∃ J : ℕ, 1 ≤ J ∧ ∃ μ : ℝ, 0 < μ ∧
      ∀ f, μ * ‖f‖ ^ 2 ≤ (inner ℂ f (H L J f)).re := by
  have hp := positive_of_cofinal_on_schwartz_translates hM hw φ ha hne hpair hcut
  have hn (L : ℕ) (hL : 1 ≤ L) : 0 ≤ bottom L := by
    by_contra! hneg
    obtain ⟨f, hf, _, _, hlt⟩ := happrox L hL (-bottom L) (neg_pos.mpr hneg)
    linarith [hp f hf.1 hf.2]
  intro L hL
  exact WeilRadicalSemiboundedness.exists_positive_window_floor
    (fun f => ‖f‖ ^ 2) (fun J f => (inner ℂ f (H L J f)).re)
    (lower L) (hn (L+1) (by omega)) (hnest L hL) (hlim L hL) (fun f => sq_nonneg _) (hstage L)

end

end GRWTSK.NumberTheory.WeilCenteredArithmetic.UniformSchur
