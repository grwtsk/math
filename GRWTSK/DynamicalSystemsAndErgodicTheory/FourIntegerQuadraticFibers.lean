/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadratic

/-!
# Exact coefficient fibers and quantitative height bounds

The centered parameter retains two integer invariants, not four independent
coordinates. This module characterizes their natural-coefficient fibers,
proves uniqueness of the last two coefficients after the first two are fixed,
and bounds the first two coefficients in every bounded-critical fiber.

These statements concern coefficient geometry. They do not identify the
coefficients with arithmetic summation indices or prove signed cancellation.
See `FourIntegerQuadraticFibers.md` for the complete argument and consumer.
-/

set_option autoImplicit false

namespace GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticFibers

open FourIntegerQuadraticArithmetic
open GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya

/-- The exact preimage of the centered parameter `A / 4 + I * E / 2`. -/
def InFiber (A E : ℤ) (q : Label) : Prop :=
  realNumerator q.a q.b q.c = A ∧ imagNumerator q.a q.b q.d = E

/-- The undivided numerator that recovers the third coefficient. -/
def thirdNumerator (A : ℤ) (a b : ℕ) : ℤ :=
  A + (a : ℤ) ^ 2 - 2 * a - (b : ℤ) ^ 2

/-- The undivided numerator that recovers the fourth coefficient. -/
def fourthNumerator (E : ℤ) (a b : ℕ) : ℤ :=
  E + (b : ℤ) * ((a : ℤ) - 1)

/-- Exact reconstruction without division or truncated natural subtraction. -/
theorem fiber_iff_reconstruction (A E : ℤ) (q : Label) :
    InFiber A E q ↔
      4 * (q.c : ℤ) = thirdNumerator A q.a q.b ∧
      2 * (q.d : ℤ) = fourthNumerator E q.a q.b := by
  unfold InFiber realNumerator imagNumerator thirdNumerator fourthNumerator
  constructor <;> rintro ⟨hA, hE⟩ <;> constructor <;> nlinarith

/-- Necessary and sufficient integrality and nonnegativity conditions for
the two free natural coordinates to extend to a coefficient label. -/
theorem fiber_exists_iff (A E : ℤ) (a b : ℕ) :
    (∃ c d : ℕ, InFiber A E ⟨a, b, c, d⟩) ↔
      0 ≤ thirdNumerator A a b ∧ 4 ∣ thirdNumerator A a b ∧
      0 ≤ fourthNumerator E a b ∧ 2 ∣ fourthNumerator E a b := by
  constructor
  · rintro ⟨c, d, hf⟩
    obtain ⟨hc, hd⟩ := (fiber_iff_reconstruction A E ⟨a, b, c, d⟩).mp hf
    dsimp only at hc hd
    refine ⟨?_, ⟨(c : ℤ), hc.symm⟩, ?_, ⟨(d : ℤ), hd.symm⟩⟩
    · rw [← hc]
      positivity
    · rw [← hd]
      positivity
  · rintro ⟨hc0, ⟨c, hc⟩, hd0, ⟨d, hd⟩⟩
    have hc' : 0 ≤ c := by nlinarith
    have hd' : 0 ≤ d := by nlinarith
    refine ⟨c.toNat, d.toNat, ?_⟩
    rw [fiber_iff_reconstruction]
    simp only [Int.toNat_of_nonneg hc', Int.toNat_of_nonneg hd']
    exact ⟨hc.symm, hd.symm⟩

