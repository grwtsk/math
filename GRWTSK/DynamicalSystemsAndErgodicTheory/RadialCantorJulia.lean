import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# Exact bounded-orbit classification for `z ↦ z² - 3`

Authors: grwtsk contributors

Direct formalization of the boundedness argument in Section 10.1 of
`radial_differentiation_across_dimensions.pdf` (7 December 2026).
The consumer is an exact representation of the complex bounded-orbit set
by a nested real survivor condition, and its identification with the boundary
of the actual basin of infinity. Perfect-set and symbolic conjugacy claims
are separate from the classification and boundary theorems below.
-/

namespace GRWTSK.Radial.CantorJulia

noncomputable section

open GRWTSK.Radial.BoundaryDynamics
open Filter Set Metric
open scoped Topology

def beta : ℝ := (1 + Real.sqrt 13) / 2
def alpha : ℝ := Real.sqrt (3 - beta)

theorem beta_sq : beta ^ 2 = beta + 3 := by
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 13 by norm_num)
  dsimp [beta]
  nlinarith

theorem beta_gt_two : 2 < beta := by
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 13 by norm_num)
  have hn := Real.sqrt_nonneg (13 : ℝ)
  dsimp [beta]
  nlinarith

theorem beta_lt_five_halves : beta < 5 / 2 := by
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 13 by norm_num)
  have hn := Real.sqrt_nonneg (13 : ℝ)
  dsimp [beta]
  nlinarith

theorem beta_nonneg : 0 ≤ beta := by linarith [beta_gt_two]

theorem alpha_sq : alpha ^ 2 = 3 - beta := by
  exact Real.sq_sqrt (by linarith [beta_lt_five_halves])

theorem alpha_nonneg : 0 ≤ alpha := Real.sqrt_nonneg _

theorem alpha_gt_half : 1 / 2 < alpha := by
  nlinarith [alpha_sq, alpha_nonneg, beta_lt_five_halves]

theorem alpha_le_beta : alpha ≤ beta := by
  apply (sq_le_sq₀ alpha_nonneg beta_nonneg).mp
  nlinarith [alpha_sq, beta_sq, beta_gt_two]

theorem real_preimage_interval (x : ℝ) :
    x ^ 2 - 3 ∈ Set.Icc (-beta) beta ↔
      x ∈ Set.Icc (-beta) (-alpha) ∨ x ∈ Set.Icc alpha beta := by
  constructor
  · intro hx
    have hl : alpha ^ 2 ≤ x ^ 2 := by linarith [hx.1, alpha_sq]
    have hu : x ^ 2 ≤ beta ^ 2 := by linarith [hx.2, beta_sq]
    have habs_hi : |x| ≤ beta := abs_le_of_sq_le_sq hu beta_nonneg
    have habs_lo : alpha ≤ |x| :=
      (sq_le_sq₀ alpha_nonneg (abs_nonneg x)).mp (by simpa only [sq_abs] using hl)
    by_cases hsign : 0 ≤ x
    · right
      simpa only [Set.mem_Icc, abs_of_nonneg hsign] using And.intro habs_lo habs_hi
    · left
      rw [abs_of_nonpos (le_of_not_ge hsign)] at habs_lo habs_hi
      constructor <;> linarith
  · intro hx
    have habs : alpha ≤ |x| ∧ |x| ≤ beta := by
      rcases hx with hx | hx
      · have hn : x ≤ 0 := by linarith [hx.2, alpha_nonneg]
        rw [abs_of_nonpos hn]
        constructor <;> linarith [hx.1, hx.2]
      · have hp : 0 ≤ x := le_trans alpha_nonneg hx.1
        simpa only [Set.mem_Icc, abs_of_nonneg hp] using hx
    have hl : alpha ^ 2 ≤ x ^ 2 := by
      simpa only [sq_abs] using (sq_le_sq₀ alpha_nonneg (abs_nonneg x)).mpr habs.1
    have hu : x ^ 2 ≤ beta ^ 2 := by
      simpa only [sq_abs] using (sq_le_sq₀ (abs_nonneg x) beta_nonneg).mpr habs.2
    constructor <;> linarith [alpha_sq, beta_sq]

def positiveBranch (x : ℝ) : ℝ := Real.sqrt (x + 3)
def negativeBranch (x : ℝ) : ℝ := -Real.sqrt (x + 3)

theorem positiveBranch_sq (x : ℝ) (hx : x ∈ Set.Icc (-beta) beta) :
    positiveBranch x ^ 2 = x + 3 := by
  exact Real.sq_sqrt (by linarith [hx.1, beta_lt_five_halves])

