/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.LowBandCompactness

/-!
# Variational floor and norm-resolvent convergence from compact tail estimates

This combines the compact low-band approximation theorem with the variational
limit and operator-norm upgrade. Strong convergence, compactness of the exact
inverse, and compactness of the varying inverse images are conclusions here.
The inputs retain the actual compact tail estimate, a common lower bound, and
the finite/exact variational characterization of the shifted inverse maps.

The consumer is the interval Weil operator argument for `grwtsk/math#1864`.
The physical Fourier-tail estimate and the closed-form realization must still
be provided for the chosen signed arithmetic operator. No sign premise on its
unshifted spectral floor is introduced.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.FunctionalAnalysis.MonotoneResolventTail

open MonotoneFormFloor LowBandCompactness CompactResolventConvergence

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]

/-- Canonical variational bottoms increase to the canonical exact bottom.
All near-minimizer hypotheses are derived from the infimum definition and the
common lower bound. The only nontriviality input is one normalized vector in
the finite-energy exact domain. -/
theorem canonical_floor_convergence_of_tail {q : ℕ → E → ℝ} {B : ℝ}
    (hB : 0 ≤ B)
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n))
    (hlower : ∀ n f, -B * ‖f‖ ^ 2 ≤ q n f)
    (hne : ∃ f ∈ limitDomain q, ‖f‖ = 1)
    (htail : ∀ D : ℝ, 0 < D →
      ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
        ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
          D * ‖f - K f‖ ^ 2 ≤ q n f + B * ‖f‖ ^ 2) :
    Monotone (fun n => unitBottom (q n) Set.univ) ∧
      Tendsto (fun n => unitBottom (q n) Set.univ) atTop
        (𝓝 (unitBottom (limitValue q) (limitDomain q))) := by
  have hunit : ∃ f ∈ (Set.univ : Set E), ‖f‖ = 1 := by
    obtain ⟨f, _, hf⟩ := hne
    exact ⟨f, Set.mem_univ _, hf⟩
  have hstage (n : ℕ) : IsUnitBottom (q n) Set.univ (unitBottom (q n) Set.univ) := by
    apply IsUnitBottom.of_lower_bound (q n) Set.univ hunit (-B)
    intro f _ hf
    simpa only [hf, one_pow, mul_one] using hlower n f
  have hexact : IsUnitBottom (limitValue q) (limitDomain q)
      (unitBottom (limitValue q) (limitDomain q)) := by
    apply IsUnitBottom.of_lower_bound _ _ hne (-B)
    intro f hf hnorm
    have h := (hlower 0 f).trans (head_le_limit hf 0)
    simpa only [hnorm, one_pow, mul_one] using h
  exact ⟨stageBottom_monotone hmono hstage,
    tendsto_stageBottom hmono hcont (unitEnergyCompact_of_tail_control hB htail) hstage hexact⟩

/-- A compact tail estimate, a common lower bound, and the actual variational
inverse maps imply operator-norm convergence. No strong-convergence or
compactness-of-inverses premise is assumed: those are derived from the stated
energy estimates and uniqueness of the exact shifted minimizers. -/
theorem norm_resolvent_convergence_of_tail
    {q : ℕ → E → ℝ} {B s : ℝ}
    {T : ℕ → E →L[ℂ] E} {R : E →L[ℂ] E}
    (hB : 0 ≤ B) (hs : B < s)
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n))
    (hqzero : ∀ n, q n 0 = 0)
    (hlower : ∀ n f, -B * ‖f‖ ^ 2 ≤ q n f)
    (htail : ∀ D : ℝ, 0 < D →
      ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
        ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
          D * ‖f - K f‖ ^ 2 ≤ q n f + B * ‖f‖ ^ 2)
    (hstage : ∀ h n f,
      q n (T n h) + resolventPerturbation (𝕜 := ℂ) s h (T n h) ≤
        q n f + resolventPerturbation (𝕜 := ℂ) s h f)
    (hexact : ∀ h, IsUniqueMinimizer
      (fun f => limitValue q f + resolventPerturbation (𝕜 := ℂ) s h f)
      (limitDomain q) (R h))
    (hT : ∀ n x y, inner ℂ (T n x) y = inner ℂ x (T n y))
    (hR : ∀ x y, inner ℂ (R x) y = inner ℂ x (R y)) :
    Tendsto T atTop (𝓝 R) := by
  let M : ℝ := 2 / (s - B)
  let C : ℝ := 2 * M
  have hM : 0 ≤ M := div_nonneg (by norm_num) (sub_pos.mpr hs).le
  have happrox := compactApproximation_of_tail_control hB htail
  have hstageBounds (n : ℕ) (h : E) (hnorm : ‖h‖ ≤ 1) :
      ‖T n h‖ ≤ M ∧ q n (T n h) ≤ C := by
    exact minimizer_norm_energy_bounds hB hs (hqzero n)
      (hlower n (T n h)) hnorm (hstage h n 0)
  have hTcompact : UnitImageCompact T :=
    unitImageCompact_of_compactApproximation happrox hM
      (fun n h hh => (hstageBounds n h hh.le).1)
      (fun n h hh => (hstageBounds n h hh.le).2)
  have hzeroDom : (0 : E) ∈ limitDomain q :=
    mem_limitDomain_of_bound (fun n => (hqzero n).le)
  have hzeroValue : limitValue q (0 : E) = 0 := by
    apply le_antisymm
    · exact limitValue_le_of_bound (fun n => (hqzero n).le)
    · simpa only [hqzero] using head_le_limit hzeroDom 0
  have hexactBounds (h : E) (hnorm : ‖h‖ ≤ 1) :
      ‖R h‖ ≤ M ∧ limitValue q (R h) ≤ C := by
    have hlow := (hlower 0 (R h)).trans (head_le_limit (hexact h).mem 0)
    exact minimizer_norm_energy_bounds hB hs hzeroValue hlow hnorm
      ((hexact h).minimal 0 hzeroDom)
  have hRcompact : IsCompactOperator R :=
    isCompactOperator_of_compactApproximation happrox hM
      (fun h hh => (hexactBounds h hh).1)
      (fun n h hh => (head_le_limit (hexact h).mem n).trans (hexactBounds h hh).2)
  exact tendsto_of_variational_resolvents q s hmono hcont hstage hexact hT hR hTcompact hRcompact

end GRWTSK.FunctionalAnalysis.MonotoneResolventTail
