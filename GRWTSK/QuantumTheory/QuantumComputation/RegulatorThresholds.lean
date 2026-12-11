/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Group.Unbundled.Int
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Guarded thresholds for a separated set on the real line

A guard shifts a mesh point by half a step when it signals proximity to the set.
The guard may choose either value in its transition region. These estimates apply
to the integer multiples of a positive real regulator once the two guard guarantees
are available.
-/

namespace GRWTSK.QuantumComputation.RegulatorThresholds

/-- A true guard moves the threshold half a mesh step to the right. -/
noncomputable def threshold (h y : ℝ) (guard : Bool) : ℝ :=
  y + if guard then h / 2 else 0

/-- Every point of the separated set keeps a positive margin from the guarded threshold. -/
theorem separated_margin {S : Set ℝ} {h y : ℝ} (hh : 0 < h) (b : Bool)
    (hsep : ∀ s ∈ S, ∀ z ∈ S, s ≠ z → 2 * h ≤ |s - z|)
    (hoff : b = false → ∀ z ∈ S, h / 16 ≤ |y - z|)
    (hon : b = true → ∃ s ∈ S, |y - s| ≤ h / 8) :
    ∀ z ∈ S, h / 16 ≤ |threshold h y b - z| := by
  intro z hz
  cases b with
  | false => simpa [threshold] using hoff rfl z hz
  | true =>
    obtain ⟨s, hs, hnear⟩ := hon rfl
    change h / 16 ≤ |y + h / 2 - z|
    by_cases heq : s = z
    · subst z
      have hlo := (abs_le.mp hnear).1
      linarith [le_abs_self (y + h / 2 - s)]
    · have hdist : |s - (y + h / 2)| ≤ h / 8 + h / 2 := by
        have hy : |s - y| ≤ h / 8 := (abs_sub_comm s y).trans_le hnear
        have hhalf : |y - (y + h / 2)| = h / 2 := by
          rw [show y - (y + h / 2) = -(h / 2) by ring, abs_neg, abs_of_pos (by linarith)]
        linarith [abs_sub_le s y (y + h / 2)]
      linarith [hsep s hs z hz heq, abs_sub_le s (y + h / 2) z]

/-- Distinct integer multiples of a nonnegative real are at least that real apart. -/
theorem multiple_separation {R : ℝ} (hR : 0 ≤ R) {j k : ℤ} (hne : j ≠ k) :
    R ≤ |(j : ℝ) * R - (k : ℝ) * R| := by
  have hint : (1 : ℤ) ≤ |j - k| := Int.one_le_abs (sub_ne_zero.mpr hne)
  have hdist : (1 : ℝ) ≤ |(j : ℝ) - (k : ℝ)| := by exact_mod_cast hint
  rw [← sub_mul, abs_mul, abs_of_nonneg hR]
  simpa using mul_le_mul_of_nonneg_right hdist hR

/-- In particular the threshold is safe for every regulator multiple, including `R`
itself (`k = 1`). -/
theorem multiple_margin {h y R : ℝ} (hh : 0 < h) (hR : 2 * h ≤ R) (b : Bool)
    (hoff : b = false → ∀ k : ℤ, h / 16 ≤ |y - (k : ℝ) * R|)
    (hon : b = true → ∃ k : ℤ, |y - (k : ℝ) * R| ≤ h / 8) (k : ℤ) :
    h / 16 ≤ |threshold h y b - (k : ℝ) * R| := by
  let S : Set ℝ := Set.range (fun k : ℤ ↦ (k : ℝ) * R)
  apply separated_margin (S := S) hh b _ _ _ _ ⟨k, rfl⟩
  · rintro _ ⟨i, rfl⟩ _ ⟨j, rfl⟩ hne
    exact hR.trans (multiple_separation (by linarith) (fun h ↦ hne (h ▸ rfl)))
  · rintro hb _ ⟨j, rfl⟩
    exact hoff hb j
  · intro hb
    obtain ⟨j, hj⟩ := hon hb
    exact ⟨_, ⟨j, rfl⟩, hj⟩

/-- An estimate closer to the target than the guard margin gives the correct
threshold comparison. -/
theorem comparison_of_margin {r R t δ : ℝ}
    (happrox : |r - R| < δ) (hguard : δ ≤ |t - R|) : r < t ↔ R < t := by
  obtain ⟨hlo, hhi⟩ := abs_lt.mp happrox
  by_cases h : R < t
  · rw [abs_of_nonneg (sub_nonneg.mpr h.le)] at hguard
    exact iff_of_true (by linarith) h
  · rw [abs_of_nonpos (sub_nonpos.mpr (le_of_not_gt h))] at hguard
    exact iff_of_false (by intro hr; linarith) h

/-- Consecutive thresholds remain ordered for every pair of guard outputs. -/
theorem adjacent_spacing {h : ℝ} (hh : 0 ≤ h) (y : ℝ) (b c : Bool) :
    h / 2 ≤ threshold h (y + h) c - threshold h y b ∧
      threshold h (y + h) c - threshold h y b ≤ 3 * h / 2 := by
  cases b <;> cases c <;> simp only [threshold, Bool.false_eq_true,
    ↓reduceIte, add_zero] <;> constructor <;> linarith

