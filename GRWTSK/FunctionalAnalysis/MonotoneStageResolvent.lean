/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.CoerciveStageInverse
import GRWTSK.FunctionalAnalysis.MonotoneResolventTail
import Mathlib.Analysis.Normed.Operator.Completeness
import Mathlib.Topology.Order.MonotoneConvergence

/-!
# Constructing the exact resolvent from monotone bounded stages

The actual shifted inverses form a strongly Cauchy sequence because their
quadratic values decrease and control the squared difference of outputs.
The resulting bounded linear map is characterized as the unique minimizer
of the supremum form. Compact Fourier-tail control then upgrades convergence
to operator norm. No exact minimizer or strong-convergence hypothesis is used.
-/

noncomputable section

open Filter Set
open scoped Topology ComplexInnerProductSpace

namespace GRWTSK.FunctionalAnalysis.MonotoneStageResolvent

open CoerciveStageInverse CompactResolventConvergence MonotoneFormFloor

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]

/-- Monotonicity of the actual stage forms controls differences of inverse
outputs by a decreasing scalar inverse quadratic value. -/
theorem inverse_difference_bound {A : ℕ → E →L[ℂ] E} {B s : ℝ}
    (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hmono : ∀ x, Monotone (fun n => quadratic (A n) x))
    (h : E) {n m : ℕ} (hnm : n ≤ m) :
    (s - B) * ‖inverse (A m) s h - inverse (A n) s h‖ ^ 2 ≤
      (inner ℂ h (inverse (A n) s h)).re -
        (inner ℂ h (inverse (A m) s h)).re := by
  have hg := inverse_energy_gap (hA n) hs (hlower n) h (inverse (A m) s h)
  have he := inverse_energy_value (hA m) hs (hlower m) h
  have hm := hmono (inverse (A m) s h) hnm
  linarith

/-- These inverse quadratic values are nonnegative by coercivity. -/
theorem inverse_inner_nonneg {A : E →L[ℂ] E} {B s : ℝ} (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h : E) :
    0 ≤ (inner ℂ h (inverse A s h)).re := by
  have he : quadratic (shifted A s) (inverse A s h) =
      (inner ℂ h (inverse A s h)).re := by
    unfold quadratic
    rw [shifted_inverse_apply hs hlower]
    simpa only [RCLike.re_eq_complex_re] using (inner_re_symm (𝕜 := ℂ) _ _)
  rw [quadratic_shifted] at he
  have hl := hlower (inverse A s h)
  have hp := mul_nonneg (sub_pos.mpr hs).le (sq_nonneg ‖inverse A s h‖)
  linarith

/-- Strong Cauchy convergence is proved from scalar monotone convergence,
before any compactness hypothesis enters. -/
theorem inverse_cauchySeq {A : ℕ → E →L[ℂ] E} {B s : ℝ}
    (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hmono : ∀ x, Monotone (fun n => quadratic (A n) x)) (h : E) :
    CauchySeq (fun n => inverse (A n) s h) := by
  let b : ℕ → ℝ := fun n => (inner ℂ h (inverse (A n) s h)).re
  have hanti : Antitone b := by
    intro n m hnm
    have hg := inverse_difference_bound hA hs hlower hmono h hnm
    have hn := mul_nonneg (sub_pos.mpr hs).le
      (sq_nonneg ‖inverse (A m) s h - inverse (A n) s h‖)
    dsimp [b]
    linarith
  have hb : BddBelow (range b) := by
    refine ⟨0, ?_⟩
    rintro _ ⟨n, rfl⟩
    exact inverse_inner_nonneg hs (hlower n) h
  have hbc : CauchySeq b := (tendsto_atTop_ciInf hanti hb).cauchySeq
  have hdist (n m : ℕ) :
      (s - B) * dist (inverse (A n) s h) (inverse (A m) s h) ^ 2 ≤ dist (b n) (b m) := by
    rcases le_total n m with hnm | hmn
    · have hg := inverse_difference_bound hA hs hlower hmono h hnm
      rw [dist_eq_norm, norm_sub_rev, Real.dist_eq, abs_of_nonneg (sub_nonneg.mpr (hanti hnm))]
      exact hg
    · have hg := inverse_difference_bound hA hs hlower hmono h hmn
      rw [dist_eq_norm, Real.dist_eq, abs_of_nonpos (sub_nonpos.mpr (hanti hmn))]
      dsimp [b]
      linarith
  apply Metric.cauchySeq_iff.mpr
  intro ε hε
  obtain ⟨N, hN⟩ := Metric.cauchySeq_iff.mp hbc ((s - B) * ε ^ 2)
    (mul_pos (sub_pos.mpr hs) (sq_pos_of_pos hε))
  refine ⟨N, fun n hn m hm => ?_⟩
  have hd := (hdist n m).trans_lt (hN n hn m hm)
  have hsq := (mul_lt_mul_iff_right₀ (sub_pos.mpr hs)).mp hd
  nlinarith [dist_nonneg (x := inverse (A n) s h) (y := inverse (A m) s h)]