theorem positiveBranch_mem (x : ℝ) (hx : x ∈ Set.Icc (-beta) beta) :
    positiveBranch x ∈ Set.Icc alpha beta := by
  have hs := positiveBranch_sq x hx
  have hn : 0 ≤ positiveBranch x := Real.sqrt_nonneg _
  constructor
  · apply (sq_le_sq₀ alpha_nonneg hn).mp
    linarith [alpha_sq, hx.1]
  · apply (sq_le_sq₀ hn beta_nonneg).mp
    linarith [beta_sq, hx.2]

theorem negativeBranch_mem (x : ℝ) (hx : x ∈ Set.Icc (-beta) beta) :
    negativeBranch x ∈ Set.Icc (-beta) (-alpha) := by
  have h := positiveBranch_mem x hx
  change -positiveBranch x ∈ Set.Icc (-beta) (-alpha)
  constructor <;> linarith [h.1, h.2]

theorem positiveBranch_right_inverse (x : ℝ) (hx : x ∈ Set.Icc (-beta) beta) :
    positiveBranch x ^ 2 - 3 = x := by rw [positiveBranch_sq x hx]; ring

theorem negativeBranch_right_inverse (x : ℝ) (hx : x ∈ Set.Icc (-beta) beta) :
    negativeBranch x ^ 2 - 3 = x := by
  simpa only [negativeBranch, positiveBranch, neg_sq] using positiveBranch_right_inverse x hx

theorem positiveBranch_lipschitz (x y : ℝ)
    (hx : x ∈ Set.Icc (-beta) beta) (hy : y ∈ Set.Icc (-beta) beta) :
    |positiveBranch x - positiveBranch y| ≤
      (1 / (2 * alpha)) * |x - y| := by
  have hpx := positiveBranch_mem x hx
  have hpy := positiveBranch_mem y hy
  have hpos : 0 < 2 * alpha := by linarith [alpha_gt_half]
  have hsum : 0 ≤ positiveBranch x + positiveBranch y := by
    linarith [hpx.1, hpy.1, alpha_nonneg]
  have hid : (positiveBranch x - positiveBranch y) *
      (positiveBranch x + positiveBranch y) = x - y := by
    nlinarith [positiveBranch_sq x hx, positiveBranch_sq y hy]
  have habs : |positiveBranch x - positiveBranch y| *
      (positiveBranch x + positiveBranch y) = |x - y| := by
    calc
      _ = |(positiveBranch x - positiveBranch y) *
          (positiveBranch x + positiveBranch y)| := by rw [abs_mul, abs_of_nonneg hsum]
      _ = _ := congrArg abs hid
  have hp := mul_nonneg (abs_nonneg (positiveBranch x - positiveBranch y))
    (show 0 ≤ positiveBranch x + positiveBranch y - 2 * alpha by linarith [hpx.1, hpy.1])
  have hb : |positiveBranch x - positiveBranch y| ≤ |x - y| / (2 * alpha) := by
    apply (le_div_iff₀ hpos).mpr
    nlinarith
  convert hb using 1
  ring

theorem negativeBranch_lipschitz (x y : ℝ)
    (hx : x ∈ Set.Icc (-beta) beta) (hy : y ∈ Set.Icc (-beta) beta) :
    |negativeBranch x - negativeBranch y| ≤
      (1 / (2 * alpha)) * |x - y| := by
  have heq : negativeBranch x - negativeBranch y =
      -(positiveBranch x - positiveBranch y) := by
    dsimp [negativeBranch, positiveBranch]
    ring
  rw [heq, abs_neg]
  exact positiveBranch_lipschitz x y hx hy

theorem inverse_branch_contraction_constant : 0 < 1 / (2 * alpha) ∧
    1 / (2 * alpha) < 1 := by
  have hp : 0 < 2 * alpha := by linarith [alpha_gt_half]
  constructor
  · positivity
  · exact (div_lt_one₀ hp).mpr (by linarith [alpha_gt_half])

def orbit (z : ℂ) : ℕ → ℂ
  | 0 => z
  | n + 1 => orbit z n ^ 2 - 3

def realOrbit (x : ℝ) : ℕ → ℝ
  | 0 => x
  | n + 1 => realOrbit x n ^ 2 - 3

def BoundedOrbit (z : ℂ) : Prop := ∃ C : ℝ, ∀ n : ℕ, ‖orbit z n‖ ≤ C

