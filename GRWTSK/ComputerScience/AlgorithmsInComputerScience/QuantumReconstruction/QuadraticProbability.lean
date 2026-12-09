/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# Certified reconstruction in the real quadratic field

The analytic input is an explicit pair of bounds for both real embeddings of
`(a + b * sqrt 2) / D`.  The file does not infer those bounds from a quantum
circuit: that is a separate geometric/algebraic bridge obligation.

From the input we bound the coefficients, enclose the value using the rational
interval `[11/8, 3/2]` for `sqrt 2`, and certify a width of at most `1/16`.
The final comparison theorems consume that interval for the usual `1/3`, `2/3`
promise.  They do not compute the coefficients or establish a BQP simulation.
-/

namespace GRWTSK.QuantumReconstruction

noncomputable section

/-- Evaluation under the positive real embedding of `sqrt 2`. -/
def quadraticValue (a b D : ℝ) : ℝ :=
  (a + b * Real.sqrt 2) / D

/-- Both real embeddings are probabilities. This is an assumption, not a
consequence of coefficient syntax. Positivity of `D` is stated separately. -/
structure ProbabilityPairBounds (a b D : ℝ) : Prop where
  main_nonneg : 0 ≤ quadraticValue a b D
  main_le_one : quadraticValue a b D ≤ 1
  conjugate_nonneg : 0 ≤ quadraticValue a (-b) D
  conjugate_le_one : quadraticValue a (-b) D ≤ 1

/-- Clearing a positive denominator makes the four probability bounds explicit. -/
theorem numerator_bounds {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) :
    0 ≤ a + b * Real.sqrt 2 ∧ a + b * Real.sqrt 2 ≤ D ∧
    0 ≤ a - b * Real.sqrt 2 ∧ a - b * Real.sqrt 2 ≤ D := by
  constructor
  · simpa [quadraticValue] using (le_div_iff₀ hD).mp hp.main_nonneg
  constructor
  · simpa [quadraticValue] using (div_le_iff₀ hD).mp hp.main_le_one
  constructor
  · simpa [quadraticValue, neg_mul, sub_eq_add_neg] using
      (le_div_iff₀ hD).mp hp.conjugate_nonneg
  · simpa [quadraticValue, neg_mul, sub_eq_add_neg] using
      (div_le_iff₀ hD).mp hp.conjugate_le_one

/-- The rational coefficient lies in the same scale interval. -/
theorem rational_coefficient_bounds {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) : 0 ≤ a ∧ a ≤ D := by
  obtain ⟨hp0, hp1, hm0, hm1⟩ := numerator_bounds hD hp
  constructor <;> linarith

/-- The irrational coefficient has the sharp elementary bound before division. -/
theorem radical_coefficient_product_bound {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) : |b| * Real.sqrt 2 ≤ D / 2 := by
  obtain ⟨hp0, hp1, hm0, hm1⟩ := numerator_bounds hD hp
  rcases le_total 0 b with hb | hb
  · rw [abs_of_nonneg hb]
    linarith
  · rw [abs_of_nonpos hb]
    nlinarith

/-- The sharp coefficient bound uses both real embeddings. -/
theorem radical_coefficient_bound {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) : |b| ≤ D / (2 * Real.sqrt 2) := by
  have hs : 0 < 2 * Real.sqrt (2 : ℝ) := by positivity
  apply (le_div_iff₀ hs).2
  have h := radical_coefficient_product_bound hD hp
  nlinarith

/-- A slightly weaker rational bound avoids evaluating the square root. -/
theorem radical_coefficient_bound_rational {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) : |b| ≤ D / 2 := by
  have h := radical_coefficient_product_bound hD hp
  have hs : |b| ≤ |b| * Real.sqrt 2 := by
    simpa using mul_le_mul_of_nonneg_left
      (le_of_lt Real.one_lt_sqrt_two) (abs_nonneg b)
  linarith

/-- Fixed exact rational endpoints enclosing the positive square root of two. -/
theorem sqrt_two_fixed_bracket :
    (11 : ℝ) / 8 ≤ Real.sqrt 2 ∧ Real.sqrt 2 ≤ (3 : ℝ) / 2 := by
  constructor
  · apply le_of_lt
    apply Real.lt_sqrt_of_sq_lt
    norm_num
  · exact le_of_lt Real.sqrt_two_lt_three_halves

/-- A lower numerator obtained with exact rational arithmetic once `a,b` are given. -/
def lowerNumerator (a b : ℝ) : ℝ :=
  if 0 ≤ b then a + b * (11 / 8) else a + b * (3 / 2)

/-- An upper numerator obtained with exact rational arithmetic once `a,b` are given. -/
def upperNumerator (a b : ℝ) : ℝ :=
  if 0 ≤ b then a + b * (3 / 2) else a + b * (11 / 8)

