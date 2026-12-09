import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorJulia
import Mathlib.Topology.Perfect
import Mathlib.Topology.Order.IntermediateValue

/-!
# Perfectness and separation of the explicit quadratic filled set

Authors: grwtsk contributors

This extends the concrete boundedness and escape-frontier classification in
Section 10.1, Theorem 10.1 of `radial_differentiation_across_dimensions.pdf`
(7 December 2026).  The inverse-branch contraction produces distinct points
of the filled set arbitrarily close to every one of its points.
Connected subsets are singletons because their real orbit differences would
otherwise expand while remaining bounded. This proves the concrete Cantor
properties without assuming an abstract Julia-set or symbolic-coding theorem.
-/

namespace GRWTSK.Radial.CantorTopology

noncomputable section

open GRWTSK.Radial.CantorJulia
open Set Metric Filter
open scoped Topology

def RealSurvivor (x : ℝ) : Prop :=
  ∀ n : ℕ, realOrbit x n ∈ Icc (-beta) beta

def contraction : ℝ := 1 / (2 * alpha)

/-- Choose the inverse branch with the sign of the reference point. -/
def branchAt (x y : ℝ) : ℝ :=
  if 0 ≤ x then positiveBranch y else negativeBranch y

theorem realSurvivor_iff_filledSet (x : ℝ) :
    RealSurvivor x ↔ (x : ℂ) ∈ filledSet := by
  symm
  simpa [RealSurvivor, filledSet] using bounded_iff_real_survivor (x : ℂ)

theorem realSurvivor_mem_interval {x : ℝ} (hx : RealSurvivor x) :
    x ∈ Icc (-beta) beta := hx 0

theorem realOrbit_succ_start (x : ℝ) (n : ℕ) :
    realOrbit x (n + 1) = realOrbit (x ^ 2 - 3) n := by
  induction n with
  | zero => rfl
  | succ n ih => simpa only [realOrbit] using congrArg (fun t : ℝ => t ^ 2 - 3) ih

theorem realSurvivor_forward {x : ℝ} (hx : RealSurvivor x) :
    RealSurvivor (x ^ 2 - 3) := by
  intro n
  rw [← realOrbit_succ_start]
  exact hx (n + 1)

theorem realSurvivor_of_step {x : ℝ} (hx : x ∈ Icc (-beta) beta)
    (hq : RealSurvivor (x ^ 2 - 3)) : RealSurvivor x := by
  intro n
  cases n with
  | zero => exact hx
  | succ n => rw [realOrbit_succ_start]; exact hq n

theorem branchAt_mem_interval (x y : ℝ) (hy : y ∈ Icc (-beta) beta) :
    branchAt x y ∈ Icc (-beta) beta := by
  by_cases hx : 0 ≤ x
  · have h := positiveBranch_mem y hy
    simp only [branchAt, ite_eq_left hx]
    constructor <;> linarith [h.1, h.2, alpha_nonneg, beta_nonneg]
  · have h := negativeBranch_mem y hy
    simp only [branchAt, ite_eq_right hx]
    constructor <;> linarith [h.1, h.2, alpha_nonneg, beta_nonneg]

theorem branchAt_right_inverse (x y : ℝ) (hy : y ∈ Icc (-beta) beta) :
    branchAt x y ^ 2 - 3 = y := by
  by_cases hx : 0 ≤ x
  · simpa only [branchAt, ite_eq_left hx] using positiveBranch_right_inverse y hy
  · simpa only [branchAt, ite_eq_right hx] using negativeBranch_right_inverse y hy

theorem branchAt_left_inverse (x : ℝ) : branchAt x (x ^ 2 - 3) = x := by
  by_cases hx : 0 ≤ x
  · simp [branchAt, hx, positiveBranch]
  · simp [branchAt, hx, negativeBranch, Real.sqrt_sq_eq_abs, abs_of_neg (lt_of_not_ge hx)]

theorem branchAt_lipschitz (x y z : ℝ)
    (hy : y ∈ Icc (-beta) beta) (hz : z ∈ Icc (-beta) beta) :
    |branchAt x y - branchAt x z| ≤ contraction * |y - z| := by
  by_cases hx : 0 ≤ x
  · simpa only [branchAt, ite_eq_left hx, contraction] using positiveBranch_lipschitz y z hy hz
  · simpa only [branchAt, ite_eq_right hx, contraction] using negativeBranch_lipschitz y z hy hz

theorem branchAt_survivor (x : ℝ) {y : ℝ} (hy : RealSurvivor y) :
    RealSurvivor (branchAt x y) := by
  have hI := realSurvivor_mem_interval hy
  apply realSurvivor_of_step (branchAt_mem_interval x y hI)
  rwa [branchAt_right_inverse x y hI]

theorem realSurvivor_beta : RealSurvivor beta :=
  (realSurvivor_iff_filledSet beta).mpr beta_mem_filledSet