/-- Uniform coercive bounds make the pointwise strong limit an actual
bounded complex linear map. -/
theorem exists_strong_inverse_limit {A : ℕ → E →L[ℂ] E} {B s : ℝ}
    (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hmono : ∀ x, Monotone (fun n => quadratic (A n) x)) :
    ∃ R : E →L[ℂ] E, ∀ h,
      Tendsto (fun n => inverse (A n) s h) atTop (𝓝 (R h)) := by
  classical
  have hex (h : E) : ∃ v, Tendsto (fun n => inverse (A n) s h) atTop (𝓝 v) :=
    cauchySeq_tendsto_of_complete (inverse_cauchySeq hA hs hlower hmono h)
  choose r hr using hex
  have hbounded : Bornology.IsBounded (range (fun n => inverse (A n) s)) := by
    apply isBounded_iff_forall_norm_le.mpr
    refine ⟨(s - B)⁻¹, ?_⟩
    rintro _ ⟨n, rfl⟩
    exact inverse_opNorm_bound hs (hlower n)
  let R : E →L[ℂ] E := ContinuousLinearMap.ofTendstoOfBoundedRange r
    (fun n => inverse (A n) s) (tendsto_pi_nhds.mpr hr) hbounded
  exact ⟨R, hr⟩

/-- The strong limit inherits symmetry from the actual inverse maps. -/
theorem strong_limit_symmetric {A : ℕ → E →L[ℂ] E} {R : E →L[ℂ] E} {B s : ℝ}
    (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hstrong : ∀ h, Tendsto (fun n => inverse (A n) s h) atTop (𝓝 (R h))) :
    R.IsSymmetric := by
  intro x y
  have hl : Tendsto (fun n => inner ℂ (inverse (A n) s x) y) atTop (𝓝 (inner ℂ (R x) y)) :=
    (hstrong x).inner (tendsto_const_nhds (x := y))
  have hr : Tendsto (fun n => inner ℂ x (inverse (A n) s y)) atTop (𝓝 (inner ℂ x (R y))) :=
    (tendsto_const_nhds (x := x)).inner (hstrong y)
  have he : (fun n => inner ℂ (inverse (A n) s x) y) =
      fun n => inner ℂ x (inverse (A n) s y) :=
    funext fun n => (inverse_symmetric (hA n) hs (hlower n)).apply_clm x y
  rw [he] at hl
  exact tendsto_nhds_unique hl hr

/-- Passing the finite completed-square inequality to the strong limit gives
the coercive gap against every vector of the actual supremum domain. -/
theorem strong_limit_energy_gap {A : ℕ → E →L[ℂ] E} {R : E →L[ℂ] E} {B s : ℝ}
    (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hstrong : ∀ h, Tendsto (fun n => inverse (A n) s h) atTop (𝓝 (R h)))
    (h : E) {v : E} (hv : v ∈ limitDomain (fun n => quadratic (A n))) :
    (s - B) * ‖v - R h‖ ^ 2 ≤
      limitValue (fun n => quadratic (A n)) v + resolventPerturbation (𝕜 := ℂ) s h v +
        (inner ℂ h (R h)).re := by
  have hb : Tendsto (fun n => (inner ℂ h (inverse (A n) s h)).re) atTop
      (𝓝 (inner ℂ h (R h)).re) :=
    Complex.continuous_re.continuousAt.tendsto.comp
      ((tendsto_const_nhds (x := h)).inner (hstrong h))
  have hlim : Tendsto
      (fun n => (s - B) * ‖v - inverse (A n) s h‖ ^ 2 -
        (inner ℂ h (inverse (A n) s h)).re) atTop
      (𝓝 ((s - B) * ‖v - R h‖ ^ 2 - (inner ℂ h (R h)).re)) :=
    ((((tendsto_const_nhds (x := v)).sub (hstrong h)).norm.pow 2).const_mul (s - B)).sub hb
  have hle := le_of_tendsto hlim (Eventually.of_forall fun n => by
    have hg := inverse_energy_gap (hA n) hs (hlower n) h v
    have hh := head_le_limit hv n
    show (s - B) * ‖v - inverse (A n) s h‖ ^ 2 -
        (inner ℂ h (inverse (A n) s h)).re ≤
      limitValue (fun n => quadratic (A n)) v + resolventPerturbation (𝕜 := ℂ) s h v
    linarith)
  linarith

/-- Fixed-head continuity proves that the constructed strong limit is in the
proper supremum domain and attains the exact variational minimum. -/
theorem strong_limit_isUniqueMinimizer
    {A : ℕ → E →L[ℂ] E} {R : E →L[ℂ] E} {B s : ℝ}
    (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hmono : ∀ x, Monotone (fun n => quadratic (A n) x))
    (hstrong : ∀ h, Tendsto (fun n => inverse (A n) s h) atTop (𝓝 (R h))) (h : E) :
    IsUniqueMinimizer
      (fun v => limitValue (fun n => quadratic (A n)) v +
        resolventPerturbation (𝕜 := ℂ) s h v)
      (limitDomain (fun n => quadratic (A n))) (R h) := by
  have hb : Tendsto (fun n => (inner ℂ h (inverse (A n) s h)).re) atTop
      (𝓝 (inner ℂ h (R h)).re) :=
    Complex.continuous_re.continuousAt.tendsto.comp
      ((tendsto_const_nhds (x := h)).inner (hstrong h))
  have hhead (K : ℕ) : quadratic (A K) (R h) ≤
      -(inner ℂ h (R h)).re - resolventPerturbation (𝕜 := ℂ) s h (R h) := by
    have hlim := ((((continuous_quadratic (A K)).tendsto (R h)).comp (hstrong h)).add
      (((continuous_resolventPerturbation (𝕜 := ℂ) s h).tendsto (R h)).comp (hstrong h))).add hb
    have hle : quadratic (A K) (R h) + resolventPerturbation (𝕜 := ℂ) s h (R h) +
        (inner ℂ h (R h)).re ≤ 0 := by
      apply le_of_tendsto hlim
      filter_upwards [eventually_ge_atTop K] with n hn
      have hm := hmono (inverse (A n) s h) hn
      have he := inverse_energy_value (hA n) hs (hlower n) h
      change quadratic (A K) (inverse (A n) s h) +
        resolventPerturbation (𝕜 := ℂ) s h (inverse (A n) s h) +
          (inner ℂ h (inverse (A n) s h)).re ≤ 0
      linarith
    linarith
  have hdom := mem_limitDomain_of_bound hhead
  have henergy := limitValue_le_of_bound hhead
  refine ⟨hdom, ?_, ?_⟩
  · intro v hv
    have hg := strong_limit_energy_gap hA hs hlower hstrong h hv
    have hn := mul_nonneg (sub_pos.mpr hs).le (sq_nonneg ‖v - R h‖)
    linarith
  · intro v hv hsmall
    have hg := strong_limit_energy_gap hA hs hlower hstrong h hv
    have hnonpos : (s - B) * ‖v - R h‖ ^ 2 ≤ 0 := by linarith
    have hn : ‖v - R h‖ ^ 2 ≤ 0 := by
      have hg0 : (s - B) * ‖v - R h‖ ^ 2 ≤ (s - B) * 0 := by simpa using hnonpos
      exact (mul_le_mul_iff_right₀ (sub_pos.mpr hs)).mp hg0
    have hz : ‖v - R h‖ = 0 := by nlinarith [norm_nonneg (v - R h)]
    exact sub_eq_zero.mp (norm_eq_zero.mp hz)