/-- The midpoint of an adjacent bracket has worst-case error three quarters of a
mesh step, even when the two endpoint guards disagree. -/
theorem bracket_midpoint {h y R : ℝ} (hh : 0 ≤ h) (b c : Bool)
    (hlo : threshold h y b ≤ R) (hhi : R ≤ threshold h (y + h) c) :
    |(threshold h y b + threshold h (y + h) c) / 2 - R| ≤ 3 * h / 4 := by
  have hwidth := (adjacent_spacing hh y b c).2
  exact abs_le.mpr ⟨by linarith, by linarith⟩

private theorem first_crossing (u : ℕ → ℝ) (R : ℝ) (hlo : u 0 < R) (N : ℕ)
    (hhi : R ≤ u N) : ∃ j < N, u j < R ∧ R ≤ u (j + 1) := by
  induction N with
  | zero => exact (hlo.not_ge hhi).elim
  | succ N ih =>
    by_cases h : R ≤ u N
    · obtain ⟨j, hj, hr⟩ := ih h
      exact ⟨j, hj.trans (Nat.lt_succ_self _), hr⟩
    · exact ⟨N, Nat.lt_succ_self _, lt_of_not_ge h, hhi⟩

/-- A finite guarded mesh straddling `R` contains an adjacent bracket whose
explicit midpoint realizes the stated error. -/
theorem mesh_bracket {h y R : ℝ} (hh : 0 ≤ h) (guard : ℕ → Bool) (N : ℕ)
    (hlo : threshold h y (guard 0) < R)
    (hhi : R ≤ threshold h (y + (N : ℝ) * h) (guard N)) :
    let u (j : ℕ) := threshold h (y + (j : ℝ) * h) (guard j)
    ∃ j < N, u j < R ∧ R ≤ u (j + 1) ∧ |(u j + u (j + 1)) / 2 - R| ≤ 3 * h / 4 := by
  let u (j : ℕ) := threshold h (y + (j : ℝ) * h) (guard j)
  obtain ⟨j, hj, hl, hr⟩ := first_crossing u R (by simpa [u] using hlo) N hhi
  refine ⟨j, hj, hl, hr, ?_⟩
  have hn : y + ((j + 1 : ℕ) : ℝ) * h = y + (j : ℝ) * h + h := by push_cast; ring
  change R ≤ threshold h (y + ((j + 1 : ℕ) : ℝ) * h) (guard (j + 1)) at hr
  rw [hn] at hr
  dsimp only
  rw [hn]
  exact bracket_midpoint hh _ _ hl.le hr

/-- Select the candidate farther from the estimate, choosing the lower one on a tie. -/
noncomputable def localCutoff (k e : ℝ) : ℝ :=
  if |k + 5 / 8 - e| ≤ |k + 3 / 8 - e| then k + 3 / 8 else k + 5 / 8

/-- The selected cutoff always stays within its two prescribed offsets. -/
theorem local_cutoff_bounds (k e : ℝ) :
    k + 3 / 8 ≤ localCutoff k e ∧ localCutoff k e ≤ k + 5 / 8 := by
  unfold localCutoff
  split <;> constructor <;> linarith

/-- The larger of the two distances from the estimate is at least one eighth. -/
theorem local_cutoff_estimate_margin (k e : ℝ) : 1 / 8 ≤ |localCutoff k e - e| := by
  have hsum : 1 / 4 ≤ |k + 3 / 8 - e| + |k + 5 / 8 - e| := by
    linarith [neg_le_abs (k + 3 / 8 - e), le_abs_self (k + 5 / 8 - e)]
  unfold localCutoff
  split <;> linarith

/-- Outside the unit neighborhood of the center the estimate can be arbitrary. -/
theorem local_cutoff_outside {k T : ℝ} (e : ℝ) (hfar : 1 ≤ |k - T|) :
    3 / 8 ≤ |localCutoff k e - T| := by
  obtain ⟨hlo, hhi⟩ := local_cutoff_bounds k e
  by_contra! h
  obtain ⟨hl, hu⟩ := abs_lt.mp h
  exact (not_lt_of_ge hfar) (abs_lt.mpr ⟨by linarith, by linarith⟩)

/-- Accuracy only within the unit neighborhood of the center suffices for a uniform
three-thirty-seconds margin from the true target. -/
theorem local_cutoff_margin {k e T : ℝ} (hlocal : |k - T| < 1 → |e - T| ≤ 1 / 32) :
    3 / 32 ≤ |localCutoff k e - T| := by
  by_cases hnear : |k - T| < 1
  · have h := abs_sub_le (localCutoff k e) T e
    rw [abs_sub_comm T e] at h
    linarith [hlocal hnear, local_cutoff_estimate_margin k e]
  · linarith [local_cutoff_outside e (le_of_not_gt hnear)]

/-- If the cutoffs indexed by consecutive integers straddle the target, the upper
index estimates the target to within five eighths. Each cutoff may use its own estimate. -/
theorem local_bracket_round (k : ℤ) {ePrev e T : ℝ}
    (hlo : localCutoff ((k - 1 : ℤ) : ℝ) ePrev ≤ T) (hhi : T ≤ localCutoff (k : ℝ) e) :
    |(k : ℝ) - T| ≤ 5 / 8 := by
  have hprev := (local_cutoff_bounds ((k - 1 : ℤ) : ℝ) ePrev).1
  have hnext := (local_cutoff_bounds (k : ℝ) e).2
  push_cast at hlo hprev
  exact abs_le.mpr ⟨by linarith, by linarith⟩

end GRWTSK.QuantumComputation.RegulatorThresholds
