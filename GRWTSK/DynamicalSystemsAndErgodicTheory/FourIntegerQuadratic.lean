/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya
import GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack
import GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticEscape
import GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticArithmetic
import GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticElementaryParameters
import GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticBoundedParameters
import Mathlib.Analysis.Calculus.Deriv.Polynomial

/-!
# Four whole numbers: exact quadratic dynamics inside distinct Kakeya regions

The affine change of coordinates is proved for every seed and every iterate.
For the critical seed, boundedness is equivalent to remaining in the associated
ellipse. The ellipse's geometric encoding and the arithmetic orbit theorem are
joined by this explicit identity, not by a topological analogy.

See `FourIntegerQuadratic.md` for source correspondence and verification scope.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadratic

open GRWTSK.ConvexAndDiscreteGeometry

abbrev Label := FourIntegerKakeya.Label

def linearCoefficient (q : Label) : ℂ := (q.a : ℂ) + (q.b : ℂ) * Complex.I

def polynomial (q : Label) (z : ℂ) : ℂ :=
  FourIntegerQuadraticArithmetic.quadratic q.a q.b q.c q.d z

def parameter (q : Label) : ℂ :=
  FourIntegerQuadraticArithmetic.parameter q.a q.b q.c q.d

def criticalPoint (q : Label) : ℂ := -linearCoefficient q / 2

/-- The named critical point is the actual unique zero of the complex derivative. -/
theorem derivative (q : Label) (z : ℂ) :
    deriv (polynomial q) z = 2 * z + linearCoefficient q := by
  have h := (((hasDerivAt_id z).pow 2).add
    ((hasDerivAt_id z).const_mul (linearCoefficient q))).add_const
      ((q.c : ℂ) + (q.d : ℂ) * Complex.I)
  have heq : HasDerivAt (polynomial q) (2 * z + linearCoefficient q) z := by
    convert h using 1
    · funext x
      simp [polynomial, FourIntegerQuadraticArithmetic.quadratic, linearCoefficient]
    · simp
  exact heq.deriv

theorem derivative_zero_iff (q : Label) (z : ℂ) :
    deriv (polynomial q) z = 0 ↔ z = criticalPoint q := by
  rw [derivative]
  constructor
  · intro h
    unfold criticalPoint
    apply (eq_div_iff (by norm_num : (2 : ℂ) ≠ 0)).mpr
    linear_combination h
  · intro h
    rw [h]
    unfold criticalPoint
    ring

def originalOrbit (q : Label) (z : ℂ) : ℕ → ℂ
  | 0 => z
  | n + 1 => polynomial q (originalOrbit q z n)

def BoundedOriginal (q : Label) (z : ℂ) : Prop :=
  ∃ R : ℝ, ∀ n : ℕ, ‖originalOrbit q z n‖ ≤ R

def CriticalBounded (q : Label) : Prop := BoundedOriginal q (criticalPoint q)

/-- Translation into the ellipse coordinates. -/
def place (q : Label) (z : ℂ) : ℂ :=
  FourIntegerKakeya.center q + (z + linearCoefficient q / 2)

theorem translation_conjugacy (q : Label) (z : ℂ) :
    polynomial q z + linearCoefficient q / 2 =
      (z + linearCoefficient q / 2) ^ 2 + parameter q := by
  simpa [polynomial, linearCoefficient, parameter] using
    FourIntegerQuadraticArithmetic.translation_conjugacy
      (q.a : ℤ) (q.b : ℤ) (q.c : ℤ) (q.d : ℤ) z

/-- Exact correspondence of the entire orbit, for every starting point. -/
theorem orbit_conjugacy (q : Label) (z : ℂ) (n : ℕ) :
    originalOrbit q z n + linearCoefficient q / 2 =
      QuadraticEscape.orbit (parameter q) (z + linearCoefficient q / 2) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [originalOrbit, translation_conjugacy, ih, QuadraticEscape.orbit]

theorem criticalPoint_translates_to_zero (q : Label) :
    criticalPoint q + linearCoefficient q / 2 = 0 := by
  unfold criticalPoint
  ring