/-- Within a fixed parameter fiber the first two coefficients determine all
four coefficients. -/
theorem eq_of_same_first_coordinates {A E : ℤ} {q q' : Label}
    (hq : InFiber A E q) (hq' : InFiber A E q')
    (ha : q.a = q'.a) (hb : q.b = q'.b) : q = q' := by
  obtain ⟨hc, hd⟩ := (fiber_iff_reconstruction A E q).mp hq
  obtain ⟨hc', hd'⟩ := (fiber_iff_reconstruction A E q').mp hq'
  rw [ha, hb] at hc hd
  have hce : (q.c : ℤ) = q'.c := by omega
  have hde : (q.d : ℤ) = q'.d := by omega
  have hcN : q.c = q'.c := by exact_mod_cast hce
  have hdN : q.d = q'.d := by exact_mod_cast hde
  cases q
  cases q'
  simp_all

/-- Centering `a` at one exposes the two exact quadratic identities. -/
theorem centered_equations {A E : ℤ} {q : Label} (hq : InFiber A E q) :
    ((q.a : ℤ) - 1) ^ 2 - (q.b : ℤ) ^ 2 = 4 * (q.c : ℤ) + 1 - A ∧
      ((q.a : ℤ) - 1) * q.b = 2 * (q.d : ℤ) - E := by
  rcases hq with ⟨hA, hE⟩
  unfold realNumerator at hA
  unfold imagNumerator at hE
  constructor <;> nlinarith

/-- Sum of two squares identity for the exact fiber. -/
theorem fiber_radial_identity {A E : ℤ} {q : Label} (hq : InFiber A E q) :
    (((q.a : ℤ) - 1) ^ 2 + (q.b : ℤ) ^ 2) ^ 2 =
      (4 * (q.c : ℤ) + 1 - A) ^ 2 + 4 * (2 * (q.d : ℤ) - E) ^ 2 := by
  obtain ⟨hA, hE⟩ := centered_equations hq
  rw [← hA, ← hE]
  ring

/-- Coupled bounds for the twelve parameters in the published classification. -/
theorem candidate_bounds {A E : ℤ} (h : candidate A E) :
    A ≤ 1 ∧ -2 ≤ E ∧ 1 - A - E ≤ 9 := by
  rcases h with ⟨rfl, hA⟩ | ⟨rfl, hE⟩ | ⟨rfl, hE⟩
  · rcases hA with (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) <;> norm_num
  · rcases hE with (rfl | rfl) <;> norm_num
  · rcases hE with (rfl | rfl) <;> norm_num

/-- Each of the twelve classified ports has a natural-coefficient fiber. -/
theorem candidate_fiber_nonempty {A E : ℤ} (h : candidate A E) :
    ∃ q : Label, InFiber A E q := by
  rcases h with ⟨rfl, hA⟩ | ⟨rfl, hE⟩ | ⟨rfl, hE⟩
  · rcases hA with (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl)
    · exact ⟨⟨4, 0, 0, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨5, 0, 2, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨5, 1, 2, 2⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨4, 0, 1, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨3, 0, 0, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨3, 1, 0, 1⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨0, 0, 0, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨1, 0, 0, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
  · rcases hE with (rfl | rfl)
    · exact ⟨⟨4, 2, 1, 2⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨0, 0, 0, 1⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
  · rcases hE with (rfl | rfl)
    · exact ⟨⟨2, 1, 0, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩
    · exact ⟨⟨0, 1, 0, 0⟩, by norm_num [InFiber, realNumerator, imagNumerator]⟩

/-- In a bounded-critical fiber, both free coordinates have square-root
growth in the height of the last two coordinates. This includes `a = 0`. -/
theorem candidate_squared_height_bounds {A E : ℤ} {q : Label} {H : ℕ}
    (hp : candidate A E) (hq : InFiber A E q) (hc : q.c ≤ H) (hd : q.d ≤ H) :
    ((q.a : ℤ) - 1) ^ 2 ≤ 6 * (H : ℤ) + 9 ∧
      (q.b : ℤ) ^ 2 ≤ 2 * (H : ℤ) + 2 := by
  obtain ⟨hA1, hE2, hAE⟩ := candidate_bounds hp
  obtain ⟨hA, hE⟩ := centered_equations hq
  have hc0 : 0 ≤ (q.c : ℤ) := by positivity
  have hb0 : 0 ≤ (q.b : ℤ) := by positivity
  have hH0 : 0 ≤ (H : ℤ) := by positivity
  have hcH : (q.c : ℤ) ≤ H := by exact_mod_cast hc
  have hdH : (q.d : ℤ) ≤ H := by exact_mod_cast hd
  by_cases ha : q.a = 0
  · simp only [ha, Nat.cast_zero] at hA hE ⊢
    constructor <;> nlinarith
  · have hm0 : 0 ≤ (q.a : ℤ) - 1 := by omega
    have hbm : (q.b : ℤ) ≤ (q.a : ℤ) - 1 := by nlinarith
    have hbb := mul_le_mul_of_nonneg_right hbm hb0
    constructor <;> nlinarith

/-- The height bound consumes the proved orbit classification rather than
assuming that a geometric enclosure implies a coefficient restriction. -/
theorem critical_squared_height_bounds {q : Label} {H : ℕ}
    (hq : FourIntegerQuadratic.CriticalBounded q) (hc : q.c ≤ H) (hd : q.d ≤ H) :
    ((q.a : ℤ) - 1) ^ 2 ≤ 6 * (H : ℤ) + 9 ∧
      (q.b : ℤ) ^ 2 ≤ 2 * (H : ℤ) + 2 := by
  exact candidate_squared_height_bounds
    (FourIntegerQuadratic.critical_bounded_implies_candidate q hq) ⟨rfl, rfl⟩ hc hd

/-- A nontrivial infinite fiber: the centered parameter is exactly zero. -/
theorem zero_parameter_family (s : ℕ) :
    InFiber 0 0 ⟨2 * s + 2, 0, s * (s + 1), 0⟩ := by
  constructor
  · norm_num [realNumerator]
    ring
  · norm_num [imagNumerator]

/-- The preceding family has a bounded critical orbit by the complete
parameter classification. -/
theorem zero_parameter_family_critical_bounded (s : ℕ) :
    FourIntegerQuadratic.CriticalBounded ⟨2 * s + 2, 0, s * (s + 1), 0⟩ := by
  apply FourIntegerQuadratic.candidate_implies_critical_bounded
  obtain ⟨hA, hE⟩ := zero_parameter_family s
  rw [hA, hE]
  norm_num [candidate]

/-- A two-coordinate family in the zero parameter fiber. It supplies the
explicit lower-count construction in the companion. -/
theorem zero_parameter_two_coordinate_family (s t : ℕ) (ht : t ≤ s) :
    InFiber 0 0 ⟨2 * s + 2, 2 * t, s * (s + 1) - t ^ 2, (2 * s + 1) * t⟩ := by
  have hts : t ^ 2 ≤ s * (s + 1) := by nlinarith
  constructor
  · norm_num [realNumerator, Nat.cast_sub hts]
    ring
  · norm_num [imagNumerator]
    ring

end GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticFibers
