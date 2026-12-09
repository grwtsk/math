/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.CircuitSource
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-!
# Exact scalar interval contracts and promised decision separation

The contract uses the original source Hadamard count, exact rational endpoints,
universal verifier soundness, successful production and one fixed polynomial.
The cost fields are DECLARED costs: relating them to an actual classical bit
machine is a separate obligation. No existence of a universal supplier, no
Weil-to-circuit compiler, and no theorem P=BQP is asserted here.

Contribution: OpenAI ChatGPT assisted mathematical derivation and formalization.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.ScalarInterval

open CircuitSource

structure RationalInterval where
  lower : ℚ
  upper : ℚ
  deriving DecidableEq, Repr

def Contains (I : RationalInterval) (x : ℝ) : Prop :=
  (I.lower : ℝ) ≤ x ∧ x ≤ (I.upper : ℝ)

def WidthAtMost (I : RationalInterval) (width : ℝ) : Prop :=
  (I.upper : ℝ) - (I.lower : ℝ) ≤ width

def normalize (h : ℕ) (I : RationalInterval) : RationalInterval where
  lower := I.lower / (2 : ℚ) ^ h
  upper := I.upper / (2 : ℚ) ^ h

theorem normalize_contains (h : ℕ) (I : RationalInterval) (S : ℝ)
    (hc : Contains I S) : Contains (normalize h I) (S / (2 : ℝ) ^ h) := by
  have hp : 0 < (2 : ℝ) ^ h := pow_pos (by norm_num) _
  constructor
  · simpa [normalize] using div_le_div_of_nonneg_right hc.1 hp.le
  · simpa [normalize] using div_le_div_of_nonneg_right hc.2 hp.le

theorem normalize_width (h : ℕ) (I : RationalInterval) (width : ℝ)
    (hw : WidthAtMost I ((2 : ℝ) ^ h * width)) :
    WidthAtMost (normalize h I) width := by
  have hp : 0 < (2 : ℝ) ^ h := pow_pos (by norm_num) _
  unfold WidthAtMost normalize at *
  push_cast
  rw [← sub_div]
  apply (div_le_iff₀ hp).mpr
  simpa [mul_comm] using hw

/-- Division by the original denominator preserves the fixed 1/16 width. -/
theorem source_normalize (C : Circuit) (I : RationalInterval)
    (hc : Contains I (sourceScalar C))
    (hw : WidthAtMost I ((2 : ℝ) ^ hadamards C.gates / 16)) :
    Contains (normalize (hadamards C.gates) I) (sourceProbability C) ∧
    WidthAtMost (normalize (hadamards C.gates) I) (1 / 16) := by
  refine ⟨normalize_contains _ _ _ hc, ?_⟩
  apply normalize_width
  simpa [div_eq_mul_inv] using hw

theorem yes_lower (I : RationalInterval) (p : ℝ) (hc : Contains I p)
    (hw : WidthAtMost I (1 / 16)) (hyes : 2 / 3 ≤ p) :
    (29 / 48 : ℝ) ≤ I.lower := by
  unfold Contains WidthAtMost at *
  linarith

theorem no_upper (I : RationalInterval) (p : ℝ) (hc : Contains I p)
    (hw : WidthAtMost I (1 / 16)) (hno : p ≤ 1 / 3) :
    (I.upper : ℝ) ≤ 19 / 48 := by
  unfold Contains WidthAtMost at *
  linarith

/-- Executable rational comparison; no real-number oracle is used. -/
def decideInterval (I : RationalInterval) : Bool := decide ((1 / 2 : ℚ) < I.lower)

theorem decideInterval_yes (I : RationalInterval) (p : ℝ) (hc : Contains I p)
    (hw : WidthAtMost I (1 / 16)) (hyes : 2 / 3 ≤ p) :
    decideInterval I = true := by
  have hl := yes_lower I p hc hw hyes
  have h : (1 / 2 : ℝ) < I.lower := by linarith
  simp only [decideInterval, decide_eq_true_eq]
  apply (Rat.cast_lt (K := ℝ)).mp
  simpa using h

theorem decideInterval_no (I : RationalInterval) (p : ℝ) (hc : Contains I p)
    (hw : WidthAtMost I (1 / 16)) (hno : p ≤ 1 / 3) :
    decideInterval I = false := by
  have hu := no_upper I p hc hw hno
  have hl : (I.lower : ℝ) ≤ I.upper := hc.1.trans hc.2
  have h : (I.lower : ℝ) ≤ 1 / 2 := by linarith
  simp only [decideInterval, decide_eq_false_iff_not, not_lt]
  apply (Rat.cast_le (K := ℝ)).mp
  simpa using h

