/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.MonotoneResolventTail
import GRWTSK.FunctionalAnalysis.MonotoneStageResolvent
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaNontrivial
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalFourierTails
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalFourierCompact
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalStageOperator
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalSignedOperator

/-!
# Spectral-floor and norm-resolvent convergence on actual supported complex L²

These statements use the literal increasing gamma Fourier integrals and their
proved maximal finite-energy domain. The fixed bounded map `B` is retained
unchanged at every stage. It may carry all signed prime, pole and contact terms.

Compact Fourier cutoffs are proved using the actual physical kernel and
Arzelà–Ascoli. The final existence theorem constructs the finite-stage inverses
and their exact compact variational limit. No minimizing maps, spectral
convergence, compactness of the exact resolvent, or sign of the unshifted bottom
is an input. The final specialization retains every active prime power and
both signed pole directions of the actual bounded arithmetic operator.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.NumberTheory.WeilIntervalConvergence

open WeilIntervalSupport WeilIntervalGammaForms WeilIntervalFourierTails
open GRWTSK.FunctionalAnalysis.MonotoneFormFloor
open GRWTSK.FunctionalAnalysis.MonotoneResolventTail
open GRWTSK.FunctionalAnalysis.CompactResolventConvergence

/-- Actual zero-extended complex L² vectors supported on the centered interval. -/
abbrev WindowL2 (L : ℝ) := ↥(window L)

instance completeSpace_windowL2 (L : ℝ) : CompleteSpace (WindowL2 L) := by
  change CompleteSpace ↥(supportedSubmodule (Set.Icc (-L / 2) (L / 2)))
  infer_instance

/-- The actual one-node gamma stage, restricted to the physical window. -/
def windowStage (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ)
    (f : WindowL2 L) : ℝ := signedStage B J (f : PhysicalL2)

/-- The maximal finite gamma-energy domain within the physical window. -/
def windowDomain (L : ℝ) : Set (WindowL2 L) :=
  {f | FiniteGammaEnergy (f : PhysicalL2)}

/-- The exact Fourier integral plus the unchanged signed bounded part. -/
def windowExact (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) (f : WindowL2 L) : ℝ :=
  signedExact B (f : PhysicalL2)

/-- Finite-stage variational bottoms are defined by infima over norm-one vectors. -/
def stageBottom (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ) : ℝ :=
  unitBottom (windowStage L B J) Set.univ

/-- The exact interval bottom uses the actual finite-energy domain. -/
def exactBottom (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) : ℝ :=
  unitBottom (windowExact L B) (windowDomain L)

/-- The abstract supremum domain is exactly the actual Fourier-energy domain. -/
theorem window_limitDomain (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) :
    limitDomain (windowStage L B) = windowDomain L := by
  ext f
  exact (finiteGammaEnergy_iff_signed_limitDomain B (f : PhysicalL2)).symm

/-- On its proper domain, the supremum is the literal signed Fourier form. -/
theorem window_limitValue (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2)
    {f : WindowL2 L} (hf : f ∈ windowDomain L) :
    limitValue (windowStage L B) f = windowExact L B f :=
  signed_limitValue_eq B hf

/-- The spectral bottom of the supremum is the bottom of the actual integral. -/
theorem exactBottom_eq_supremumBottom (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) :
    exactBottom L B = unitBottom (limitValue (windowStage L B))
      (limitDomain (windowStage L B)) := by
  rw [window_limitDomain]
  unfold exactBottom unitBottom
  congr 1
  ext v
  constructor
  · rintro ⟨f, hf, rfl⟩
    exact ⟨f, hf, window_limitValue L B hf.1⟩
  · rintro ⟨f, hf, rfl⟩
    exact ⟨f, hf, (window_limitValue L B hf.1).symm⟩

/-- Every positive window has a normalized actual finite-energy test. -/
theorem windowDomain_nontrivial {L : ℝ} (hL : 0 < L) :
    ∃ f ∈ windowDomain L, ‖f‖ = 1 := by
  obtain ⟨f, hf, hnorm, hfinite⟩ :=
    WeilIntervalGammaNontrivial.exists_unit_finiteGammaEnergy_window hL
  exact ⟨⟨f, hf⟩, hfinite, hnorm⟩

/-- Compact physical Fourier cutoffs with the exact high-band error estimate.
This is an operator property, not a scalar-symbol convergence hypothesis. -/
def HasCompactBandCutoffs (L : ℝ) : Prop :=
  ∀ T : ℝ, 0 < T → ∃ K : WindowL2 L →L[ℂ] WindowL2 L,
    IsCompactOperator K ∧ ∀ f : WindowL2 L,
      ‖f - K f‖ ^ 2 ≤ highBandMass T (f : PhysicalL2)

/-- The physical cutoff compactness and error estimate hold on every positive
window; this is supplied by the proved Fourier/Arzelà–Ascoli construction. -/
theorem hasCompactBandCutoffs {L : ℝ} (hL : 0 < L) : HasCompactBandCutoffs L :=
  fun _ hT => WeilIntervalFourierCompact.exists_compact_lowBand hL hT