theorem realSurvivor_neg_beta : RealSurvivor (-beta) := by
  apply realSurvivor_of_step (by constructor <;> linarith [beta_nonneg])
  have heq : (-beta) ^ 2 - 3 = beta := by nlinarith [beta_sq]
  rw [heq]
  exact realSurvivor_beta

theorem exists_distinct_near_survivor (n : ℕ) (x : ℝ) (hx : RealSurvivor x) :
    ∃ y : ℝ, RealSurvivor y ∧ y ≠ x ∧ |y - x| ≤ 2 * beta * contraction ^ n := by
  induction n generalizing x with
  | zero =>
    have hI := realSurvivor_mem_interval hx
    by_cases hxb : x = beta
    · refine ⟨-beta, realSurvivor_neg_beta, ?_, ?_⟩
      · rw [hxb]
        linarith [beta_gt_two]
      · rw [hxb]
        simp only [pow_zero, mul_one]
        rw [abs_of_nonpos (by linarith [beta_nonneg] : -beta - beta ≤ 0)]
        ring_nf
        exact le_rfl
    · refine ⟨beta, realSurvivor_beta, Ne.symm hxb, ?_⟩
      simp only [pow_zero, mul_one]
      rw [abs_of_nonneg (by linarith [hI.2] : 0 ≤ beta - x)]
      linarith [hI.1]
  | succ n ih =>
    obtain ⟨y, hy, hne, hdist⟩ := ih (x ^ 2 - 3) (realSurvivor_forward hx)
    have hyI := realSurvivor_mem_interval hy
    have hqI := realSurvivor_mem_interval (realSurvivor_forward hx)
    refine ⟨branchAt x y, branchAt_survivor x hy, ?_, ?_⟩
    · intro heq
      apply hne
      rw [← branchAt_right_inverse x y hyI, heq]
    · have hc : 0 ≤ contraction := inverse_branch_contraction_constant.1.le
      calc
        |branchAt x y - x| = |branchAt x y - branchAt x (x ^ 2 - 3)| := by
          rw [branchAt_left_inverse]
        _ ≤ contraction * |y - (x ^ 2 - 3)| := branchAt_lipschitz x y _ hyI hqI
        _ ≤ contraction * (2 * beta * contraction ^ n) := mul_le_mul_of_nonneg_left hdist hc
        _ = 2 * beta * contraction ^ (n + 1) := by rw [pow_succ]; ring