theorem critical_orbit_conjugacy (q : Label) (n : ℕ) :
    originalOrbit q (criticalPoint q) n + linearCoefficient q / 2 =
      QuadraticEscape.orbit (parameter q) 0 n := by
  rw [orbit_conjugacy, criticalPoint_translates_to_zero]

theorem bounded_original_iff (q : Label) (z : ℂ) :
    BoundedOriginal q z ↔
      QuadraticEscape.Bounded (parameter q) (z + linearCoefficient q / 2) := by
  have h := QuadraticEscape.bounded_sequence_translate_iff
    (originalOrbit q z) (linearCoefficient q / 2)
  simp only [orbit_conjugacy] at h
  exact h.symm

theorem critical_bounded_iff (q : Label) :
    CriticalBounded q ↔ QuadraticEscape.Bounded (parameter q) 0 := by
  unfold CriticalBounded
  rw [bounded_original_iff, criticalPoint_translates_to_zero]

theorem critical_bounded_iff_mandelbrot (q : Label) :
    CriticalBounded q ↔ parameter q ∈ QuadraticEscape.mandelbrot :=
  critical_bounded_iff q

/-- The Kakeya region is an exact enclosure test for this critical orbit. -/
theorem critical_bounded_iff_in_region (q : Label) :
    CriticalBounded q ↔ ∀ n : ℕ,
      place q (originalOrbit q (criticalPoint q) n) ∈ FourIntegerKakeya.region q := by
  rw [critical_bounded_iff]
  have houter : ∃ R : ℝ, ∀ v ∈ FourIntegerKakeya.region q,
      ‖v - FourIntegerKakeya.center q‖ ≤ R := by
    refine ⟨5 / 2, fun v hv => ?_⟩
    have h := FourIntegerKakeya.subset_outer_disk q hv
    simpa only [Metric.mem_closedBall, dist_eq_norm] using h
  have h := QuadraticEscape.critical_bounded_iff_in_enclosure
    (parameter q) (FourIntegerKakeya.center q) (FourIntegerKakeya.region q)
    (FourIntegerKakeya.inner_disk_subset q) houter
  simpa only [place, critical_orbit_conjugacy] using h

theorem complexOrbit_eq_orbit (κ : ℂ) (n : ℕ) :
    FourIntegerQuadraticArithmetic.complexOrbit κ n = QuadraticEscape.orbit κ 0 n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [FourIntegerQuadraticArithmetic.complexOrbit, QuadraticEscape.orbit, ih]

/-- The bounded critical orbit must be one of the twelve exact lattice parameters. -/
theorem critical_bounded_implies_candidate (q : Label) (h : CriticalBounded q) :
    FourIntegerQuadraticArithmetic.candidate
      (FourIntegerQuadraticArithmetic.realNumerator q.a q.b q.c)
      (FourIntegerQuadraticArithmetic.imagNumerator q.a q.b q.d) := by
  apply FourIntegerQuadraticArithmetic.bounded_complexOrbit_implies_candidate
  intro n
  rw [complexOrbit_eq_orbit]
  exact (QuadraticEscape.critical_bounded_iff (parameter q)).mp
    ((critical_bounded_iff q).mp h) n

/-- All twelve candidates are bounded, including the two boundary cases
supplied by the fourth-iterate invariant triangle. -/
theorem candidate_implies_critical_bounded (q : Label)
    (h : FourIntegerQuadraticArithmetic.candidate
      (FourIntegerQuadraticArithmetic.realNumerator q.a q.b q.c)
      (FourIntegerQuadraticArithmetic.imagNumerator q.a q.b q.d)) :
    CriticalBounded q := by
  rw [critical_bounded_iff]
  let A := FourIntegerQuadraticArithmetic.realNumerator q.a q.b q.c
  let E := FourIntegerQuadraticArithmetic.imagNumerator q.a q.b q.d
  have hp : parameter q = (A : ℂ) / 4 + ((E : ℂ) / 2) * Complex.I :=
    FourIntegerQuadraticArithmetic.parameter_coordinates _ _ _ _
  by_cases hparabolic : A = 1 ∧ (E = -1 ∨ E = 1)
  · obtain ⟨hA, hE⟩ := hparabolic
    rcases hE with hE | hE
    · have hκ : parameter q = (1 / 4 : ℂ) - Complex.I / 2 := by
        rw [hp, hA, hE]
        push_cast
        ring
      refine ⟨43, fun n => ?_⟩
      rw [← complexOrbit_eq_orbit, hκ]
      exact QuadraticBoundedParameters.lower_boundary_bounded n
    · have hκ : parameter q = (1 / 4 : ℂ) + Complex.I / 2 := by
        rw [hp, hA, hE]
        push_cast
        ring
      refine ⟨43, fun n => ?_⟩
      rw [← complexOrbit_eq_orbit, hκ]
      exact QuadraticBoundedParameters.upper_boundary_bounded n
  · refine ⟨2, fun n => ?_⟩
    rw [← complexOrbit_eq_orbit, hp]
    exact QuadraticElementaryParameters.elementary_candidate_bounded A E h hparabolic n

/-- Complete classification, with no unresolved infinite-orbit hypothesis. -/
theorem critical_bounded_iff_candidate (q : Label) :
    CriticalBounded q ↔ FourIntegerQuadraticArithmetic.candidate
      (FourIntegerQuadraticArithmetic.realNumerator q.a q.b q.c)
      (FourIntegerQuadraticArithmetic.imagNumerator q.a q.b q.d) :=
  ⟨critical_bounded_implies_candidate q, candidate_implies_critical_bounded q⟩

/-- A finite exact test is sufficient for this integer-coefficient family.
The sufficiency uses the entire bounded-case proof, not finite extrapolation. -/
theorem critical_bounded_iff_six_steps (q : Label) :
    CriticalBounded q ↔ ∀ n ≤ 6, ‖QuadraticEscape.orbit (parameter q) 0 n‖ ≤ 2 := by
  constructor
  · intro h n _
    exact (QuadraticEscape.critical_bounded_iff (parameter q)).mp
      ((critical_bounded_iff q).mp h) n
  · intro h
    apply candidate_implies_critical_bounded
    apply (FourIntegerQuadraticArithmetic.coefficients_six_step_test_iff
      (q.a : ℤ) (q.b : ℤ) (q.c : ℤ) (q.d : ℤ)).mp
    intro n hn
    rw [complexOrbit_eq_orbit, Complex.normSq_eq_norm_sq]
    change ‖QuadraticEscape.orbit (parameter q) 0 n‖ ^ 2 ≤ 4
    have ht := h n hn
    nlinarith [norm_nonneg (QuadraticEscape.orbit (parameter q) 0 n)]

/-- The finite rational-coordinate test, directly executable with exact fractions. -/
theorem critical_bounded_iff_rational_six_steps (q : Label) :
    CriticalBounded q ↔ ∀ n ≤ 6,
      FourIntegerQuadraticArithmetic.squareNorm
        (FourIntegerQuadraticArithmetic.rationalOrbit
          (FourIntegerQuadraticArithmetic.realNumerator q.a q.b q.c)
          (FourIntegerQuadraticArithmetic.imagNumerator q.a q.b q.d) n) ≤ 4 := by
  rw [critical_bounded_iff_candidate]
  exact (FourIntegerQuadraticArithmetic.six_step_test_iff_candidate _ _
    (FourIntegerQuadraticArithmetic.coefficients_admissible _ _ _ _)).symm

/-- An exact orbit test at the original starting point zero. This uses its own
translated seed, not the critical seed. -/
theorem zero_bounded_iff_no_escape (q : Label) :
    BoundedOriginal q 0 ↔ ∀ n : ℕ,
      ‖QuadraticEscape.orbit (parameter q) (linearCoefficient q / 2) n‖ ≤
        max 2 ‖parameter q‖ := by
  rw [bounded_original_iff, zero_add, QuadraticEscape.bounded_iff_no_escape]

end GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadratic
