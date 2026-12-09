import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics
import Mathlib.Analysis.SpecialFunctions.Complex.LogBounds
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.Complex.Liouville

/-!
# Exterior logarithmic tail and all-order Cauchy certificates

Authors: grwtsk contributors

Direct formalization of the logarithmic tail estimate in Section 6.3 of
`radial_differentiation_across_dimensions.pdf` (7 December 2026).
The concrete consumer is certified differentiation of the actual principal-log
series on a closed parameter disk with a uniform finite escape certificate.

The upstream logarithm, Weierstrass and Cauchy estimates are used at mathlib
revision `d13f23b723b8a846827a245b89c10fc7d3f11612`.  The series is not identified
here with a Green function or with a Böttcher coordinate; that normalization
and identification require a separate argument.
-/

namespace GRWTSK.Radial.ExteriorCertificate

noncomputable section

open GRWTSK.Radial.Axial GRWTSK.Radial.BoundaryDynamics
open Set Metric Filter
open scoped Topology

/-- The omitted correction at the `k`th step beyond the truncation index `N`. -/
def logTailTerm (N k : ℕ) (c : ℂ) : ℂ :=
  (1 / 2 : ℂ) ^ (N + k) *
    Complex.log (1 + c / complexOrbit c (N + k) ^ 2)

/-- The concrete principal-log correction series, before any potential identification. -/
def logTail (N : ℕ) (c : ℂ) : ℂ := ∑' k, logTailTerm N k c

/-- The report's `2^(1-N) * η / (1-η)`, written without natural subtraction. -/
def tailBound (N : ℕ) (η : ℝ) : ℝ :=
  2 * (1 / 2 : ℝ) ^ N * (η / (1 - η))

theorem complexOrbit_differentiable (n : ℕ) :
    Differentiable ℂ (fun c : ℂ => complexOrbit c n) := by
  induction n with
  | zero => simpa only [complexOrbit] using differentiable_const (0 : ℂ)
  | succ n ih => simpa only [complexOrbit] using! (ih.pow 2).add differentiable_id

theorem orbit_norm_persistent {c : ℂ} {N : ℕ} {C R : ℝ}
    (hc : ‖c‖ ≤ C) (hR : 2 ≤ R) (hCR : 2 * C ≤ R ^ 2)
    (hN : R ≤ ‖complexOrbit c N‖) (k : ℕ) :
    R ≤ ‖complexOrbit c (N + k)‖ := by
  induction k with
  | zero => simpa using hN
  | succ k ih =>
    have hn := norm_nonneg (complexOrbit c (N + k))
    have hl := quadratic_norm_lower (complexOrbit c (N + k)) c
    have hs : R ^ 2 ≤ ‖complexOrbit c (N + k)‖ ^ 2 := by nlinarith
    have hq : R ≤ ‖complexOrbit c (N + k) ^ 2 + c‖ := by nlinarith
    simpa only [Nat.add_succ, complexOrbit] using! hq

theorem orbit_ratio_norm_le {c : ℂ} {N : ℕ} {C R : ℝ}
    (hc : ‖c‖ ≤ C) (hR : 2 ≤ R) (hCR : 2 * C ≤ R ^ 2)
    (hN : R ≤ ‖complexOrbit c N‖) (k : ℕ) :
    ‖c / complexOrbit c (N + k) ^ 2‖ ≤ C / R ^ 2 := by
  have hr := orbit_norm_persistent hc hR hCR hN k
  have hpos : 0 < R := by linarith
  rw [norm_div, norm_pow]
  apply div_le_div₀ ((norm_nonneg c).trans hc) hc (sq_pos_of_pos hpos)
  nlinarith [norm_nonneg (complexOrbit c (N + k))]

theorem escape_ratio_range {c : ℂ} {C R : ℝ}
    (hc : ‖c‖ ≤ C) (hR : 2 ≤ R) (hCR : 2 * C ≤ R ^ 2) :
    0 ≤ C / R ^ 2 ∧ C / R ^ 2 ≤ 1 / 2 := by
  have hC : 0 ≤ C := (norm_nonneg c).trans hc
  have hpos : 0 < R ^ 2 := sq_pos_of_pos (by linarith)
  exact ⟨div_nonneg hC hpos.le, (div_le_iff₀ hpos).mpr (by linarith)⟩

