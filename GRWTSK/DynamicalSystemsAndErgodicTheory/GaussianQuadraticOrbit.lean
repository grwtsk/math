import GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadratic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Int.Interval

/-!
# A finite decision for the original zero seed

Authors: grwtsk contributors.

The original seed zero is separate from the critical seed. Gaussian integer
coordinates, an explicit escape radius, and a finite-state argument determine
whether its entire orbit is bounded.
-/

namespace GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit

open FourIntegerQuadratic

def gaussianStep (q : Label) (z : ℤ × ℤ) : ℤ × ℤ :=
  (z.1 ^ 2 - z.2 ^ 2 + (q.a : ℤ) * z.1 - (q.b : ℤ) * z.2 + q.c,
    2 * z.1 * z.2 + (q.b : ℤ) * z.1 + (q.a : ℤ) * z.2 + q.d)

def gaussianOrbit (q : Label) : ℕ → ℤ × ℤ
  | 0 => (0, 0)
  | n + 1 => gaussianStep q (gaussianOrbit q n)

def embed (z : ℤ × ℤ) : ℂ := (z.1 : ℂ) + (z.2 : ℂ) * Complex.I

theorem embed_step (q : Label) (z : ℤ × ℤ) :
    embed (gaussianStep q z) = polynomial q (embed z) := by
  apply Complex.ext <;>
    norm_num [embed, gaussianStep, polynomial,
      FourIntegerQuadraticArithmetic.quadratic, pow_two,
      Complex.mul_re, Complex.mul_im] <;> ring

theorem embed_orbit (q : Label) (n : ℕ) :
    embed (gaussianOrbit q n) = originalOrbit q 0 n := by
  induction n with
  | zero => simp [gaussianOrbit, embed, originalOrbit]
  | succ n ih => rw [gaussianOrbit, embed_step, ih, originalOrbit]

def radius (q : Label) : ℕ := q.a + q.b + q.c + q.d + 2

theorem radius_ge_two (q : Label) : 2 ≤ radius q := by simp [radius]

theorem norm_polynomial_lower (q : Label) (z : ℂ) :
    ‖z‖ ^ 2 - (q.a + q.b : ℝ) * ‖z‖ - (q.c + q.d : ℝ) ≤
      ‖polynomial q z‖ := by
  let B : ℂ := (q.a : ℂ) + (q.b : ℂ) * Complex.I
  let C : ℂ := (q.c : ℂ) + (q.d : ℂ) * Complex.I
  have hB : ‖B‖ ≤ (q.a : ℝ) + q.b := by
    calc
      ‖B‖ ≤ ‖(q.a : ℂ)‖ + ‖(q.b : ℂ) * Complex.I‖ := norm_add_le _ _
      _ = (q.a : ℝ) + q.b := by simp
  have hC : ‖C‖ ≤ (q.c : ℝ) + q.d := by
    calc
      ‖C‖ ≤ ‖(q.c : ℂ)‖ + ‖(q.d : ℂ) * Complex.I‖ := norm_add_le _ _
      _ = (q.c : ℝ) + q.d := by simp
  have heq : polynomial q z - (B * z + C) = z ^ 2 := by
    simp only [polynomial, FourIntegerQuadraticArithmetic.quadratic, B, C]
    push_cast
    ring
  have hrev := norm_sub_le (polynomial q z) (B * z + C)
  rw [heq, norm_pow] at hrev
  have hup := norm_add_le (B * z) C
  rw [norm_mul] at hup
  have hmul := mul_le_mul_of_nonneg_right hB (norm_nonneg z)
  linarith