/-- Pure mathematical interface. Executability and actual bit-cost refinement
must be established for an implementation of these fields. -/
structure ScalarProcedure (Certificate : Type*) where
  produce : Circuit → RationalInterval × Certificate
  verify : Circuit → RationalInterval → Certificate → Bool
  constructionCost : Circuit → ℕ
  verificationCost : Circuit → RationalInterval → Certificate → ℕ
  certificateLength : Certificate → ℕ

def VerifierSoundness {Certificate : Type*} (A : ScalarProcedure Certificate) : Prop :=
  ∀ C I certificate, A.verify C I certificate = true →
    Contains I (sourceScalar C) ∧
    WidthAtMost I ((2 : ℝ) ^ hadamards C.gates / 16)

def SuccessfulProduction {Certificate : Type*} (A : ScalarProcedure Certificate) : Prop :=
  ∀ C, A.verify C (A.produce C).1 (A.produce C).2 = true

def totalDeclaredCost {Certificate : Type*} (A : ScalarProcedure Certificate)
    (C : Circuit) : ℕ :=
  A.constructionCost C + A.verificationCost C (A.produce C).1 (A.produce C).2 +
    A.certificateLength (A.produce C).2

/-- N must be the complete source bit length at a faithful source interface. -/
def FixedPolynomialCost {Certificate : Type*} (N : Circuit → ℕ)
    (A : ScalarProcedure Certificate) : Prop :=
  ∃ K a : ℕ, ∀ C, totalDeclaredCost A C ≤ a * (N C + 2) ^ K

/-- The sufficient all-source interval target, not a definition of P=BQP. -/
def UniversalIntervalContract {Certificate : Type*} (N : Circuit → ℕ)
    (A : ScalarProcedure Certificate) : Prop :=
  VerifierSoundness A ∧ SuccessfulProduction A ∧ FixedPolynomialCost N A

theorem certified_probability_interval {Certificate : Type*}
    (A : ScalarProcedure Certificate) (hs : VerifierSoundness A)
    (hp : SuccessfulProduction A) (C : Circuit) :
    Contains (normalize (hadamards C.gates) (A.produce C).1) (sourceProbability C) ∧
    WidthAtMost (normalize (hadamards C.gates) (A.produce C).1) (1 / 16) := by
  obtain ⟨hcontains, hwidth⟩ := hs C _ _ (hp C)
  exact source_normalize C _ hcontains hwidth

def sourceDecision {Certificate : Type*} (A : ScalarProcedure Certificate)
    (C : Circuit) : Bool := decideInterval (normalize (hadamards C.gates) (A.produce C).1)

/-- Correctness on an explicitly promised circuit family. No complexity-class
definitions or circuit-generation theorem are silently assumed. -/
theorem promised_language_decision {Certificate Input : Type*}
    (A : ScalarProcedure Certificate) (hs : VerifierSoundness A)
    (hp : SuccessfulProduction A) (generate : Input → Circuit) (language : Input → Prop)
    (hyes : ∀ x, language x → 2 / 3 ≤ sourceProbability (generate x))
    (hno : ∀ x, ¬ language x → sourceProbability (generate x) ≤ 1 / 3)
    (x : Input) : sourceDecision A (generate x) = true ↔ language x := by
  obtain ⟨hc, hw⟩ := certified_probability_interval A hs hp (generate x)
  constructor
  · intro hd
    by_contra hn
    have hf := decideInterval_no _ _ hc hw (hno x hn)
    simp only [sourceDecision, hf, Bool.false_eq_true] at hd
  · intro hx
    exact decideInterval_yes _ _ hc hw (hyes x hx)

/-- Explicit polynomial composition including uniform generation. Each cost is
an input quantity; the theorem does not certify an implementation's counting. -/
theorem generated_cost_bound (N K a g generateExponent generateConstant length
    generatedCost generationCost : ℕ)
    (hsize : N + 2 ≤ (length + 2) ^ g)
    (hsource : generatedCost ≤ a * (N + 2) ^ K)
    (hgenerate : generationCost ≤ generateConstant * (length + 2) ^ generateExponent) :
    generationCost + generatedCost ≤
      (generateConstant + a) * (length + 2) ^ max generateExponent (g * K) := by
  have hb : 1 ≤ length + 2 := by omega
  have hpow := Nat.pow_le_pow_left hsize K
  rw [← pow_mul] at hpow
  have hsrc : generatedCost ≤ a * (length + 2) ^ (g * K) :=
    hsource.trans (Nat.mul_le_mul_left a hpow)
  have hg := Nat.pow_le_pow_right hb (Nat.le_max_left generateExponent (g * K))
  have hs := Nat.pow_le_pow_right hb (Nat.le_max_right generateExponent (g * K))
  have h1 := hgenerate.trans (Nat.mul_le_mul_left generateConstant hg)
  have h2 := hsrc.trans (Nat.mul_le_mul_left a hs)
  calc
    generationCost + generatedCost ≤ _ := Nat.add_le_add h1 h2
    _ = _ := by ring

end GRWTSK.QuantumComputation.ScalarInterval