theorem norm_log_one_add_le_ratio {w : ℂ} {η : ℝ}
    (hw : ‖w‖ ≤ η) (hη : η < 1) :
    ‖Complex.log (1 + w)‖ ≤ η / (1 - η) := by
  have hlog := Complex.norm_log_sub_logTaylor_le 0 (hw.trans_lt hη)
  have hbase : ‖Complex.log (1 + w)‖ ≤ ‖w‖ / (1 - ‖w‖) := by
    simpa [Complex.logTaylor, div_eq_mul_inv] using hlog
  apply hbase.trans
  apply div_le_div₀ ((norm_nonneg w).trans hw) hw (sub_pos.mpr hη)
  linarith

theorem logTailTerm_norm_le {N : ℕ} {c : ℂ} {η : ℝ} (hη : η < 1)
    (hratio : ∀ k, ‖c / complexOrbit c (N + k) ^ 2‖ ≤ η) (k : ℕ) :
    ‖logTailTerm N k c‖ ≤
      ((1 / 2 : ℝ) ^ N * (η / (1 - η))) * (1 / 2 : ℝ) ^ k := by
  have hl := norm_log_one_add_le_ratio (hratio k) hη
  calc
    ‖logTailTerm N k c‖ = (1 / 2 : ℝ) ^ (N + k) *
        ‖Complex.log (1 + c / complexOrbit c (N + k) ^ 2)‖ := by
      norm_num [logTailTerm, norm_mul, norm_pow, norm_div]
    _ ≤ (1 / 2 : ℝ) ^ (N + k) * (η / (1 - η)) := by gcongr
    _ = _ := by rw [pow_add]; ring

theorem logTail_summable {N : ℕ} {c : ℂ} {η : ℝ} (hη : η < 1)
    (hratio : ∀ k, ‖c / complexOrbit c (N + k) ^ 2‖ ≤ η) :
    Summable (fun k => logTailTerm N k c) :=
  (summable_geometric_two.mul_left ((1 / 2 : ℝ) ^ N * (η / (1 - η)))).of_norm_bounded
    (logTailTerm_norm_le hη hratio)

theorem logTail_norm_le {N : ℕ} {c : ℂ} {η : ℝ} (hη : η < 1)
    (hratio : ∀ k, ‖c / complexOrbit c (N + k) ^ 2‖ ≤ η) :
    ‖logTail N c‖ ≤ tailBound N η := by
  have hg : HasSum (fun k : ℕ =>
      ((1 / 2 : ℝ) ^ N * (η / (1 - η))) * (1 / 2 : ℝ) ^ k)
      (tailBound N η) := by
    convert! (summable_geometric_two.hasSum.mul_left
      ((1 / 2 : ℝ) ^ N * (η / (1 - η)))) using 1
    rw [tsum_geometric_two]
    dsimp [tailBound]
    ring
  exact tsum_of_norm_bounded hg (logTailTerm_norm_le hη hratio)

theorem logTail_sub_partialSum {N : ℕ} {c : ℂ} {η : ℝ} (hη : η < 1)
    (hratio : ∀ k, ‖c / complexOrbit c (N + k) ^ 2‖ ≤ η) (m : ℕ) :
    logTail N c - ∑ k ∈ Finset.range m, logTailTerm N k c = logTail (N + m) c := by
  have hs := (logTail_summable hη hratio).sum_add_tsum_nat_add m
  have hshift : (fun k => logTailTerm N (k + m) c) =
      (fun k => logTailTerm (N + m) k c) := by
    funext k
    simp only [logTailTerm, Nat.add_assoc, Nat.add_comm k m]
  rw [hshift] at hs
  exact sub_eq_iff_eq_add.mpr (by simpa [logTail, add_comm] using hs.symm)

theorem logTail_remainder_norm_le {N : ℕ} {c : ℂ} {η : ℝ} (hη : η < 1)
    (hratio : ∀ k, ‖c / complexOrbit c (N + k) ^ 2‖ ≤ η) (m : ℕ) :
    ‖logTail N c - ∑ k ∈ Finset.range m, logTailTerm N k c‖ ≤
      tailBound (N + m) η := by
  rw [logTail_sub_partialSum hη hratio m]
  apply logTail_norm_le hη
  intro k
  simpa only [Nat.add_assoc] using hratio (m + k)

