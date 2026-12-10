/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadratic
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt

/-!
# A quadratic parameter fiber with opposite shifted Möbius signs

The two natural labels `(3,0,1,0)` and `(13,0,36,0)` have the same
centered quadratic parameter `1/4` and the same entire centered critical
orbit. Their actual arithmetic targets `Λ(a) μ(a+2)` have opposite signs.
Thus an estimator using only that parameter, or any function of it, has a
strictly positive worst-case error. This is an information-loss statement,
not a claim about the average cancellation of the arithmetic sequence.

The full Kakeya regions remain distinct by the previously proved injection.
See the adjacent provenance record for the proof and source correspondence.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.QuadraticShiftedMobiusFiber

open GRWTSK.DynamicalSystemsAndErgodicTheory
open GRWTSK.ConvexAndDiscreteGeometry
open ArithmeticFunction

abbrev Label := FourIntegerQuadratic.Label

def negativeLabel : Label := ⟨3, 0, 1, 0⟩

def positiveLabel : Label := ⟨13, 0, 36, 0⟩

/-- The actual arithmetic readout of the first coefficient, with shift two. -/
def shiftedValue (q : Label) : ℝ :=
  vonMangoldt q.a * (moebius (q.a + 2) : ℝ)

theorem negative_parameter :
    FourIntegerQuadratic.parameter negativeLabel = (1 / 4 : ℂ) := by
  norm_num [FourIntegerQuadratic.parameter, negativeLabel,
    FourIntegerQuadraticArithmetic.parameter]

theorem positive_parameter :
    FourIntegerQuadratic.parameter positiveLabel = (1 / 4 : ℂ) := by
  norm_num [FourIntegerQuadratic.parameter, positiveLabel,
    FourIntegerQuadraticArithmetic.parameter]

theorem same_parameter :
    FourIntegerQuadratic.parameter negativeLabel =
      FourIntegerQuadratic.parameter positiveLabel := by
  rw [negative_parameter, positive_parameter]

theorem same_centered_critical_orbit (n : ℕ) :
    QuadraticEscape.orbit (FourIntegerQuadratic.parameter negativeLabel) 0 n =
      QuadraticEscape.orbit (FourIntegerQuadratic.parameter positiveLabel) 0 n := by
  rw [same_parameter]

theorem same_critical_orbit_function :
    QuadraticEscape.orbit (FourIntegerQuadratic.parameter negativeLabel) 0 =
      QuadraticEscape.orbit (FourIntegerQuadratic.parameter positiveLabel) 0 := by
  funext n
  exact same_centered_critical_orbit n

theorem negative_value : shiftedValue negativeLabel = -Real.log 3 := by
  have hp3 : Nat.Prime 3 := by norm_num
  have hp5 : Nat.Prime 5 := by norm_num
  simp only [shiftedValue, negativeLabel]
  norm_num [vonMangoldt_apply_prime hp3, moebius_apply_prime hp5]

theorem positive_value : shiftedValue positiveLabel = Real.log 13 := by
  have hp3 : Nat.Prime 3 := by norm_num
  have hp5 : Nat.Prime 5 := by norm_num
  have hp13 : Nat.Prime 13 := by norm_num
  have hμ : moebius 15 = 1 := by
    have h := isMultiplicative_moebius.2 (by norm_num : Nat.Coprime 3 5)
    norm_num [moebius_apply_prime hp3, moebius_apply_prime hp5] at h
    exact h
  simp only [shiftedValue, positiveLabel]
  norm_num [vonMangoldt_apply_prime hp13, hμ]

theorem opposite_signs :
    shiftedValue negativeLabel < 0 ∧ 0 < shiftedValue positiveLabel := by
  rw [negative_value, positive_value]
  constructor <;> have h := Real.log_pos (by norm_num : (1 : ℝ) < 3)
  · linarith
  · exact Real.log_pos (by norm_num : (1 : ℝ) < 13)

/-- The sign collision persists in the admissible odd progression. -/
theorem same_arithmetic_progression :
    negativeLabel.a % 2 = 1 ∧ positiveLabel.a % 2 = 1 := by
  norm_num [negativeLabel, positiveLabel]

theorem both_critical_bounded :
    FourIntegerQuadratic.CriticalBounded negativeLabel ∧
      FourIntegerQuadratic.CriticalBounded positiveLabel := by
  constructor
  all_goals
    apply FourIntegerQuadratic.candidate_implies_critical_bounded
    norm_num [negativeLabel, positiveLabel,
      FourIntegerQuadraticArithmetic.realNumerator,
      FourIntegerQuadraticArithmetic.imagNumerator,
      FourIntegerQuadraticArithmetic.candidate]