theorem exists_distinct_filledSet_dist_lt (z : ℂ) (hz : z ∈ filledSet)
    {ε : ℝ} (hε : 0 < ε) :
    ∃ w ∈ filledSet, w ≠ z ∧ dist w z < ε := by
  have him := im_eq_zero_of_bounded z hz
  have hre : (z.re : ℂ) = z := by apply Complex.ext <;> simp [him]
  have hsurv : RealSurvivor z.re := (bounded_iff_real_survivor z).mp hz |>.2
  have hc : 0 ≤ contraction := inverse_branch_contraction_constant.1.le
  have hc1 : contraction < 1 := inverse_branch_contraction_constant.2
  have ht : Tendsto (fun n : ℕ => 2 * beta * contraction ^ n) atTop (𝓝 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hc hc1).const_mul (2 * beta)
  obtain ⟨n, hn⟩ := (ht.eventually (Iio_mem_nhds hε)).exists
  obtain ⟨y, hy, hne, hdist⟩ := exists_distinct_near_survivor n z.re hsurv
  refine ⟨(y : ℂ), (realSurvivor_iff_filledSet y).mp hy, ?_, ?_⟩
  · intro heq
    apply hne
    simpa using congrArg Complex.re heq
  · rw [← hre, dist_eq_norm, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
    exact hdist.trans_lt hn

theorem perfect_filledSet : Perfect filledSet := by
  refine ⟨isClosed_filledSet, ?_⟩
  rw [preperfect_iff_nhds]
  intro z hz U hU
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp hU
  obtain ⟨w, hw, hne, hdist⟩ := exists_distinct_filledSet_dist_lt z hz hε
  exact ⟨w, ⟨hball hdist, hw⟩, hne⟩

theorem abs_add_lower_of_preconnected {S : Set ℝ} (hS : IsPreconnected S)
    (hfloor : ∀ t ∈ S, alpha ≤ |t|) {x y : ℝ} (hx : x ∈ S) (hy : y ∈ S) :
    2 * alpha ≤ |x + y| := by
  have hax := hfloor x hx
  have hay := hfloor y hy
  have hzero : (0 : ℝ) ∉ S := by
    intro hz
    have h := hfloor 0 hz
    rw [abs_zero] at h
    linarith [alpha_gt_half]
  by_cases hx0 : 0 ≤ x
  · by_cases hy0 : 0 ≤ y
    · rw [abs_of_nonneg hx0] at hax
      rw [abs_of_nonneg hy0] at hay
      rw [abs_of_nonneg (add_nonneg hx0 hy0)]
      linarith
    · exact (hzero (hS.ordConnected.out hy hx ⟨(le_of_not_ge hy0), hx0⟩)).elim
  · by_cases hy0 : 0 ≤ y
    · exact (hzero (hS.ordConnected.out hx hy ⟨(le_of_not_ge hx0), hy0⟩)).elim
    · rw [abs_of_neg (lt_of_not_ge hx0)] at hax
      rw [abs_of_neg (lt_of_not_ge hy0)] at hay
      rw [abs_of_nonpos (add_nonpos (le_of_not_ge hx0) (le_of_not_ge hy0))]
      linarith

theorem orbit_im_zero_of_bounded (z : ℂ) (hz : BoundedOrbit z) (n : ℕ) :
    (orbit z n).im = 0 := by
  have him := im_eq_zero_of_bounded z hz
  have heq : (z.re : ℂ) = z := by apply Complex.ext <;> simp [him]
  rw [← heq, orbit_ofReal]
  simp

theorem orbit_re_succ_of_bounded (z : ℂ) (hz : BoundedOrbit z) (n : ℕ) :
    (orbit z (n + 1)).re = (orbit z n).re ^ 2 - 3 := by
  have him := orbit_im_zero_of_bounded z hz n
  simp [orbit, pow_two, Complex.mul_re, him]

theorem isTotallyDisconnected_filledSet : IsTotallyDisconnected filledSet := by
  intro S hsub hS x hx y hy
  have hxb : BoundedOrbit x := hsub hx
  have hyb : BoundedOrbit y := hsub hy
  have hsum (n : ℕ) : 2 * alpha ≤ |(orbit x n).re + (orbit y n).re| := by
    have hc : IsPreconnected ((fun z : ℂ => (orbit z n).re) '' S) :=
      hS.image _ (Complex.continuous_re.comp (orbit_continuous n)).continuousOn
    apply abs_add_lower_of_preconnected hc
    · rintro t ⟨z, hz, rfl⟩
      exact abs_re_lower_of_bounded z (hsub hz) n
    · exact ⟨x, hx, rfl⟩
    · exact ⟨y, hy, rfl⟩
  have hg (n : ℕ) :
      (2 * alpha) * |(orbit x n).re - (orbit y n).re| ≤
        |(orbit x (n + 1)).re - (orbit y (n + 1)).re| := by
    rw [orbit_re_succ_of_bounded x hxb n, orbit_re_succ_of_bounded y hyb n]
    have heq : (orbit x n).re ^ 2 - 3 - ((orbit y n).re ^ 2 - 3) =
        ((orbit x n).re - (orbit y n).re) * ((orbit x n).re + (orbit y n).re) := by ring
    rw [heq, abs_mul]
    simpa only [mul_comm] using
      mul_le_mul_of_nonneg_left (hsum n) (abs_nonneg ((orbit x n).re - (orbit y n).re))
  have hb : ∃ C : ℝ, ∀ n : ℕ, |(orbit x n).re - (orbit y n).re| ≤ C := by
    refine ⟨2 * beta, fun n => ?_⟩
    calc
      |(orbit x n).re - (orbit y n).re| ≤ |(orbit x n).re| + |(orbit y n).re| := by
        simpa using abs_sub_le (orbit x n).re (0 : ℝ) (orbit y n).re
      _ ≤ ‖orbit x n‖ + ‖orbit y n‖ :=
        add_le_add (Complex.abs_re_le_norm _) (Complex.abs_re_le_norm _)
      _ ≤ 2 * beta := by
        linarith [norm_le_beta_of_bounded x hxb n, norm_le_beta_of_bounded y hyb n]
  have hzero := initial_zero_of_bounded_expansion
    (fun n => |(orbit x n).re - (orbit y n).re|) (2 * alpha)
    (by linarith [alpha_gt_half]) (fun n => abs_nonneg _) hg hb
  apply Complex.ext
  · simpa only [orbit, abs_eq_zero, sub_eq_zero] using hzero
  · rw [im_eq_zero_of_bounded x hxb, im_eq_zero_of_bounded y hyb]

/-- The concrete basin boundary has the compact, perfect and totally
disconnected properties of a Cantor set; no symbolic conjugacy is asserted. -/
theorem filledSet_cantor_properties :
    filledSet.Nonempty ∧ IsCompact filledSet ∧ Perfect filledSet ∧
      IsTotallyDisconnected filledSet :=
  ⟨filledSet_nonempty, isCompact_filledSet, perfect_filledSet, isTotallyDisconnected_filledSet⟩

theorem escape_frontier_cantor_properties :
    (frontier escapeBasin).Nonempty ∧ IsCompact (frontier escapeBasin) ∧
      Perfect (frontier escapeBasin) ∧ IsTotallyDisconnected (frontier escapeBasin) := by
  rw [frontier_escapeBasin]
  exact filledSet_cantor_properties

end

end GRWTSK.Radial.CantorTopology
