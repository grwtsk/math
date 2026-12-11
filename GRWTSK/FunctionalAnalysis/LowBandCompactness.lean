/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.MonotoneFormFloor
import GRWTSK.FunctionalAnalysis.CompactResolventConvergence
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Normed.Operator.Compact.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Basic
import Mathlib.Topology.Sequences
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Compact low-band approximations prevent escape at increasing stages

For every bound on norm and retained energy, suppose sufficiently late stages
admit a compact linear approximation with arbitrarily small norm error. Then
every bounded-energy sequence at increasing stages has a strongly convergent
subsequence. The proof constructs finite covers, including the finitely many
early vectors, and uses completeness only after establishing total boundedness.

The consumer is the interval Weil operator convergence argument in issue 1864.
The actual Fourier band kernels and their energy-tail estimate are separate
physical inputs; this file proves the compactness implication from those inputs.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.FunctionalAnalysis.LowBandCompactness

variable {E : Type*} [NormedAddCommGroup E]

section Normed

variable [NormedSpace ℂ E]

/-- Compact approximation uniformly over a norm and energy ball, once the
retained stage is sufficiently large. -/
def CompactApproximation (q : ℕ → E → ℝ) : Prop :=
  ∀ M : ℝ, 0 ≤ M → ∀ C ε : ℝ, 0 < ε →
    ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
      ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
        ‖f‖ ≤ M → q n f ≤ C → ‖f - K f‖ < ε

/-- Compact low-band approximations give total boundedness for sequences whose
stage indices tend to infinity. No compactness of any individual energy ball
for a fixed bounded stage is assumed. -/
theorem totallyBounded_range_of_compactApproximation {q : ℕ → E → ℝ}
    (happrox : CompactApproximation q) {u : ℕ → E} {j : ℕ → ℕ} {M C : ℝ}
    (hM : 0 ≤ M) (hj : Tendsto j atTop atTop)
    (hnorm : ∀ n, ‖u n‖ ≤ M) (henergy : ∀ n, q (j n) (u n) ≤ C) :
    TotallyBounded (Set.range u) := by
  classical
  apply Metric.totallyBounded_iff.mpr
  intro ε hε
  obtain ⟨K, hK, N, hN⟩ := happrox M hM C (ε / 2) (by linarith)
  obtain ⟨N₀, hN₀⟩ := eventually_atTop.mp (hj.eventually (eventually_ge_atTop N))
  let S : Set E := closure (K '' Metric.closedBall 0 M)
  have hS : IsCompact S :=
    hK.isCompact_closure_image_closedBall (f := K.toLinearMap) M
  obtain ⟨F, hF, hcover⟩ :=
    Metric.totallyBounded_iff.mp hS.totallyBounded (ε / 2) (by linarith)
  let early : Set E := u '' (↑(Finset.range N₀) : Set ℕ)
  have hearly : early.Finite := (Finset.finite_toSet _).image u
  refine ⟨early ∪ F, hearly.union hF, ?_⟩
  rintro _ ⟨n, rfl⟩
  by_cases hn : n < N₀
  · refine Set.mem_iUnion.mpr ⟨u n, Set.mem_iUnion.mpr ⟨Or.inl ?_, ?_⟩⟩
    · exact ⟨n, by simpa using hn, rfl⟩
    · simpa only [Metric.mem_ball, dist_self] using hε
  · have hlate : N₀ ≤ n := Nat.le_of_not_gt hn
    have hnear : dist (u n) (K (u n)) < ε / 2 := by
      simpa only [dist_eq_norm] using hN (j n) (hN₀ n hlate) (u n) (hnorm n) (henergy n)
    have hin : K (u n) ∈ S := by
      apply subset_closure
      refine ⟨u n, ?_, rfl⟩
      simpa only [Metric.mem_closedBall, dist_zero_right] using hnorm n
    obtain ⟨y, hy⟩ := Set.mem_iUnion.mp (hcover hin)
    obtain ⟨hy, hball⟩ := Set.mem_iUnion.mp hy
    refine Set.mem_iUnion.mpr ⟨y, Set.mem_iUnion.mpr ⟨Or.inr hy, ?_⟩⟩
    change dist (u n) y < ε
    calc
      dist (u n) y ≤ dist (u n) (K (u n)) + dist (K (u n)) y := dist_triangle _ _ _
      _ < ε / 2 + ε / 2 := add_lt_add hnear hball
      _ = ε := by ring

variable [CompleteSpace E]

/-- The closure of a varying-stage bounded-energy sequence is compact. -/
theorem isCompact_closure_range_of_compactApproximation {q : ℕ → E → ℝ}
    (happrox : CompactApproximation q) {u : ℕ → E} {j : ℕ → ℕ} {M C : ℝ}
    (hM : 0 ≤ M) (hj : Tendsto j atTop atTop)
    (hnorm : ∀ n, ‖u n‖ ≤ M) (henergy : ∀ n, q (j n) (u n) ≤ C) :
    IsCompact (closure (Set.range u)) := by
  exact isCompact_iff_totallyBounded_isComplete.mpr
    ⟨(totallyBounded_range_of_compactApproximation happrox hM hj hnorm henergy).closure,
      isClosed_closure.isComplete⟩

/-- A strongly convergent subsequence follows from the explicit low-band
approximation property and completeness of the ambient normed space. -/
theorem exists_subsequence_of_compactApproximation {q : ℕ → E → ℝ}
    (happrox : CompactApproximation q) {u : ℕ → E} {j : ℕ → ℕ} {M C : ℝ}
    (hM : 0 ≤ M) (hj : Tendsto j atTop atTop)
    (hnorm : ∀ n, ‖u n‖ ≤ M) (henergy : ∀ n, q (j n) (u n) ≤ C) :
    ∃ φ : ℕ → ℕ, StrictMono φ ∧
      ∃ f : E, Tendsto (fun n => u (φ n)) atTop (𝓝 f) := by
  have hc := isCompact_closure_range_of_compactApproximation happrox hM hj hnorm henergy
  obtain ⟨f, _, φ, hφ, hlim⟩ := hc.tendsto_subseq (fun n => subset_closure (mem_range_self n))
  exact ⟨φ, hφ, f, hlim⟩

/-- The low-band criterion supplies the exact compactness hypothesis consumed
by the monotone spectral-floor theorem. -/
theorem unitEnergyCompact_of_compactApproximation {q : ℕ → E → ℝ}
    (happrox : CompactApproximation q) : MonotoneFormFloor.UnitEnergyCompact q := by
  intro u C hnorm henergy
  exact exists_subsequence_of_compactApproximation happrox (M := 1) (by norm_num)
    (j := id) tendsto_id (fun n => (hnorm n).le) henergy

omit [CompleteSpace E] in
/-- An arbitrarily strong Fourier-tail-type estimate yields compact
approximation. The constant `B` pays for the complete bounded signed part. -/
theorem compactApproximation_of_tail_control {q : ℕ → E → ℝ} {B : ℝ}
    (hB : 0 ≤ B)
    (htail : ∀ D : ℝ, 0 < D →
      ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
        ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
          D * ‖f - K f‖ ^ 2 ≤ q n f + B * ‖f‖ ^ 2) :
    CompactApproximation q := by
  intro M hM C ε hε
  let D : ℝ := (max (C + B * M ^ 2) 0 + 1) / ε ^ 2
  have hεsq : 0 < ε ^ 2 := sq_pos_of_pos hε
  have hD : 0 < D := div_pos (by positivity) hεsq
  have hDvalue : D * ε ^ 2 = max (C + B * M ^ 2) 0 + 1 :=
    div_mul_cancel₀ _ hεsq.ne'
  obtain ⟨K, hK, N, hN⟩ := htail D hD
  refine ⟨K, hK, N, ?_⟩
  intro n hn f hnorm henergy
  have hnormsq : ‖f‖ ^ 2 ≤ M ^ 2 := (sq_le_sq₀ (norm_nonneg f) hM).mpr hnorm
  have hupper : q n f + B * ‖f‖ ^ 2 ≤ C + B * M ^ 2 :=
    add_le_add henergy (mul_le_mul_of_nonneg_left hnormsq hB)
  have hstrict : D * ‖f - K f‖ ^ 2 < D * ε ^ 2 := by
    rw [hDvalue]
    exact (hN n hn f).trans hupper |>.trans_lt
      ((le_max_left _ _).trans_lt (lt_add_one _))
  have hsquares : ‖f - K f‖ ^ 2 < ε ^ 2 := (mul_lt_mul_iff_right₀ hD).mp hstrict
  exact (sq_lt_sq₀ (norm_nonneg _) hε.le).mp hsquares

/-- The coercive tail bound directly supplies bounded-energy compactness for
the spectral-floor consumer. -/
theorem unitEnergyCompact_of_tail_control {q : ℕ → E → ℝ} {B : ℝ}
    (hB : 0 ≤ B)
    (htail : ∀ D : ℝ, 0 < D →
      ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
        ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
          D * ‖f - K f‖ ^ 2 ≤ q n f + B * ‖f‖ ^ 2) :
    MonotoneFormFloor.UnitEnergyCompact q :=
  unitEnergyCompact_of_compactApproximation (compactApproximation_of_tail_control hB htail)

/-- A bounded response whose unit-ball images have bounded norm and bounded
energy at every head is compact. It is approximated in operator norm by the
compact responses `K ∘ R`; compactness of `R` is not assumed. -/
theorem isCompactOperator_of_compactApproximation {q : ℕ → E → ℝ}
    {R : E →L[ℂ] E} {M C : ℝ}
    (happrox : CompactApproximation q) (hM : 0 ≤ M)
    (hnorm : ∀ x, ‖x‖ ≤ 1 → ‖R x‖ ≤ M)
    (henergy : ∀ n x, ‖x‖ ≤ 1 → q n (R x) ≤ C) : IsCompactOperator R := by
  have hclosed : IsClosed {T : E →L[ℂ] E | IsCompactOperator T} :=
    isClosed_setOfPred_isCompactOperator
  apply hclosed.closure_subset
  apply Metric.mem_closure_iff.mpr
  intro ε hε
  obtain ⟨K, hK, N, hN⟩ := happrox M hM C (ε / 2) (by linarith)
  have hbound : ‖R - K.comp R‖ ≤ ε / 2 := by
    apply ContinuousLinearMap.opNorm_le_of_unit_norm (by linarith)
    intro x hx
    simpa only [sub_apply, ContinuousLinearMap.comp_apply] using
      (hN N le_rfl (R x) (hnorm x hx.le) (henergy N x hx.le)).le
  refine ⟨K.comp R, hK.comp_clm R, ?_⟩
  rw [dist_eq_norm]
  exact hbound.trans_lt (by linarith)

end Normed

section InnerProduct

variable [InnerProductSpace ℂ E] [CompleteSpace E]

/-- Uniform norm and retained-energy bounds for resolvent images supply the
image compactness required to upgrade strong convergence to operator norm. -/
theorem unitImageCompact_of_compactApproximation
    {q : ℕ → E → ℝ} {T : ℕ → E →L[ℂ] E} {M C : ℝ}
    (happrox : CompactApproximation q) (hM : 0 ≤ M)
    (hnorm : ∀ n x, ‖x‖ = 1 → ‖T n x‖ ≤ M)
    (henergy : ∀ n x, ‖x‖ = 1 → q n (T n x) ≤ C) :
    CompactResolventConvergence.UnitImageCompact T := by
  intro j hj x hx
  exact exists_subsequence_of_compactApproximation happrox hM hj
    (fun n => hnorm (j n) (x n) (hx n)) (fun n => henergy (j n) (x n) (hx n))

end InnerProduct

end GRWTSK.FunctionalAnalysis.LowBandCompactness