theorem arithmetic_gap :
    |shiftedValue negativeLabel - shiftedValue positiveLabel| =
      Real.log 3 + Real.log 13 := by
  rw [negative_value, positive_value]
  have h3 := Real.log_pos (by norm_num : (1 : ℝ) < 3)
  have h13 := Real.log_pos (by norm_num : (1 : ℝ) < 13)
  rw [abs_of_neg (by linarith)]
  ring

/-- The normalized parameter loses an arithmetic distinction retained by
the original labels. The bound is sharp for this two-point observation. -/
theorem parameter_estimator_error (estimate : ℂ → ℝ) :
    (Real.log 3 + Real.log 13) / 2 ≤
      max
        |estimate (FourIntegerQuadratic.parameter negativeLabel) -
          shiftedValue negativeLabel|
        |estimate (FourIntegerQuadratic.parameter positiveLabel) -
          shiftedValue positiveLabel| := by
  have h := abs_sub_le (shiftedValue negativeLabel)
    (estimate (FourIntegerQuadratic.parameter negativeLabel))
    (shiftedValue positiveLabel)
  rw [arithmetic_gap, abs_sub_comm (shiftedValue negativeLabel),
    same_parameter] at h
  rw [same_parameter]
  have hleft := le_max_left
    |estimate (FourIntegerQuadratic.parameter positiveLabel) - shiftedValue negativeLabel|
    |estimate (FourIntegerQuadratic.parameter positiveLabel) - shiftedValue positiveLabel|
  have hright := le_max_right
    |estimate (FourIntegerQuadratic.parameter positiveLabel) - shiftedValue negativeLabel|
    |estimate (FourIntegerQuadratic.parameter positiveLabel) - shiftedValue positiveLabel|
  linarith

/-- Further processing of the normalized parameter cannot restore the
discarded arithmetic distinction. No continuity assumption is required. -/
theorem processed_parameter_estimator_error {Y : Type*}
    (process : ℂ → Y) (estimate : Y → ℝ) :
    (Real.log 3 + Real.log 13) / 2 ≤
      max
        |estimate (process (FourIntegerQuadratic.parameter negativeLabel)) -
          shiftedValue negativeLabel|
        |estimate (process (FourIntegerQuadratic.parameter positiveLabel)) -
          shiftedValue positiveLabel| :=
  parameter_estimator_error (estimate ∘ process)

theorem no_exact_parameter_decoder :
    ¬ ∃ estimate : ℂ → ℝ, ∀ q : Label,
      estimate (FourIntegerQuadratic.parameter q) = shiftedValue q := by
  rintro ⟨estimate, h⟩
  have hs := congrArg estimate same_parameter
  rw [h negativeLabel, h positiveLabel] at hs
  have ho := opposite_signs
  linarith

/-- Even the entire centered critical orbit, not merely finitely many
iterates or its boundedness flag, fails to determine this arithmetic target. -/
theorem no_exact_centered_orbit_decoder :
    ¬ ∃ estimate : (ℕ → ℂ) → ℝ, ∀ q : Label,
      estimate (QuadraticEscape.orbit (FourIntegerQuadratic.parameter q) 0) =
        shiftedValue q := by
  rintro ⟨estimate, h⟩
  have hs := congrArg estimate same_critical_orbit_function
  rw [h negativeLabel, h positiveLabel] at hs
  have ho := opposite_signs
  linarith

/-- The midpoint estimator attains the lower bound on these two labels. -/
theorem midpoint_estimator_attains_bound :
    let mid := (Real.log 13 - Real.log 3) / 2
    max |mid - shiftedValue negativeLabel| |mid - shiftedValue positiveLabel| =
      (Real.log 3 + Real.log 13) / 2 := by
  dsimp only
  rw [negative_value, positive_value]
  have h3 := Real.log_pos (by norm_num : (1 : ℝ) < 3)
  have h13 := Real.log_pos (by norm_num : (1 : ℝ) < 13)
  rw [abs_of_nonneg (by linarith), abs_of_nonpos (by linarith)]
  have hleft : (Real.log 13 - Real.log 3) / 2 - -Real.log 3 =
      (Real.log 3 + Real.log 13) / 2 := by ring
  have hright : -((Real.log 13 - Real.log 3) / 2 - Real.log 13) =
      (Real.log 3 + Real.log 13) / 2 := by ring
  rw [hleft, hright, max_self]

theorem labels_distinct : negativeLabel ≠ positiveLabel := by
  intro h
  have ha := congrArg FourIntegerKakeya.Label.a h
  norm_num [negativeLabel, positiveLabel] at ha

/-- The obstruction concerns parameter compression, not the injective
full ellipse encoding. -/
theorem kakeya_regions_distinct :
    FourIntegerKakeya.region negativeLabel ≠ FourIntegerKakeya.region positiveLabel := by
  exact fun h => labels_distinct (FourIntegerKakeya.region_injective h)

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.QuadraticShiftedMobiusFiber