/-- The explicit threshold doubles the norm at every subsequent step. -/
theorem norm_polynomial_doubles (q : Label) (z : ℂ)
    (hz : (radius q : ℝ) ≤ ‖z‖) : 2 * ‖z‖ ≤ ‖polynomial q z‖ := by
  have hR : (radius q : ℝ) = (q.a : ℝ) + q.b + q.c + q.d + 2 := by
    simp [radius]
  have hr2 : 2 ≤ ‖z‖ := by
    have hR2 : (2 : ℝ) ≤ radius q := by exact_mod_cast radius_ge_two q
    exact hR2.trans hz
  have hprod : 0 ≤ ‖z‖ *
      (‖z‖ - (q.a : ℝ) - q.b - q.c - q.d - 2) :=
    mul_nonneg (norm_nonneg z) (by linarith)
  have hprod' : 0 ≤ ((q.c : ℝ) + q.d) * (‖z‖ - 1) :=
    mul_nonneg (by positivity) (by linarith)
  nlinarith [norm_polynomial_lower q z]

theorem originalOrbit_add (q : Label) (z : ℂ) (m n : ℕ) :
    originalOrbit q z (m + n) = originalOrbit q (originalOrbit q z m) n := by
  induction n with
  | zero => simp [originalOrbit]
  | succ n ih => simp [originalOrbit, ih]

/-- Crossing the threshold is an infinite-time escape certificate. -/
theorem not_bounded_of_threshold (q : Label) (z : ℂ)
    (hz : (radius q : ℝ) ≤ ‖z‖) : ¬BoundedOriginal q z := by
  have hRpos : (0 : ℝ) < radius q := by
    have := radius_ge_two q
    exact_mod_cast (show 0 < radius q by omega)
  have lower : ∀ n : ℕ, ((n : ℝ) + 1) * radius q ≤ ‖originalOrbit q z n‖ := by
    intro n
    induction n with
    | zero => simpa [originalOrbit] using hz
    | succ n ih =>
      have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg _
      have hRn : (radius q : ℝ) ≤ ‖originalOrbit q z n‖ := by nlinarith
      have hs := norm_polynomial_doubles q (originalOrbit q z n) hRn
      rw [originalOrbit]
      push_cast
      nlinarith
  rintro ⟨S, hS⟩
  obtain ⟨n, hn⟩ := exists_nat_gt (S / radius q)
  have hlarge : S < (n : ℝ) * radius q := (div_lt_iff₀ hRpos).mp hn
  have hlow := lower n
  have hupp := hS n
  linarith

theorem not_bounded_of_threshold_at (q : Label) (z : ℂ) (n : ℕ)
    (hn : (radius q : ℝ) ≤ ‖originalOrbit q z n‖) :
    ¬BoundedOriginal q z := by
  intro h
  obtain ⟨S, hS⟩ := h
  apply not_bounded_of_threshold q (originalOrbit q z n) hn
  refine ⟨S, fun m => ?_⟩
  rw [← originalOrbit_add]
  exact hS (n + m)

/-- Determinism propagates any repeated state to equal tails. -/
theorem repeat_tails (q : Label) (z : ℂ) (i j : ℕ)
    (h : originalOrbit q z i = originalOrbit q z j) (k : ℕ) :
    originalOrbit q z (i + k) = originalOrbit q z (j + k) := by
  induction k with
  | zero => simpa using h
  | succ k ih => simp [originalOrbit, ih]

theorem repeat_range (q : Label) (z : ℂ) (i j : ℕ) (hij : i < j)
    (h : originalOrbit q z i = originalOrbit q z j) (n : ℕ) :
    ∃ m < j, originalOrbit q z n = originalOrbit q z m := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hn : n < j
    · exact ⟨n, hn, rfl⟩
    · have hless : i + (n - j) < n := by omega
      obtain ⟨m, hm, heq⟩ := ih (i + (n - j)) hless
      refine ⟨m, hm, ?_⟩
      have htail := repeat_tails q z i j h (n - j)
      have hjn : j + (n - j) = n := by omega
      rw [hjn] at htail
      exact htail.symm.trans heq

/-- Any repeated state proves boundedness of the entire original orbit. -/
theorem bounded_of_repeat (q : Label) (z : ℂ) (i j : ℕ) (hij : i < j)
    (h : originalOrbit q z i = originalOrbit q z j) : BoundedOriginal q z := by
  refine ⟨∑ m ∈ Finset.range j, ‖originalOrbit q z m‖, fun n => ?_⟩
  obtain ⟨m, hm, heq⟩ := repeat_range q z i j hij h n
  rw [heq]
  exact Finset.single_le_sum (fun k _ => norm_nonneg _) (Finset.mem_range.mpr hm)

def square (q : Label) : Finset (ℤ × ℤ) :=
  (Finset.Icc (-(radius q : ℤ)) (radius q : ℤ)).product
    (Finset.Icc (-(radius q : ℤ)) (radius q : ℤ))

def stateCount (q : Label) : ℕ := (2 * radius q + 1) ^ 2

theorem square_card (q : Label) : (square q).card = stateCount q := by
  unfold square
  rw [Finset.product_eq_sprod, Finset.card_product, Int.card_Icc]
  have heq : (radius q : ℤ) + 1 - -(radius q : ℤ) = (2 * radius q + 1 : ℕ) := by
    push_cast
    ring
  rw [heq, Int.toNat_natCast]
  simp [stateCount, pow_two]

theorem state_mem_square_of_norm_lt (q : Label) (n : ℕ)
    (h : ‖originalOrbit q 0 n‖ < radius q) : gaussianOrbit q n ∈ square q := by
  rw [← embed_orbit] at h
  have hx := Complex.abs_re_le_norm (embed (gaussianOrbit q n))
  have hy := Complex.abs_im_le_norm (embed (gaussianOrbit q n))
  have hx' : |((gaussianOrbit q n).1 : ℝ)| < radius q := by
    simpa [embed] using hx.trans_lt h
  have hy' : |((gaussianOrbit q n).2 : ℝ)| < radius q := by
    simpa [embed] using hy.trans_lt h
  obtain ⟨hx0, hx1⟩ := abs_lt.mp hx'
  obtain ⟨hy0, hy1⟩ := abs_lt.mp hy'
  unfold square
  rw [Finset.product_eq_sprod, Finset.mem_product]
  constructor
  · apply Finset.mem_Icc.mpr
    constructor
    · exact_mod_cast hx0.le
    · exact_mod_cast hx1.le
  · apply Finset.mem_Icc.mpr
    constructor
    · exact_mod_cast hy0.le
    · exact_mod_cast hy1.le

/-- Within one more state than the finite square contains, the orbit has
either crossed the escape threshold or repeated a state. -/
theorem escape_or_repeat (q : Label) :
    (∃ n ≤ stateCount q, (radius q : ℝ) ≤ ‖originalOrbit q 0 n‖) ∨
    ∃ i j : ℕ, i < j ∧ j ≤ stateCount q ∧
      originalOrbit q 0 i = originalOrbit q 0 j := by
  classical
  by_cases he : ∃ n ≤ stateCount q, (radius q : ℝ) ≤ ‖originalOrbit q 0 n‖
  · exact Or.inl he
  right
  have hmem : ∀ n ∈ Finset.range (stateCount q + 1), gaussianOrbit q n ∈ square q := by
    intro n hn
    apply state_mem_square_of_norm_lt
    have hn' : n ≤ stateCount q := Nat.lt_succ_iff.mp (Finset.mem_range.mp hn)
    exact lt_of_not_ge (fun h => he ⟨n, hn', h⟩)
  obtain ⟨i, hi, j, hj, hne, heq⟩ :=
    Finset.exists_ne_map_eq_of_card_lt_of_maps_to
      (show (square q).card < (Finset.range (stateCount q + 1)).card by
        rw [square_card, Finset.card_range]; omega) hmem
  have hi' : i ≤ stateCount q := Nat.lt_succ_iff.mp (Finset.mem_range.mp hi)
  have hj' : j ≤ stateCount q := Nat.lt_succ_iff.mp (Finset.mem_range.mp hj)
  have heq' : originalOrbit q 0 i = originalOrbit q 0 j := by
    rw [← embed_orbit, ← embed_orbit, heq]
  rcases lt_or_gt_of_ne hne with hij | hji
  · exact ⟨i, j, hij, hj', heq'⟩
  · exact ⟨j, i, hji, hi', heq'.symm⟩

theorem bounded_zero_iff_repeat (q : Label) :
    BoundedOriginal q 0 ↔ ∃ i j : ℕ, i < j ∧ j ≤ stateCount q ∧
      originalOrbit q 0 i = originalOrbit q 0 j := by
  constructor
  · intro hb
    rcases escape_or_repeat q with ⟨n, _, hn⟩ | hrepeat
    · exact False.elim (not_bounded_of_threshold_at q 0 n hn hb)
    · exact hrepeat
  · rintro ⟨i, j, hij, _, heq⟩
    exact bounded_of_repeat q 0 i j hij heq

theorem bounded_zero_iff_finite_no_escape (q : Label) :
    BoundedOriginal q 0 ↔ ∀ n ≤ stateCount q,
      ‖originalOrbit q 0 n‖ < radius q := by
  constructor
  · intro hb n _
    exact lt_of_not_ge (fun hn => not_bounded_of_threshold_at q 0 n hn hb)
  · intro hn
    rcases escape_or_repeat q with ⟨n, hN, he⟩ | ⟨i, j, hij, _, heq⟩
    · exact False.elim ((not_lt_of_ge he) (hn n hN))
    · exact bounded_of_repeat q 0 i j hij heq

/-- Squared norm of a state, entirely in integer arithmetic. -/
def gaussianNormSq (q : Label) (n : ℕ) : ℤ :=
  (gaussianOrbit q n).1 ^ 2 + (gaussianOrbit q n).2 ^ 2

theorem norm_sq_eq_integer (q : Label) (n : ℕ) :
    ‖originalOrbit q 0 n‖ ^ 2 = (gaussianNormSq q n : ℝ) := by
  rw [← embed_orbit, Complex.sq_norm]
  norm_num [embed, gaussianNormSq, Complex.normSq_apply, pow_two]

theorem threshold_iff_integer (q : Label) (n : ℕ) :
    (radius q : ℝ) ≤ ‖originalOrbit q 0 n‖ ↔
      (radius q : ℤ) ^ 2 ≤ gaussianNormSq q n := by
  rw [← sq_le_sq₀ (Nat.cast_nonneg (radius q)) (norm_nonneg _), norm_sq_eq_integer]
  exact_mod_cast (Iff.rfl : (radius q : ℤ) ^ 2 ≤ gaussianNormSq q n ↔
    (radius q : ℤ) ^ 2 ≤ gaussianNormSq q n)

theorem bounded_zero_iff_integer_test (q : Label) :
    BoundedOriginal q 0 ↔ ∀ n ≤ stateCount q,
      gaussianNormSq q n < (radius q : ℤ) ^ 2 := by
  rw [bounded_zero_iff_finite_no_escape]
  constructor <;> intro h n hn
  · by_contra he
    have he' := (threshold_iff_integer q n).mpr (le_of_not_gt he)
    exact (not_lt_of_ge he') (h n hn)
  · by_contra he
    have he' := (threshold_iff_integer q n).mp (le_of_not_gt he)
    exact (not_lt_of_ge he') (h n hn)

/-- A terminating exact decision procedure for the original zero-seed orbit.
Its loop bound depends on the numerical coefficient magnitudes. -/
def zeroBoundedDecision (q : Label) : Bool :=
  decide (∀ n : Fin (stateCount q + 1),
    gaussianNormSq q n < (radius q : ℤ) ^ 2)

theorem zeroBoundedDecision_correct (q : Label) :
    zeroBoundedDecision q = true ↔ BoundedOriginal q 0 := by
  rw [zeroBoundedDecision, decide_eq_true_eq, bounded_zero_iff_integer_test]
  constructor
  · intro h n hn
    exact h ⟨n, by omega⟩
  · intro h n
    exact h n (by have := n.isLt; omega)

end GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit
