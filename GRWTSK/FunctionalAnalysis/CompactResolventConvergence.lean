/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.MonotoneFormFloor
import Mathlib.Analysis.InnerProductSpace.Continuous
import Mathlib.Analysis.Normed.Operator.Compact.Basic
import Mathlib.Topology.Order.OrderClosed
import Mathlib.Tactic.ByContra
import Mathlib.Tactic.Choose
import Mathlib.Tactic.Linarith

/-!
# Upgrading strong convergence of symmetric operators to operator norm

The input compactness is asymptotic: images of bounded vectors at stages tending
to infinity admit convergent subsequences. Individual finite-stage operators
need not be compact. In the interval Weil application, bounded-energy Fourier
tails supply this property for the shifted resolvents, while the exact
resolvent is compact. The analytic realization of those inputs is separate
from the operator-theoretic implication proved here.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.FunctionalAnalysis.CompactResolventConvergence

variable {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [InnerProductSpace 𝕜 E]

/-- At stages tending to infinity, images of normalized vectors have a strongly
convergent subsequence. No compactness is asserted for an individual stage. -/
def UnitImageCompact (T : ℕ → E →L[𝕜] E) : Prop :=
  ∀ (j : ℕ → ℕ), Tendsto j atTop atTop → ∀ x : ℕ → E,
    (∀ n, ‖x n‖ = 1) →
    ∃ φ : ℕ → ℕ, StrictMono φ ∧
      ∃ y : E, Tendsto (fun n => T (j (φ n)) (x (φ n))) atTop (𝓝 y)

/-- Subtracting one compact operator preserves asymptotic image compactness.
This supplies the compactness condition for resolvent errors from the actual
stage images and the compact limiting resolvent. -/
theorem UnitImageCompact.sub_compact {T : ℕ → E →L[𝕜] E} {R : E →L[𝕜] E}
    (hT : UnitImageCompact T) (hR : IsCompactOperator (R : E →ₗ[𝕜] E)) :
    UnitImageCompact (fun n => T n - R) := by
  intro j hj x hx
  obtain ⟨φ, hφ, u, hu⟩ := hT j hj x hx
  have hK := hR.isCompact_closure_image_closedBall (1 : ℝ)
  have hmem (n : ℕ) : R (x (φ n)) ∈
      closure ((R : E →ₗ[𝕜] E) '' Metric.closedBall 0 (1 : ℝ)) := by
    apply subset_closure
    refine ⟨x (φ n), ?_, rfl⟩
    simpa only [Metric.mem_closedBall, dist_zero_right, hx] using (le_rfl : (1 : ℝ) ≤ 1)
  obtain ⟨v, _, ψ, hψ, hv⟩ := hK.tendsto_subseq hmem
  refine ⟨φ ∘ ψ, hφ.comp hψ, u - v, ?_⟩
  simpa only [Function.comp_def, sub_apply] using
    (hu.comp hψ.tendsto_atTop).sub hv

/-- Strongly vanishing symmetric operators with asymptotically compact images
vanish uniformly on normalized vectors. Symmetry identifies every possible
strong limit of image witnesses with zero. -/
theorem eventually_unit_bound {T : ℕ → E →L[𝕜] E}
    (hsym : ∀ n x y, inner 𝕜 (T n x) y = inner 𝕜 x (T n y))
    (hstrong : ∀ x, Tendsto (fun n => T n x) atTop (𝓝 0))
    (hcompact : UnitImageCompact T) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n in atTop, ∀ x, ‖x‖ = 1 → ‖T n x‖ ≤ ε := by
  classical
  rw [eventually_atTop]
  by_contra! hbad
  choose j hj x hx hlarge using hbad
  have hjlim : Tendsto j atTop atTop := tendsto_atTop_mono hj tendsto_id
  obtain ⟨φ, hφ, y, hy⟩ := hcompact j hjlim x hx
  have hind : Tendsto (fun n => j (φ n)) atTop atTop := hjlim.comp hφ.tendsto_atTop
  have hfixed : Tendsto (fun n => T (j (φ n)) y) atTop (𝓝 0) :=
    (hstrong y).comp hind
  have hbound (n : ℕ) : ‖inner 𝕜 (T (j (φ n)) (x (φ n))) y‖ ≤
      ‖T (j (φ n)) y‖ := by
    rw [hsym]
    calc
      _ ≤ ‖x (φ n)‖ * ‖T (j (φ n)) y‖ := norm_inner_le_norm _ _
      _ = _ := by rw [hx, one_mul]
  have hzero : Tendsto (fun n => ‖inner 𝕜 (T (j (φ n)) (x (φ n))) y‖)
      atTop (𝓝 0) :=
    squeeze_zero (fun _ => norm_nonneg _) hbound (by simpa using hfixed.norm)
  have hinner : Tendsto (fun n => ‖inner 𝕜 (T (j (φ n)) (x (φ n))) y‖)
      atTop (𝓝 ‖inner 𝕜 y y‖) :=
    (hy.inner tendsto_const_nhds).norm
  have hyzero : y = 0 := inner_self_eq_zero.mp
    (norm_eq_zero.mp (tendsto_nhds_unique hinner hzero))
  subst y
  have hnorm : Tendsto (fun n => ‖T (j (φ n)) (x (φ n))‖) atTop (𝓝 0) := by
    simpa using hy.norm
  have hle : ε ≤ 0 := ge_of_tendsto' hnorm (fun n => (hlarge (φ n)).le)
  exact (not_le_of_gt hε) hle

/-- The norm upgrade is a conclusion, not an input. -/
theorem tendsto_norm_zero {T : ℕ → E →L[𝕜] E}
    (hsym : ∀ n x y, inner 𝕜 (T n x) y = inner 𝕜 x (T n y))
    (hstrong : ∀ x, Tendsto (fun n => T n x) atTop (𝓝 0))
    (hcompact : UnitImageCompact T) :
    Tendsto (fun n => ‖T n‖) atTop (𝓝 0) := by
  apply tendsto_order.2
  constructor
  · intro a ha
    exact Eventually.of_forall fun n => ha.trans_le (norm_nonneg (T n))
  · intro a ha
    have hevent := eventually_unit_bound hsym hstrong hcompact
      (ε := a / 2) (by linarith)
    filter_upwards [hevent] with n hn
    have hnorm : ‖T n‖ ≤ a / 2 :=
      ContinuousLinearMap.opNorm_le_of_unit_norm (by linarith) hn
    linarith

/-- Strong convergence of symmetric operators to a compact symmetric limit,
together with compactness of the varying-stage images, implies convergence
in the actual norm on continuous linear maps. -/
theorem tendsto_of_strong_and_compact {T : ℕ → E →L[𝕜] E} {R : E →L[𝕜] E}
    (hT : ∀ n x y, inner 𝕜 (T n x) y = inner 𝕜 x (T n y))
    (hR : ∀ x y, inner 𝕜 (R x) y = inner 𝕜 x (R y))
    (hstrong : ∀ x, Tendsto (fun n => T n x) atTop (𝓝 (R x)))
    (hcompact : UnitImageCompact T)
    (hRcompact : IsCompactOperator (R : E →ₗ[𝕜] E)) :
    Tendsto T atTop (𝓝 R) := by
  have hsym : ∀ n x y, inner 𝕜 ((T n - R) x) y = inner 𝕜 x ((T n - R) y) := by
    intro n x y
    simp only [sub_apply, inner_sub_left, inner_sub_right, hT, hR]
  have hz (x : E) : Tendsto (fun n => (T n - R) x) atTop (𝓝 0) := by
    simpa only [sub_apply, sub_self] using
      (hstrong x).sub (tendsto_const_nhds (x := R x))
  have hnorm := tendsto_norm_zero hsym hz (hcompact.sub_compact hRcompact)
  exact tendsto_iff_norm_sub_tendsto_zero.2 hnorm

/-- For linear maps, pointwise convergence on unit vectors suffices for strong
convergence on the entire space. This keeps the compactness input normalized. -/
theorem strong_of_unit_strong {T : ℕ → E →L[𝕜] E} {R : E →L[𝕜] E}
    (hstrong : ∀ x, ‖x‖ = 1 → Tendsto (fun n => T n x) atTop (𝓝 (R x))) :
    ∀ x, Tendsto (fun n => T n x) atTop (𝓝 (R x)) := by
  intro x
  by_cases hx : x = 0
  · subst x
    simpa only [map_zero] using (tendsto_const_nhds (x := (0 : E)))
  have hnorm : ‖x‖ ≠ 0 := norm_ne_zero_iff.2 hx
  let y : E := algebraMap ℝ 𝕜 ‖x‖⁻¹ • x
  let d : 𝕜 := algebraMap ℝ 𝕜 ‖x‖
  have hy : ‖y‖ = 1 := by
    dsimp [y]
    simp [norm_smul, inv_mul_cancel₀ hnorm]
  have hundo : d • y = x := by
    dsimp [d, y]
    rw [smul_smul, ← map_mul, mul_inv_cancel₀ hnorm, map_one, one_smul]
  have hTrep (n : ℕ) : d • T n y = T n x := by rw [← map_smul, hundo]
  have hRrep : d • R y = R x := by rw [← map_smul, hundo]
  simpa only [hTrep, hRrep] using (hstrong y hy).const_smul d

open MonotoneFormFloor

/-- A variational norm-convergence theorem. The finite operators supply actual
minimizers of the finite-head functionals; the compact exact operator supplies
the unique minimizers of the supremum form. Strong convergence is derived by
`tendsto_minimizers`, then upgraded using symmetry and compactness.

Neither strong nor norm operator convergence is a hypothesis. Existence and
uniqueness of these physical minimizers must be established when this theorem
is instantiated for an interval operator. -/
theorem tendsto_of_variational_minimizers {T : ℕ → E →L[𝕜] E} {R : E →L[𝕜] E}
    (q : ℕ → E → ℝ) (perturb : E → E → ℝ)
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n)) (hperturb : ∀ h, Continuous (perturb h))
    (hstage : ∀ h n f,
      q n (T n h) + perturb h (T n h) ≤ q n f + perturb h f)
    (hexact : ∀ h, IsUniqueMinimizer (fun f => limitValue q f + perturb h f)
      (limitDomain q) (R h))
    (hT : ∀ n x y, inner 𝕜 (T n x) y = inner 𝕜 x (T n y))
    (hR : ∀ x y, inner 𝕜 (R x) y = inner 𝕜 x (R y))
    (hcompact : UnitImageCompact T)
    (hRcompact : IsCompactOperator (R : E →ₗ[𝕜] E)) :
    Tendsto T atTop (𝓝 R) := by
  have hunit (h : E) (hnorm : ‖h‖ = 1) :
      Tendsto (fun n => T n h) atTop (𝓝 (R h)) := by
    apply tendsto_minimizers hmono hcont (hperturb h)
      (fun n => hstage h n (R h)) (hexact h)
    intro j hj
    exact hcompact j hj (fun _ => h) (fun _ => hnorm)
  exact tendsto_of_strong_and_compact hT hR (strong_of_unit_strong hunit)
    hcompact hRcompact

/-- The continuous part added to the quadratic form to characterize a shifted
resolvent at right-hand side `h`. The shift must ensure existence and uniqueness
when the variational hypotheses below are supplied. -/
def resolventPerturbation (s : ℝ) (h x : E) : ℝ :=
  s * ‖x‖ ^ 2 - 2 * RCLike.re (inner 𝕜 h x)

theorem continuous_resolventPerturbation (s : ℝ) (h : E) :
    Continuous (resolventPerturbation (𝕜 := 𝕜) s h) := by
  unfold resolventPerturbation
  exact (continuous_const.mul (continuous_norm.pow 2)).sub
    (continuous_const.mul (RCLike.continuous_re.comp (continuous_const.inner continuous_id)))

/-- Conservative uniform bounds for a shifted minimizer with right-hand side
in the closed unit ball.
The comparison with zero and `q f ≥ -B ‖f‖²` suffice; no inverse equation
or differentiability of the quadratic form is assumed here. -/
theorem minimizer_norm_energy_bounds {q : E → ℝ} {B s : ℝ} {h u : E}
    (hB : 0 ≤ B) (hs : B < s) (hqzero : q 0 = 0)
    (hlower : -B * ‖u‖ ^ 2 ≤ q u) (hunit : ‖h‖ ≤ 1)
    (hmin : q u + resolventPerturbation (𝕜 := 𝕜) s h u ≤
      q 0 + resolventPerturbation (𝕜 := 𝕜) s h 0) :
    ‖u‖ ≤ 2 / (s - B) ∧ q u ≤ 2 * (2 / (s - B)) := by
  have hgap : 0 < s - B := sub_pos.mpr hs
  have hsnonneg : 0 ≤ s := hB.trans hs.le
  have hinner : RCLike.re (inner 𝕜 h u) ≤ ‖u‖ := by
    calc
      _ ≤ ‖h‖ * ‖u‖ := re_inner_le_norm h u
      _ ≤ 1 * ‖u‖ := mul_le_mul_of_nonneg_right hunit (norm_nonneg u)
      _ = ‖u‖ := one_mul _
  have hmin' := hmin
  simp only [resolventPerturbation, hqzero, norm_zero, zero_pow (by decide : 2 ≠ 0),
    mul_zero, inner_zero_right, map_zero, sub_self, add_zero] at hmin'
  have hproduct : (s - B) * ‖u‖ ^ 2 ≤ 2 * ‖u‖ := by nlinarith
  have hlinear : (s - B) * ‖u‖ ≤ 2 := by
    by_cases hzero : ‖u‖ = 0
    · simp [hzero]
    have hpos : 0 < ‖u‖ := lt_of_le_of_ne (norm_nonneg u) (Ne.symm hzero)
    by_contra! hbad
    have hmul := mul_lt_mul_of_pos_right hbad hpos
    nlinarith
  have hnorm : ‖u‖ ≤ 2 / (s - B) := (le_div_iff₀ hgap).2 (by nlinarith)
  have hshift : 0 ≤ s * ‖u‖ ^ 2 := mul_nonneg hsnonneg (sq_nonneg _)
  refine ⟨hnorm, ?_⟩
  nlinarith

/-- The resolvent-shaped specialization of the variational theorem. This
removes strong convergence from the premises of the interval norm upgrade.
Closed-form realization, coercivity of the chosen shift, and the resulting
existence/uniqueness remain explicit through the minimizing hypotheses. -/
theorem tendsto_of_variational_resolvents {T : ℕ → E →L[𝕜] E} {R : E →L[𝕜] E}
    (q : ℕ → E → ℝ) (s : ℝ)
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n))
    (hstage : ∀ h n f,
      q n (T n h) + resolventPerturbation (𝕜 := 𝕜) s h (T n h) ≤
        q n f + resolventPerturbation (𝕜 := 𝕜) s h f)
    (hexact : ∀ h, IsUniqueMinimizer
      (fun f => limitValue q f + resolventPerturbation (𝕜 := 𝕜) s h f)
      (limitDomain q) (R h))
    (hT : ∀ n x y, inner 𝕜 (T n x) y = inner 𝕜 x (T n y))
    (hR : ∀ x y, inner 𝕜 (R x) y = inner 𝕜 x (R y))
    (hcompact : UnitImageCompact T)
    (hRcompact : IsCompactOperator (R : E →ₗ[𝕜] E)) :
    Tendsto T atTop (𝓝 R) :=
  tendsto_of_variational_minimizers q (resolventPerturbation (𝕜 := 𝕜) s)
    hmono hcont (continuous_resolventPerturbation s) hstage hexact hT hR hcompact hRcompact

end GRWTSK.FunctionalAnalysis.CompactResolventConvergence