theorem orbit_ofReal (x : ℝ) (n : ℕ) : orbit (x : ℂ) n = (realOrbit x n : ℂ) := by
  induction n with
  | zero => rfl
  | succ n ih => simp [orbit, realOrbit, ih]

theorem norm_step_lower (z : ℂ) (n : ℕ) :
    ‖orbit z n‖ ^ 2 - 3 ≤ ‖orbit z (n + 1)‖ := by
  simpa [orbit, sub_eq_add_neg] using quadratic_norm_lower (orbit z n) (-3)

theorem real_expansion (r : ℝ) (hr : beta ≤ r) :
    r + (r - beta) ≤ r ^ 2 - 3 := by
  have hp := mul_nonneg (sub_nonneg.mpr hr)
    (show 0 ≤ r + beta - 2 by linarith [beta_gt_two])
  nlinarith [beta_sq]

theorem norm_escape_growth (z : ℂ) (N : ℕ) (hN : beta < ‖orbit z N‖) (k : ℕ) :
    ‖orbit z N‖ + k * (‖orbit z N‖ - beta) ≤ ‖orbit z (N + k)‖ := by
  induction k with
  | zero => simp
  | succ k ih =>
    have hd : 0 ≤ ‖orbit z N‖ - beta := by linarith
    have hr : ‖orbit z N‖ ≤ ‖orbit z (N + k)‖ := by
      have hp := mul_nonneg (Nat.cast_nonneg k) hd
      linarith
    have he := real_expansion ‖orbit z (N + k)‖ (by linarith)
    have hs := norm_step_lower z (N + k)
    calc
      _ = (‖orbit z N‖ + (k : ℝ) * (‖orbit z N‖ - beta)) +
          (‖orbit z N‖ - beta) := by push_cast; ring
      _ ≤ ‖orbit z (N + k)‖ + (‖orbit z N‖ - beta) := by linarith
      _ ≤ ‖orbit z (N + (k + 1))‖ := by
        simpa only [Nat.add_succ] using!
          (show ‖orbit z (N + k)‖ + (‖orbit z N‖ - beta) ≤
            ‖orbit z ((N + k) + 1)‖ by linarith)

theorem norm_le_beta_of_bounded (z : ℂ) (hz : BoundedOrbit z) (N : ℕ) :
    ‖orbit z N‖ ≤ beta := by
  by_contra h
  have hN : beta < ‖orbit z N‖ := lt_of_not_ge h
  obtain ⟨C, hC⟩ := hz
  have hd : 0 < ‖orbit z N‖ - beta := by linarith
  obtain ⟨k, hk⟩ := exists_nat_gt ((C - ‖orbit z N‖) / (‖orbit z N‖ - beta))
  have hk' := (div_lt_iff₀ hd).mp hk
  have hg := norm_escape_growth z N hN k
  have hb := hC (N + k)
  linarith

theorem bounded_iff_norm_le_beta (z : ℂ) :
    BoundedOrbit z ↔ ∀ n : ℕ, ‖orbit z n‖ ≤ beta := by
  exact ⟨fun hz n => norm_le_beta_of_bounded z hz n, fun hz => ⟨beta, hz⟩⟩

theorem tendsto_norm_atTop_of_escape (z : ℂ) (N : ℕ) (hN : beta < ‖orbit z N‖) :
    Tendsto (fun n : ℕ => ‖orbit z n‖) atTop atTop := by
  have hd : 0 < ‖orbit z N‖ - beta := by linarith
  have hm : Tendsto (fun k : ℕ => (k : ℝ) * (‖orbit z N‖ - beta)) atTop atTop :=
    Tendsto.atTop_mul_const hd tendsto_natCast_atTop_atTop
  have hl : Tendsto (fun k : ℕ => ‖orbit z N‖ + k * (‖orbit z N‖ - beta))
      atTop atTop := tendsto_atTop_add_const_left atTop _ hm
  have ht : Tendsto (fun k : ℕ => ‖orbit z (N + k)‖) atTop atTop :=
    tendsto_atTop_mono (norm_escape_growth z N hN) hl
  apply (tendsto_add_atTop_iff_nat N).mp
  simpa only [Nat.add_comm] using ht

theorem tendsto_norm_atTop_of_not_bounded (z : ℂ) (hz : ¬ BoundedOrbit z) :
    Tendsto (fun n : ℕ => ‖orbit z n‖) atTop atTop := by
  have hn : ¬ ∀ n : ℕ, ‖orbit z n‖ ≤ beta := by
    intro h
    exact hz ((bounded_iff_norm_le_beta z).mpr h)
  obtain ⟨N, hN⟩ := not_forall.mp hn
  exact tendsto_norm_atTop_of_escape z N (lt_of_not_ge hN)

theorem abs_re_lower_of_bounded (z : ℂ) (hz : BoundedOrbit z) (n : ℕ) :
    alpha ≤ |(orbit z n).re| := by
  have hn := norm_le_beta_of_bounded z hz (n + 1)
  have hre := Complex.abs_re_le_norm (orbit z (n + 1))
  have hneg : -beta ≤ (orbit z (n + 1)).re := (abs_le.mp (le_trans hre hn)).1
  have hrec : (orbit z n).re ^ 2 - (orbit z n).im ^ 2 =
      (orbit z (n + 1)).re + 3 := by
    simp [orbit, pow_two, Complex.mul_re]
  apply (sq_le_sq₀ alpha_nonneg (abs_nonneg _)).mp
  rw [sq_abs]
  nlinarith [alpha_sq, sq_nonneg (orbit z n).im]

theorem abs_im_expansion_of_bounded (z : ℂ) (hz : BoundedOrbit z) (n : ℕ) :
    (2 * alpha) * |(orbit z n).im| ≤ |(orbit z (n + 1)).im| := by
  have hrec : (orbit z (n + 1)).im = 2 * (orbit z n).re * (orbit z n).im := by
    simp [orbit, pow_two, Complex.mul_im]
    ring
  rw [hrec, abs_mul, abs_mul]
  norm_num only [show |(2 : ℝ)| = 2 by norm_num]
  have hp := mul_nonneg (sub_nonneg.mpr (abs_re_lower_of_bounded z hz n))
    (abs_nonneg (orbit z n).im)
  nlinarith

theorem initial_zero_of_bounded_expansion (f : ℕ → ℝ) (a : ℝ) (ha : 1 < a)
    (hf : ∀ n, 0 ≤ f n) (hg : ∀ n, a * f n ≤ f (n + 1))
    (hb : ∃ C : ℝ, ∀ n, f n ≤ C) : f 0 = 0 := by
  by_contra hzero
  have hpos : 0 < f 0 := lt_of_le_of_ne (hf 0) (Ne.symm hzero)
  let δ := (a - 1) * f 0
  have hδ : 0 < δ := mul_pos (sub_pos.mpr ha) hpos
  have hlin : ∀ n : ℕ, f 0 + n * δ ≤ f n := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have hstart : f 0 ≤ f n := by
        have hp := mul_nonneg (Nat.cast_nonneg n) hδ.le
        linarith
      have hp := mul_nonneg (sub_nonneg.mpr ha.le) (sub_nonneg.mpr hstart)
      have hstep := hg n
      dsimp [δ] at ih ⊢
      push_cast
      nlinarith
  obtain ⟨C, hC⟩ := hb
  obtain ⟨n, hn⟩ := exists_nat_gt ((C - f 0) / δ)
  have hn' := (div_lt_iff₀ hδ).mp hn
  have hl := hlin n
  have hu := hC n
  linarith

theorem im_eq_zero_of_bounded (z : ℂ) (hz : BoundedOrbit z) : z.im = 0 := by
  have hzero := initial_zero_of_bounded_expansion
    (fun n => |(orbit z n).im|) (2 * alpha) (by linarith [alpha_gt_half])
    (fun n => abs_nonneg _) (abs_im_expansion_of_bounded z hz)
    ⟨beta, fun n => le_trans (Complex.abs_im_le_norm _) (norm_le_beta_of_bounded z hz n)⟩
  simpa only [orbit, abs_eq_zero] using hzero

theorem bounded_iff_real_survivor (z : ℂ) :
    BoundedOrbit z ↔ z.im = 0 ∧
      ∀ n : ℕ, realOrbit z.re n ∈ Set.Icc (-beta) beta := by
  constructor
  · intro hz
    have him := im_eq_zero_of_bounded z hz
    have heq : (z.re : ℂ) = z := by apply Complex.ext <;> simp [him]
    refine ⟨him, fun n => ?_⟩
    have hn := norm_le_beta_of_bounded z hz n
    rw [← heq, orbit_ofReal] at hn
    simpa [Complex.norm_real, Real.norm_eq_abs, abs_le] using hn
  · rintro ⟨him, hsurv⟩
    have heq : (z.re : ℂ) = z := by apply Complex.ext <;> simp [him]
    refine ⟨beta, fun n => ?_⟩
    rw [← heq, orbit_ofReal]
    simpa [Complex.norm_real, Real.norm_eq_abs, abs_le] using hsurv n

