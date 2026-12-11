/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence
import GRWTSK.QuantumTheory.QuantumComputation.ThresholdDeciders

/-! Real acceptance estimates, finite-precision words and actual bit machines. -/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.UniformDecisionClasses

open ThresholdEvidence (AboveHalf WithinError SafeRadius)
open MachineIntervalContract (Bits BitMachine RunsInTime)

/-- Both errors are bounded in units of 1/scale. This predicate also makes
sense when p is irrational. -/
def Calibrated (p : ℝ) (reading scale radius : Nat) : Prop :=
  (scale : ℝ) * p ≤ (reading : ℝ) + radius ∧
    (reading : ℝ) ≤ (scale : ℝ) * p + radius

/-- On an integer grid the measurement predicate is exactly the core relation. -/
theorem calibrated_grid {truth reading scale radius : Nat} (positive : 0 < scale) :
    Calibrated ((truth : ℝ) / scale) reading scale radius ↔ WithinError truth reading radius := by
  have hd : (scale : ℝ) ≠ 0 := by exact_mod_cast Nat.ne_of_gt positive
  have cancel : (scale : ℝ) * ((truth : ℝ) / scale) = truth := by field_simp
  unfold Calibrated WithinError
  rw [cancel]
  norm_cast

/-- On either side of the total gap, every sufficiently precise reading
returns the correct strict-half decision. -/
theorem calibrated_threshold {p : ℝ} {reading scale radius : Nat}
    (gap : 2 / 3 ≤ p ∨ p ≤ 1 / 3)
    (close : Calibrated p reading scale radius) (safe : SafeRadius scale radius) :
    AboveHalf reading scale ↔ 1 / 2 < p := by
  have safeNat : 6 * radius < scale := safe
  have precise : (6 : ℝ) * radius < scale := by exact_mod_cast safeNat
  have nonneg : 0 ≤ (scale : ℝ) := Nat.cast_nonneg _
  unfold AboveHalf
  rcases close with ⟨upper, lower⟩
  rcases gap with high | low
  · have weighted := mul_le_mul_of_nonneg_left high nonneg
    have above : (scale : ℝ) < 2 * reading := by linarith
    exact ⟨fun _ => by linarith, fun _ => by exact_mod_cast above⟩
  · have weighted := mul_le_mul_of_nonneg_left low nonneg
    have below : 2 * (reading : ℝ) ≤ scale := by linarith
    have belowNat : 2 * reading ≤ scale := by exact_mod_cast below
    constructor
    · intro above
      exact (Nat.not_lt_of_ge belowNat above).elim
    · intro above
      linarith

/-- Every probability admits such a word, including p = 1. At the right
endpoint the word 15 represents 15/16 and incurs exactly one count of error. -/
theorem four_bit_estimate_exists (p : ℝ) (hp : 0 ≤ p) (hp' : p ≤ 1) :
    ∃ word : Fin 16, Calibrated p word.val 16 1 := by
  let t := ⌊16 * p⌋₊
  have floor_le : (t : ℝ) ≤ 16 * p := Nat.floor_le (by positivity)
  have next : 16 * p < (t : ℝ) + 1 := Nat.lt_floor_add_one _
  by_cases ht : t < 16
  · refine ⟨⟨t, ht⟩, ?_⟩
    norm_num [Calibrated]
    constructor <;> linarith
  · have hlarge : 16 ≤ t := by omega
    have hlargeR : (16 : ℝ) ≤ t := by exact_mod_cast hlarge
    refine ⟨⟨15, by decide⟩, ?_⟩
    norm_num [Calibrated]
    constructor <;> linarith

/-- In a four-bit unsigned word, bit three is one exactly on 8 through 15. -/
theorem four_bit_high (word : Fin 16) : word.val.testBit 3 = true ↔ 8 ≤ word.val := by
  decide +revert

/-- At accuracy one count on a scale of sixteen, no promised reading can be
the ambiguous word eight. The most significant bit alone decides. -/
theorem four_bit_threshold {p : ℝ} (word : Fin 16) (gap : 2 / 3 ≤ p ∨ p ≤ 1 / 3)
    (close : Calibrated p word.val 16 1) :
    word.val.testBit 3 = true ↔ 1 / 2 < p := by
  rw [four_bit_high]
  rcases close with ⟨upper, lower⟩
  norm_num at upper lower
  rcases gap with high | low
  · have large : (9 : ℝ) < word.val := by linarith
    have hN : 9 < word.val := by exact_mod_cast large
    constructor <;> intro
    · linarith
    · omega
  · have small : (word.val : ℝ) < 7 := by linarith
    have hN : word.val < 7 := by exact_mod_cast small
    constructor <;> intro
    · omega
    · linarith

/-- Each of four fixed output bits has a fixed polynomial-time finite machine
on the original input. All four bits refer to the same estimate. -/
def EstimateBitsInP (estimate : Bits → Fin 16) : Prop :=
  ∀ i : Fin 4, ∃ M : BitMachine, ∃ a k : Nat, ∀ x : Bits,
    RunsInTime M x [(estimate x).val.testBit i.val] (a * (x.length + 2) ^ k)

theorem threshold_in_P_of_estimate (F : Nat → Program) (gap : TotalGap F)
    (estimate : Bits → Fin 16) (computes : EstimateBitsInP estimate)
    (accurate : ∀ x, Calibrated (acceptance (F x.length) x) (estimate x).val 16 1) :
    ThresholdLanguage F ∈ P := by
  obtain ⟨machine, a, k, runs⟩ := computes (3 : Fin 4)
  refine ⟨machine, a, k, ?_⟩
  intro x
  exact ⟨(estimate x).val.testBit 3, runs x, four_bit_threshold _ (gap x) (accurate x)⟩

/-- A sufficient supply obligation, quantified over all uniform gapped
families. No efficient estimation algorithm is supplied. -/
theorem thresholdDeciders_of_estimators
    (supply : ∀ F : Nat → Program, Uniform F → TotalGap F →
      ∃ estimate : Bits → Fin 16, EstimateBitsInP estimate ∧
        ∀ x, Calibrated (acceptance (F x.length) x) (estimate x).val 16 1) :
    ThresholdDeciders := by
  intro F uniform gap
  obtain ⟨estimate, computes, accurate⟩ := supply F uniform gap
  exact threshold_in_P_of_estimate F gap estimate computes accurate

end GRWTSK.QuantumComputation.UniformDecisionClasses