/-- The branch is necessary because multiplication by a negative coefficient
reverses the square-root interval. -/
theorem numerator_enclosure (a b : ℝ) :
    lowerNumerator a b ≤ a + b * Real.sqrt 2 ∧
    a + b * Real.sqrt 2 ≤ upperNumerator a b := by
  obtain ⟨hlo, hhi⟩ := sqrt_two_fixed_bracket
  by_cases hb : 0 ≤ b
  · simp only [lowerNumerator, upperNumerator, ite_eq_left hb]
    constructor
    · simpa only [add_comm] using add_le_add_left (mul_le_mul_of_nonneg_left hlo hb) a
    · simpa only [add_comm] using add_le_add_left (mul_le_mul_of_nonneg_left hhi hb) a
  · have hbn : b ≤ 0 := le_of_lt (lt_of_not_ge hb)
    simp only [lowerNumerator, upperNumerator, ite_eq_right hb]
    constructor
    · simpa only [add_comm] using add_le_add_left (mul_le_mul_of_nonpos_left hhi hbn) a
    · simpa only [add_comm] using add_le_add_left (mul_le_mul_of_nonpos_left hlo hbn) a

/-- The numerator uncertainty is exactly one eighth of the radical coefficient. -/
theorem numerator_width (a b : ℝ) :
    upperNumerator a b - lowerNumerator a b = |b| / 8 := by
  by_cases hb : 0 ≤ b
  · simp only [lowerNumerator, upperNumerator, ite_eq_left hb, abs_of_nonneg hb]
    ring
  · have hbn : b ≤ 0 := le_of_lt (lt_of_not_ge hb)
    simp only [lowerNumerator, upperNumerator, ite_eq_right hb, abs_of_nonpos hbn]
    ring

/-- Conjugate probability bounds turn the fixed square-root interval into a
uniform numerator uncertainty bound. -/
theorem numerator_width_bound {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) :
    upperNumerator a b - lowerNumerator a b ≤ D / 16 := by
  rw [numerator_width]
  have h := radical_coefficient_bound_rational hD hp
  linarith

/-- A certified normalized interval; endpoints may extend outside `[0,1]`. -/
theorem probability_enclosure {a b D : ℝ} (hD : 0 < D) :
    lowerNumerator a b / D ≤ quadraticValue a b D ∧
    quadraticValue a b D ≤ upperNumerator a b / D := by
  obtain ⟨hlo, hhi⟩ := numerator_enclosure a b
  constructor
  · exact div_le_div_of_nonneg_right hlo (le_of_lt hD)
  · exact div_le_div_of_nonneg_right hhi (le_of_lt hD)

/-- Only a constant-precision square-root enclosure is needed for the promise
decision, once the exact coefficients and their conjugate bounds are supplied. -/
theorem probability_interval_width_bound {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) :
    upperNumerator a b / D - lowerNumerator a b / D ≤ (1 : ℝ) / 16 := by
  rw [← sub_div]
  apply (div_le_iff₀ hD).2
  have h := numerator_width_bound hD hp
  linarith

/-- A promised low acceptance probability puts the complete certified interval
strictly below the decision threshold. -/
theorem low_promise_upper_lt_half {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) (hlow : quadraticValue a b D ≤ 1 / 3) :
    upperNumerator a b / D < (1 : ℝ) / 2 := by
  obtain ⟨hlo, _hhi⟩ := probability_enclosure (a := a) (b := b) hD
  have hw := probability_interval_width_bound hD hp
  linarith

/-- A promised high acceptance probability puts the complete certified interval
strictly above the decision threshold. -/
theorem high_promise_half_lt_lower {a b D : ℝ} (hD : 0 < D)
    (hp : ProbabilityPairBounds a b D) (hhigh : 2 / 3 ≤ quadraticValue a b D) :
    (1 : ℝ) / 2 < lowerNumerator a b / D := by
  obtain ⟨_hlo, hhi⟩ := probability_enclosure (a := a) (b := b) hD
  have hw := probability_interval_width_bound hD hp
  linarith

/-- Explicit dyadic specialization of the scale and coefficient bounds. -/
theorem dyadic_coefficient_and_width_bounds (a b : ℤ) (h : ℕ)
    (hp : ProbabilityPairBounds (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h)) :
    0 ≤ (a : ℝ) ∧ (a : ℝ) ≤ (2 : ℝ) ^ h ∧
    |(b : ℝ)| ≤ (2 : ℝ) ^ h / 2 ∧
    upperNumerator (a : ℝ) (b : ℝ) - lowerNumerator (a : ℝ) (b : ℝ) ≤
      (2 : ℝ) ^ h / 16 := by
  have hD : 0 < (2 : ℝ) ^ h := by positivity
  obtain ⟨ha0, ha1⟩ := rational_coefficient_bounds hD hp
  exact ⟨ha0, ha1, radical_coefficient_bound_rational hD hp,
    numerator_width_bound hD hp⟩