/-- The literal gamma frequency-tail theorem and physical cutoff error give
the arbitrary-strength tail control required by the variational theorem. -/
theorem window_tail_control {L : ℝ} (hband : HasCompactBandCutoffs L)
    (B : PhysicalL2 →L[ℂ] PhysicalL2) (D : ℝ) (hD : 0 < D) :
    ∃ K : WindowL2 L →L[ℂ] WindowL2 L, IsCompactOperator K ∧
      ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : WindowL2 L,
        D * ‖f - K f‖ ^ 2 ≤ windowStage L B n f + ‖B‖ * ‖f‖ ^ 2 := by
  obtain ⟨N, T, hT, htail⟩ := exists_signed_highBandMass_bound B D
  obtain ⟨K, hK, herr⟩ := hband T hT
  refine ⟨K, hK, N, ?_⟩
  intro n hn f
  exact (mul_le_mul_of_nonneg_left (herr f) hD.le).trans (htail n hn (f : PhysicalL2))

/-- Actual interval spectral floors increase to the exact finite-energy bottom.
The bottom values, near-minimizers, gamma domain, scalar tail coercivity and
compactness of physical Fourier cutoffs are all derived. -/
theorem spectral_floor_convergence {L : ℝ} (hL : 0 < L)
    (B : PhysicalL2 →L[ℂ] PhysicalL2) :
    Monotone (stageBottom L B) ∧
      Tendsto (stageBottom L B) atTop (𝓝 (exactBottom L B)) := by
  have hne : ∃ f ∈ limitDomain (windowStage L B), ‖f‖ = 1 := by
    rw [window_limitDomain]
    exact windowDomain_nontrivial hL
  have h := canonical_floor_convergence_of_tail (q := windowStage L B) (norm_nonneg B)
    (fun f : WindowL2 L => signedStage_monotone B (f : PhysicalL2))
    (fun n => (continuous_signedStage B n).comp continuous_subtype_val)
    (fun n f => signedStage_lower B n (f : PhysicalL2)) hne
    (window_tail_control (hasCompactBandCutoffs hL) B)
  rw [← exactBottom_eq_supremumBottom L B] at h
  exact h

/-- Exact minimizing data transfer from the physical integral to the supremum
form used by the general variational convergence theorem. -/
theorem exactMinimizer_supremum {L : ℝ} (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (s : ℝ) (h u : WindowL2 L)
    (hu : IsUniqueMinimizer
      (fun f => windowExact L B f + resolventPerturbation (𝕜 := ℂ) s h f)
      (windowDomain L) u) :
    IsUniqueMinimizer
      (fun f => limitValue (windowStage L B) f + resolventPerturbation (𝕜 := ℂ) s h f)
      (limitDomain (windowStage L B)) u := by
  have hdom : u ∈ limitDomain (windowStage L B) := by
    rw [window_limitDomain]
    exact hu.mem
  refine ⟨hdom, ?_, ?_⟩
  · intro v hv
    rw [window_limitDomain] at hv
    simpa only [window_limitValue L B hu.mem, window_limitValue L B hv] using hu.minimal v hv
  · intro v hv hvalue
    rw [window_limitDomain] at hv
    rw [window_limitValue L B hu.mem, window_limitValue L B hv] at hvalue
    exact hu.unique v hv hvalue

/-- Operator-norm convergence of the physical interval shifted inverses.
The maps must be the symmetric minimizers of the actual finite and exact
signed forms. Existence of those maps is not asserted by this theorem.
Strong convergence and compactness of the exact inverse are derived. -/
theorem norm_resolvent_convergence {L : ℝ} (hL : 0 < L)
    (B : PhysicalL2 →L[ℂ] PhysicalL2) {s : ℝ} (hs : ‖B‖ < s)
    {T : ℕ → WindowL2 L →L[ℂ] WindowL2 L} {R : WindowL2 L →L[ℂ] WindowL2 L}
    (hstage : ∀ h n f,
      windowStage L B n (T n h) + resolventPerturbation (𝕜 := ℂ) s h (T n h) ≤
        windowStage L B n f + resolventPerturbation (𝕜 := ℂ) s h f)
    (hexact : ∀ h, IsUniqueMinimizer
      (fun f => windowExact L B f + resolventPerturbation (𝕜 := ℂ) s h f)
      (windowDomain L) (R h))
    (hT : ∀ n x y, inner ℂ (T n x) y = inner ℂ x (T n y))
    (hR : ∀ x y, inner ℂ (R x) y = inner ℂ x (R y)) :
    Tendsto T atTop (𝓝 R) := by
  exact norm_resolvent_convergence_of_tail (norm_nonneg B) hs
    (fun f : WindowL2 L => signedStage_monotone B (f : PhysicalL2))
    (fun n => (continuous_signedStage B n).comp continuous_subtype_val)
    (signedStage_zero B) (fun n f => signedStage_lower B n (f : PhysicalL2))
    (window_tail_control (hasCompactBandCutoffs hL) B) hstage
    (fun h => exactMinimizer_supremum B s h (R h) (hexact h))
    hT hR

/-- The constructed supremum minimizer is the minimizer of the literal
physical Fourier integral on its actual finite-energy domain. -/
theorem exactMinimizer_physical {L : ℝ} (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (s : ℝ) (h u : WindowL2 L)
    (hu : IsUniqueMinimizer
      (fun f => limitValue (windowStage L B) f + resolventPerturbation (𝕜 := ℂ) s h f)
      (limitDomain (windowStage L B)) u) :
    IsUniqueMinimizer
      (fun f => windowExact L B f + resolventPerturbation (𝕜 := ℂ) s h f)
      (windowDomain L) u := by
  have hdom : u ∈ windowDomain L := by
    rw [← window_limitDomain L B]
    exact hu.mem
  refine ⟨hdom, ?_, ?_⟩
  · intro v hv
    have hv' : v ∈ limitDomain (windowStage L B) := by
      rwa [window_limitDomain L B]
    simpa only [window_limitValue L B hdom, window_limitValue L B hv] using hu.minimal v hv'
  · intro v hv hvalue
    have hv' : v ∈ limitDomain (windowStage L B) := by
      rwa [window_limitDomain L B]
    apply hu.unique v hv'
    simpa only [window_limitValue L B hdom, window_limitValue L B hv] using hvalue

/-- The actual bounded interval stages construct a compact symmetric exact
variational resolvent and converge to it in operator norm. Its output is the
unique minimizer of the literal signed Fourier form. No inverse or minimizing
map is assumed to exist, and no unshifted spectral sign is assumed. -/
theorem exists_interval_norm_resolvent {L : ℝ} (hL : 0 < L)
    (B : PhysicalL2 →L[ℂ] PhysicalL2) (hB : B.IsSymmetric)
    {s : ℝ} (hs : ‖B‖ < s) :
    ∃ R : WindowL2 L →L[ℂ] WindowL2 L, R.IsSymmetric ∧ IsCompactOperator R ∧
      (∀ h, IsUniqueMinimizer
        (fun f => windowExact L B f + resolventPerturbation (𝕜 := ℂ) s h f)
        (windowDomain L) (R h)) ∧
      Tendsto (fun J => GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse
        (WeilIntervalStageOperator.stageOperator L B J) s) atTop (𝓝 R) := by
  have heq : (fun n => GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic
      (WeilIntervalStageOperator.stageOperator L B n)) = windowStage L B := by
    funext n f
    exact WeilIntervalStageOperator.stageOperator_quadratic L B n f
  have htail := window_tail_control (hasCompactBandCutoffs hL) B
  rw [← heq] at htail
  obtain ⟨R, hsym, hcompact, hmin, hconv⟩ :=
    GRWTSK.FunctionalAnalysis.MonotoneStageResolvent.exists_norm_resolvent_limit
      (norm_nonneg B) (WeilIntervalStageOperator.stageOperator_isSymmetric L B hB) hs
      (WeilIntervalStageOperator.stageOperator_lower L B)
      (WeilIntervalStageOperator.stageOperator_quadratic_monotone L B) htail
  refine ⟨R, hsym, hcompact, ?_, hconv⟩
  intro h
  apply exactMinimizer_physical B s h (R h)
  simpa only [heq] using hmin h

/-- Spectral floors for the complete physical interval Weil form converge
monotonically. All active prime powers, both pole directions and the contact
term are supplied by the concrete signed arithmetic operator. -/
theorem full_weil_spectral_floor_convergence {L : ℝ} (hL : 0 < L) :
    Monotone (stageBottom L (WeilIntervalSignedOperator.signedOperator L)) ∧
      Tendsto (stageBottom L (WeilIntervalSignedOperator.signedOperator L)) atTop
        (𝓝 (exactBottom L (WeilIntervalSignedOperator.signedOperator L))) :=
  spectral_floor_convergence hL (WeilIntervalSignedOperator.signedOperator L)

/-- The full signed interval Weil form has a constructed compact variational
resolvent, and its actual bounded-stage shifted inverses converge in operator
norm. The shift is required to exceed the norm of the fixed signed part. -/
theorem exists_full_weil_norm_resolvent {L : ℝ} (hL : 0 < L) {s : ℝ}
    (hs : ‖WeilIntervalSignedOperator.signedOperator L‖ < s) :
    ∃ R : WindowL2 L →L[ℂ] WindowL2 L, R.IsSymmetric ∧ IsCompactOperator R ∧
      (∀ h, IsUniqueMinimizer
        (fun f => windowExact L (WeilIntervalSignedOperator.signedOperator L) f +
          resolventPerturbation (𝕜 := ℂ) s h f)
        (windowDomain L) (R h)) ∧
      Tendsto (fun J => GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse
        (WeilIntervalStageOperator.stageOperator L
          (WeilIntervalSignedOperator.signedOperator L) J) s) atTop (𝓝 R) := by
  exact exists_interval_norm_resolvent hL (WeilIntervalSignedOperator.signedOperator L)
    (ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp
      (WeilIntervalSignedOperator.signedOperator_selfAdjoint L)) hs

end GRWTSK.NumberTheory.WeilIntervalConvergence