/-- Compact tail approximation and the inverse energy bounds make the
constructed strong limit compact. Individual bounded-stage inverses need
not be compact. -/
theorem strong_limit_isCompact_of_tail
    {A : ℕ → E →L[ℂ] E} {R : E →L[ℂ] E} {B s : ℝ}
    (hB : 0 ≤ B) (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hmono : ∀ x, Monotone (fun n => quadratic (A n) x))
    (htail : ∀ D : ℝ, 0 < D →
      ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
        ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
          D * ‖f - K f‖ ^ 2 ≤ quadratic (A n) f + B * ‖f‖ ^ 2)
    (hstrong : ∀ h, Tendsto (fun n => inverse (A n) s h) atTop (𝓝 (R h))) :
    IsCompactOperator R := by
  let M : ℝ := 2 / (s - B)
  have hM : 0 ≤ M := div_nonneg (by norm_num) (sub_pos.mpr hs).le
  have hbounds (n : ℕ) (h : E) (hh : ‖h‖ ≤ 1) :
      ‖inverse (A n) s h‖ ≤ M ∧ quadratic (A n) (inverse (A n) s h) ≤ 2 * M :=
    minimizer_norm_energy_bounds hB hs (quadratic_zero (A n))
      (hlower n _) hh ((inverse_isUniqueMinimizer (hA n) hs (hlower n) h).minimal 0 (mem_univ 0))
  have hnorm (h : E) (hh : ‖h‖ ≤ 1) : ‖R h‖ ≤ M :=
    le_of_tendsto (hstrong h).norm (Eventually.of_forall fun n => (hbounds n h hh).1)
  have henergy (n : ℕ) (h : E) (hh : ‖h‖ ≤ 1) : quadratic (A n) (R h) ≤ 2 * M := by
    have hb := limit_bound_of_subsequence hmono (fun n => continuous_quadratic (A n))
      strictMono_id (hstrong h) (fun n => (hbounds n h hh).2)
    exact (head_le_limit hb.1 n).trans hb.2
  exact LowBandCompactness.isCompactOperator_of_compactApproximation
    (LowBandCompactness.compactApproximation_of_tail_control hB htail) hM hnorm henergy

/-- The actual monotone bounded stages construct an exact symmetric
variational resolvent and converge to it in operator norm under compact tail
control. Neither finite-stage nor exact minimizing maps are assumed. -/
theorem exists_norm_resolvent_limit {A : ℕ → E →L[ℂ] E} {B s : ℝ}
    (hB : 0 ≤ B) (hA : ∀ n, (A n).IsSymmetric) (hs : B < s)
    (hlower : ∀ n x, -B * ‖x‖ ^ 2 ≤ quadratic (A n) x)
    (hmono : ∀ x, Monotone (fun n => quadratic (A n) x))
    (htail : ∀ D : ℝ, 0 < D →
      ∃ K : E →L[ℂ] E, IsCompactOperator K ∧
        ∃ N : ℕ, ∀ n, N ≤ n → ∀ f : E,
          D * ‖f - K f‖ ^ 2 ≤ quadratic (A n) f + B * ‖f‖ ^ 2) :
    ∃ R : E →L[ℂ] E, R.IsSymmetric ∧ IsCompactOperator R ∧
      (∀ h, IsUniqueMinimizer
        (fun v => limitValue (fun n => quadratic (A n)) v +
          resolventPerturbation (𝕜 := ℂ) s h v)
        (limitDomain (fun n => quadratic (A n))) (R h)) ∧
      Tendsto (fun n => inverse (A n) s) atTop (𝓝 R) := by
  obtain ⟨R, hstrong⟩ := exists_strong_inverse_limit hA hs hlower hmono
  have hsym := strong_limit_symmetric hA hs hlower hstrong
  have hexact := strong_limit_isUniqueMinimizer hA hs hlower hmono hstrong
  have hcompact := strong_limit_isCompact_of_tail hB hA hs hlower hmono htail hstrong
  refine ⟨R, hsym, hcompact, hexact, ?_⟩
  apply MonotoneResolventTail.norm_resolvent_convergence_of_tail hB hs hmono
    (fun n => continuous_quadratic (A n)) (fun n => quadratic_zero (A n)) hlower htail
    (fun h n f => (inverse_isUniqueMinimizer (hA n) hs (hlower n) h).minimal f (mem_univ f))
    hexact
  · exact fun n x y => (inverse_symmetric (hA n) hs (hlower n)).apply_clm x y
  · exact fun x y => hsym.apply_clm x y

end GRWTSK.FunctionalAnalysis.MonotoneStageResolvent