/-- The filled set is defined by actual infinite-orbit boundedness. -/
def filledSet : Set ℂ := {z | BoundedOrbit z}

/-- The basin of infinity is defined by actual divergence of orbit norms. -/
def escapeBasin : Set ℂ :=
  {z | Tendsto (fun n : ℕ => ‖orbit z n‖) atTop atTop}

theorem orbit_continuous (n : ℕ) : Continuous (fun z : ℂ => orbit z n) := by
  induction n with
  | zero => simpa only [orbit] using! continuous_id
  | succ n ih => simpa only [orbit] using! (ih.pow 2).sub continuous_const

theorem filledSet_eq_iInter :
    filledSet = ⋂ n : ℕ, {z : ℂ | ‖orbit z n‖ ≤ beta} := by
  ext z
  simp only [filledSet, mem_ofPred_eq, mem_iInter, bounded_iff_norm_le_beta]

theorem isClosed_filledSet : IsClosed filledSet := by
  rw [filledSet_eq_iInter]
  exact isClosed_iInter fun n => isClosed_le (orbit_continuous n).norm continuous_const

theorem isCompact_filledSet : IsCompact filledSet := by
  apply (isCompact_closedBall (0 : ℂ) beta).of_isClosed_subset isClosed_filledSet
  intro z hz
  have hn := norm_le_beta_of_bounded z hz 0
  simpa only [mem_closedBall, dist_zero_right, orbit] using hn

theorem filledSet_subset_real : filledSet ⊆ {z : ℂ | z.im = 0} :=
  fun z hz => im_eq_zero_of_bounded z hz

theorem interior_filledSet : interior filledSet = ∅ := by
  apply eq_empty_iff_forall_notMem.mpr
  intro z hz
  have hzmem : z ∈ filledSet := interior_subset hz
  have him := im_eq_zero_of_bounded z hzmem
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hz)
  let w : ℂ := z + (ε / 2 : ℝ) * Complex.I
  have hw : w ∈ ball z ε := by
    rw [mem_ball, dist_eq_norm]
    dsimp [w]
    rw [add_sub_cancel_left, norm_mul, Complex.norm_I, mul_one,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by positivity : 0 < ε / 2)]
    linarith
  have hwim := im_eq_zero_of_bounded w (hball hw)
  have hεzero : ε / 2 = 0 := by
    simpa [w, Complex.add_im, Complex.mul_im, him] using hwim
  linarith

theorem escapeBasin_eq_compl : escapeBasin = filledSetᶜ := by
  ext z
  change Tendsto (fun n : ℕ => ‖orbit z n‖) atTop atTop ↔ ¬ BoundedOrbit z
  constructor
  · intro ht hz
    obtain ⟨C, hC⟩ := hz
    apply not_bddAbove_of_tendsto_atTop ht
    refine ⟨C, ?_⟩
    rintro r ⟨n, rfl⟩
    exact hC n
  · exact tendsto_norm_atTop_of_not_bounded z

theorem isOpen_escapeBasin : IsOpen escapeBasin := by
  rw [escapeBasin_eq_compl]
  exact isClosed_filledSet.isOpen_compl

theorem frontier_filledSet : frontier filledSet = filledSet := by
  rw [isClosed_filledSet.frontier_eq, interior_filledSet, sdiff_empty]

theorem frontier_escapeBasin : frontier escapeBasin = filledSet := by
  rw [escapeBasin_eq_compl, frontier_compl, frontier_filledSet]

theorem mem_frontier_escapeBasin_iff (z : ℂ) :
    z ∈ frontier escapeBasin ↔ BoundedOrbit z := by
  rw [frontier_escapeBasin]
  rfl

theorem orbit_beta (n : ℕ) : orbit (beta : ℂ) n = (beta : ℂ) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [orbit, ih]
    exact_mod_cast (show beta ^ 2 - 3 = beta by linarith [beta_sq])

theorem beta_mem_filledSet : (beta : ℂ) ∈ filledSet := by
  exact ⟨‖(beta : ℂ)‖, fun n => by rw [orbit_beta]⟩

theorem filledSet_nonempty : filledSet.Nonempty := ⟨beta, beta_mem_filledSet⟩

end

end GRWTSK.Radial.CantorJulia