end

/-- A computable rational lower endpoint for an integer coefficient encoding. -/
def dyadicLower (a b : ℤ) (h : ℕ) : ℚ :=
  (if 0 ≤ b then (a : ℚ) + b * (11 / 8) else (a : ℚ) + b * (3 / 2)) /
    (2 : ℚ) ^ h

/-- A computable rational upper endpoint for an integer coefficient encoding. -/
def dyadicUpper (a b : ℤ) (h : ℕ) : ℚ :=
  (if 0 ≤ b then (a : ℚ) + b * (3 / 2) else (a : ℚ) + b * (11 / 8)) /
    (2 : ℚ) ^ h

theorem cast_dyadicLower (a b : ℤ) (h : ℕ) :
    (dyadicLower a b h : ℝ) = lowerNumerator (a : ℝ) (b : ℝ) / (2 : ℝ) ^ h := by
  by_cases hb : 0 ≤ b
  · have hbR : 0 ≤ (b : ℝ) := by exact_mod_cast hb
    simp [dyadicLower, lowerNumerator, hb, hbR]
  · have hbR : ¬0 ≤ (b : ℝ) := by exact_mod_cast hb
    simp [dyadicLower, lowerNumerator, hb, hbR]

theorem cast_dyadicUpper (a b : ℤ) (h : ℕ) :
    (dyadicUpper a b h : ℝ) = upperNumerator (a : ℝ) (b : ℝ) / (2 : ℝ) ^ h := by
  by_cases hb : 0 ≤ b
  · have hbR : 0 ≤ (b : ℝ) := by exact_mod_cast hb
    simp [dyadicUpper, upperNumerator, hb, hbR]
  · have hbR : ¬0 ≤ (b : ℝ) := by exact_mod_cast hb
    simp [dyadicUpper, upperNumerator, hb, hbR]

/-- Correctness and width certificate for the actual rational endpoints. -/
theorem dyadic_interval_certificate (a b : ℤ) (h : ℕ)
    (hp : ProbabilityPairBounds (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h)) :
    (dyadicLower a b h : ℝ) ≤ quadraticValue (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h) ∧
    quadraticValue (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h) ≤ (dyadicUpper a b h : ℝ) ∧
    (dyadicUpper a b h : ℝ) - (dyadicLower a b h : ℝ) ≤ (1 : ℝ) / 16 := by
  have hD : 0 < (2 : ℝ) ^ h := by positivity
  rw [cast_dyadicLower, cast_dyadicUpper]
  obtain ⟨hlo, hhi⟩ := probability_enclosure (a := (a : ℝ)) (b := (b : ℝ)) hD
  exact ⟨hlo, hhi, probability_interval_width_bound hD hp⟩

/-- An exact rational comparison once the encoded coefficients have been supplied.
No coefficient extractor or running-time bound for one is asserted here. -/
def dyadicDecision (a b : ℤ) (h : ℕ) : Bool :=
  decide ((1 : ℚ) / 2 < dyadicLower a b h)

/-- The rational decision returns `false` on the low side of the promise. -/
theorem dyadicDecision_of_low (a b : ℤ) (h : ℕ)
    (hp : ProbabilityPairBounds (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h))
    (hlow : quadraticValue (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h) ≤ 1 / 3) :
    dyadicDecision a b h = false := by
  obtain ⟨hlo, hhi, _hw⟩ := dyadic_interval_certificate a b h hp
  have hn : ¬(1 : ℚ) / 2 < dyadicLower a b h := by
    intro ht
    have htR : (((1 : ℚ) / 2 : ℚ) : ℝ) < (dyadicLower a b h : ℝ) :=
      (Rat.cast_lt).2 ht
    norm_num at htR
    linarith
  exact decide_eq_false hn

/-- The rational decision returns `true` on the high side of the promise. -/
theorem dyadicDecision_of_high (a b : ℤ) (h : ℕ)
    (hp : ProbabilityPairBounds (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h))
    (hhigh : 2 / 3 ≤ quadraticValue (a : ℝ) (b : ℝ) ((2 : ℝ) ^ h)) :
    dyadicDecision a b h = true := by
  have hD : 0 < (2 : ℝ) ^ h := by positivity
  have hl := high_promise_half_lt_lower hD hp hhigh
  have htR : (((1 : ℚ) / 2 : ℚ) : ℝ) < (dyadicLower a b h : ℝ) := by
    rw [cast_dyadicLower]
    norm_num
    exact hl
  have ht : (1 : ℚ) / 2 < dyadicLower a b h := (Rat.cast_lt).1 htR
  exact decide_eq_true ht

end GRWTSK.QuantumReconstruction