theorem logTailTerm_differentiableAt (N k : ℕ) (c : ℂ)
    (hne : complexOrbit c (N + k) ≠ 0)
    (hratio : ‖c / complexOrbit c (N + k) ^ 2‖ < 1) :
    DifferentiableAt ℂ (logTailTerm N k) c := by
  have hquot : DifferentiableAt ℂ
      (fun w : ℂ => w / complexOrbit w (N + k) ^ 2) c :=
    differentiableAt_id.div
      ((complexOrbit_differentiable (N + k) c).pow 2) (pow_ne_zero 2 hne)
  exact (((differentiableAt_const (1 : ℂ)).add hquot).clog
    (Complex.mem_slitPlane_of_norm_lt_one hratio)).const_mul ((1 / 2 : ℂ) ^ (N + k))

/-- A uniform closed-disk escape certificate proves the sum is holomorphic
inside the disk and continuous up to its circle, without an analytic premise. -/
theorem logTail_diffContOnCl {N : ℕ} {c₀ : ℂ} {σ C R : ℝ}
    (hR : 2 ≤ R) (hCR : 2 * C ≤ R ^ 2)
    (hc : ∀ c ∈ closedBall c₀ σ, ‖c‖ ≤ C)
    (hN : ∀ c ∈ closedBall c₀ σ, R ≤ ‖complexOrbit c N‖) :
    DiffContOnCl ℂ (logTail N) (ball c₀ σ) := by
  have hRpos : 0 < R := by linarith
  have hη : C / R ^ 2 < 1 := by
    apply (div_lt_iff₀ (sq_pos_of_pos hRpos)).mpr
    nlinarith [sq_pos_of_pos hRpos]
  have hterm (k : ℕ) (c : ℂ) (hs : c ∈ closedBall c₀ σ) :
      DifferentiableAt ℂ (logTailTerm N k) c := by
    have hr := orbit_norm_persistent (hc c hs) hR hCR (hN c hs) k
    apply logTailTerm_differentiableAt
    · exact norm_pos_iff.mp (hRpos.trans_le hr)
    · exact (orbit_ratio_norm_le (hc c hs) hR hCR (hN c hs) k).trans_lt hη
  have hmajor (k : ℕ) (c : ℂ) (hs : c ∈ closedBall c₀ σ) :
      ‖logTailTerm N k c‖ ≤
        ((1 / 2 : ℝ) ^ N * ((C / R ^ 2) / (1 - C / R ^ 2))) *
          (1 / 2 : ℝ) ^ k :=
    logTailTerm_norm_le hη
      (fun j => orbit_ratio_norm_le (hc c hs) hR hCR (hN c hs) j) k
  have hsummable := summable_geometric_two.mul_left
    ((1 / 2 : ℝ) ^ N * ((C / R ^ 2) / (1 - C / R ^ 2)))
  apply DiffContOnCl.mk_ball
  · exact Complex.differentiableOn_tsum_of_summable_norm hsummable
      (fun k c hs => (hterm k c (ball_subset_closedBall hs)).differentiableWithinAt)
      isOpen_ball (fun k c hs => hmajor k c (ball_subset_closedBall hs))
  · exact continuousOn_tsum
      (fun k c hs => (hterm k c hs).continuousAt.continuousWithinAt)
      hsummable hmajor

/-- Every derivative order is certified by the same finite uniform escape test. -/
theorem logTail_iteratedDeriv_norm_le {N : ℕ} {c₀ : ℂ} {σ C R : ℝ}
    (hσ : 0 < σ) (hR : 2 ≤ R) (hCR : 2 * C ≤ R ^ 2)
    (hc : ∀ c ∈ closedBall c₀ σ, ‖c‖ ≤ C)
    (hN : ∀ c ∈ closedBall c₀ σ, R ≤ ‖complexOrbit c N‖) (n : ℕ) :
    ‖iteratedDeriv n (logTail N) c₀‖ ≤
      n.factorial * tailBound N (C / R ^ 2) / σ ^ n := by
  apply Complex.norm_iteratedDeriv_le_of_forall_mem_sphere_norm_le n hσ
    (logTail_diffContOnCl hR hCR hc hN)
  intro c hs
  have hclosed : c ∈ closedBall c₀ σ := sphere_subset_closedBall hs
  have hη := (escape_ratio_range (hc c hclosed) hR hCR).2.trans_lt
    (show (1 / 2 : ℝ) < 1 by norm_num)
  exact logTail_norm_le hη
    (fun k => orbit_ratio_norm_le (hc c hclosed) hR hCR (hN c hclosed) k)

end

end GRWTSK.Radial.ExteriorCertificate
