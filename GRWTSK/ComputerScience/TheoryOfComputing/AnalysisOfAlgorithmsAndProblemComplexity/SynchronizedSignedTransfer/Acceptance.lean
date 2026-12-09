/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Rational acceptance intervals with the original height normalization

By grwtsk contributors.

This file proves the numerical readout step for an already sound scalar enclosure.
The scalar is real; in particular, no rationality assumption is made for a scalar
of the form `u + v * sqrt 2`.  Rational endpoints are divided by `2^h`, where `h`
is the original source height supplied as an explicit parameter.

The input width is `2^h / 16`.  Writing `2^(h - 4)` with a natural-number exponent
would incorrectly truncate the exponent when `h < 4`.

The source-to-scalar identity, construction of the enclosure, certificate replay,
and all machine-time bounds are separate obligations.  No quantum source compiler,
universal efficient evaluator, Weil-positivity implication, or complexity-class
equality is asserted here.  See the adjacent `Acceptance.md`.
-/

namespace GRWTSK.SynchronizedSignedTransfer.Acceptance

/-- Two exact rational endpoints.  Their order is supplied by an enclosure proof. -/
structure RationalInterval where
  lower : ℚ
  upper : ℚ

/-- Positive normalization inherited from the original source. -/
def heightScale (h : ℕ) : ℝ := (2 : ℝ) ^ h

theorem heightScale_pos (h : ℕ) : 0 < heightScale h := by
  exact pow_pos (by norm_num) h

namespace RationalInterval

/-- The interval contains the indicated real scalar. -/
def Encloses (I : RationalInterval) (s : ℝ) : Prop :=
  (I.lower : ℝ) ≤ s ∧ s ≤ (I.upper : ℝ)

/-- The width is measured after embedding the exact endpoints in the reals. -/
def width (I : RationalInterval) : ℝ := (I.upper : ℝ) - (I.lower : ℝ)

/-- Divide both exact endpoints by the original power of two. -/
def normalize (I : RationalInterval) (h : ℕ) : RationalInterval where
  lower := I.lower / (2 : ℚ) ^ h
  upper := I.upper / (2 : ℚ) ^ h

/-- An executable exact-rational threshold test.  Correctness requires the promise
and enclosure hypotheses proved below. -/
def accepts (I : RationalInterval) : Bool :=
  decide ((1 / 2 : ℚ) < I.lower)

theorem lower_le_upper (I : RationalInterval) {s : ℝ}
    (hI : I.Encloses s) : (I.lower : ℝ) ≤ (I.upper : ℝ) :=
  hI.1.trans hI.2

@[simp] theorem normalize_lower (I : RationalInterval) (h : ℕ) :
    ((I.normalize h).lower : ℝ) = (I.lower : ℝ) / heightScale h := by
  have hpow : (((2 : ℚ) ^ h : ℚ) : ℝ) = (2 : ℝ) ^ h := by
    simpa using (map_pow (Rat.castHom ℝ) (2 : ℚ) h)
  simp [normalize, heightScale, hpow]

@[simp] theorem normalize_upper (I : RationalInterval) (h : ℕ) :
    ((I.normalize h).upper : ℝ) = (I.upper : ℝ) / heightScale h := by
  have hpow : (((2 : ℚ) ^ h : ℚ) : ℝ) = (2 : ℝ) ^ h := by
    simpa using (map_pow (Rat.castHom ℝ) (2 : ℚ) h)
  simp [normalize, heightScale, hpow]

theorem normalize_encloses (I : RationalInterval) (h : ℕ) {s : ℝ}
    (hI : I.Encloses s) :
    (I.normalize h).Encloses (s / heightScale h) := by
  constructor
  · rw [normalize_lower]
    exact div_le_div_of_nonneg_right hI.1 (le_of_lt (heightScale_pos h))
  · rw [normalize_upper]
    exact div_le_div_of_nonneg_right hI.2 (le_of_lt (heightScale_pos h))

theorem normalize_width (I : RationalInterval) (h : ℕ) :
    (I.normalize h).width = I.width / heightScale h := by
  simp [width, sub_div]

/-- The requested scalar width gives a probability interval of width at most
`1/16`, for every natural height including `0`, `1`, `2`, and `3`. -/
theorem normalize_width_le (I : RationalInterval) (h : ℕ)
    (hwidth : I.width ≤ heightScale h / 16) :
    (I.normalize h).width ≤ (1 / 16 : ℝ) := by
  rw [normalize_width]
  apply (div_le_iff₀ (heightScale_pos h)).2
  nlinarith [hwidth]

/-- A yes instance remains at least `29/48` at the lower endpoint. -/
theorem lower_margin_of_yes (I : RationalInterval) {p : ℝ}
    (hI : I.Encloses p) (hwidth : I.width ≤ (1 / 16 : ℝ))
    (hyes : (2 / 3 : ℝ) ≤ p) :
    (29 / 48 : ℝ) ≤ (I.lower : ℝ) := by
  dsimp [width] at hwidth
  linarith [hI.2]

/-- A no instance remains at most `19/48` at the upper endpoint. -/
theorem upper_margin_of_no (I : RationalInterval) {p : ℝ}
    (hI : I.Encloses p) (hwidth : I.width ≤ (1 / 16 : ℝ))
    (hno : p ≤ (1 / 3 : ℝ)) :
    (I.upper : ℝ) ≤ (19 / 48 : ℝ) := by
  dsimp [width] at hwidth
  linarith [hI.1]

theorem accepts_eq_true_of_yes (I : RationalInterval) {p : ℝ}
    (hI : I.Encloses p) (hwidth : I.width ≤ (1 / 16 : ℝ))
    (hyes : (2 / 3 : ℝ) ≤ p) : I.accepts = true := by
  have hmargin := I.lower_margin_of_yes hI hwidth hyes
  have hr : (1 / 2 : ℝ) < (I.lower : ℝ) := by linarith
  have hq : (1 / 2 : ℚ) < I.lower :=
    (Rat.cast_lt (K := ℝ)).mp (by simpa using hr)
  exact decide_eq_true hq

theorem accepts_eq_false_of_no (I : RationalInterval) {p : ℝ}
    (hI : I.Encloses p) (hwidth : I.width ≤ (1 / 16 : ℝ))
    (hno : p ≤ (1 / 3 : ℝ)) : I.accepts = false := by
  have hmargin := I.upper_margin_of_no hI hwidth hno
  have hr : (I.lower : ℝ) ≤ (1 / 2 : ℝ) := by
    linarith [I.lower_le_upper hI]
  have hq : I.lower ≤ (1 / 2 : ℚ) :=
    (Rat.cast_le (K := ℝ)).mp (by simpa using hr)
  exact decide_eq_false (not_lt.mpr hq)

/-- Exact threshold classification of promised real probabilities.  This proves
the readout implication, not an algorithm for producing the input interval. -/
theorem accepts_iff_of_promise (I : RationalInterval) {p : ℝ}
    (hI : I.Encloses p) (hwidth : I.width ≤ (1 / 16 : ℝ))
    (hpromise : p ≤ (1 / 3 : ℝ) ∨ (2 / 3 : ℝ) ≤ p) :
    I.accepts = true ↔ (2 / 3 : ℝ) ≤ p := by
  constructor
  · intro haccept
    rcases hpromise with hno | hyes
    · have hreject := I.accepts_eq_false_of_no hI hwidth hno
      simp [hreject] at haccept
    · exact hyes
  · intro hyes
    exact I.accepts_eq_true_of_yes hI hwidth hyes

/-- The complete numerical implication in the original scalar normalization. -/
theorem normalized_accepts_iff_of_promise (I : RationalInterval) (h : ℕ) {s : ℝ}
    (hI : I.Encloses s) (hwidth : I.width ≤ heightScale h / 16)
    (hpromise : s / heightScale h ≤ (1 / 3 : ℝ) ∨
      (2 / 3 : ℝ) ≤ s / heightScale h) :
    (I.normalize h).accepts = true ↔ (2 / 3 : ℝ) ≤ s / heightScale h := by
  exact (I.normalize h).accepts_iff_of_promise
    (I.normalize_encloses h hI) (I.normalize_width_le h hwidth) hpromise

end RationalInterval

end GRWTSK.SynchronizedSignedTransfer.Acceptance
