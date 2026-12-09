/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic

/-!
# Escape and affine transport for quadratic iteration

The critical orbit of `z ↦ z² + κ` is bounded exactly when every iterate
has norm at most two. Escape is proved by a positive linear lower bound,
not by extrapolating a finite numerical computation.

See `QuadraticEscape.md` for the mathematical argument and evidence scope.
-/

set_option autoImplicit false

namespace GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticEscape

/-- Iteration of the centered monic quadratic, with the starting point explicit. -/
def orbit (κ z : ℂ) : ℕ → ℂ
  | 0 => z
  | n + 1 => orbit κ z n ^ 2 + κ

/-- A uniform finite upper bound on the norms of an entire orbit. -/
def Bounded (κ z : ℂ) : Prop := ∃ R : ℝ, ∀ n : ℕ, ‖orbit κ z n‖ ≤ R

theorem orbit_add (κ z : ℂ) (m n : ℕ) :
    orbit κ z (m + n) = orbit κ (orbit κ z m) n := by
  induction n with
  | zero => simp [orbit]
  | succ n ih => simp [orbit, ih]

theorem norm_square_sub_le (κ z : ℂ) :
    ‖z‖ ^ 2 - ‖κ‖ ≤ ‖z ^ 2 + κ‖ := by
  have h := norm_sub_le (z ^ 2 + κ) κ
  have heq : z ^ 2 + κ - κ = z ^ 2 := by ring
  rw [heq, norm_pow] at h
  linarith

/-- Once an iterate exceeds both two and the parameter norm, the orbit
has a strictly positive linear lower bound and cannot be bounded. -/
theorem not_bounded_of_escape (κ z : ℂ) (h2 : 2 < ‖z‖)
    (hκ : ‖κ‖ ≤ ‖z‖) : ¬Bounded κ z := by
  let δ : ℝ := ‖z‖ * (‖z‖ - 2)
  have hδ : 0 < δ := mul_pos (by linarith) (by linarith)
  have lower : ∀ n : ℕ, ‖z‖ + (n : ℝ) * δ ≤ ‖orbit κ z n‖ := by
    intro n
    induction n with
    | zero => simp [orbit]
    | succ n ih =>
      have hn : 0 ≤ (n : ℝ) * δ := mul_nonneg (Nat.cast_nonneg _) hδ.le
      have hz : ‖z‖ ≤ ‖orbit κ z n‖ := by linarith
      have hprod : 0 ≤ (‖orbit κ z n‖ - ‖z‖) *
          (‖orbit κ z n‖ + ‖z‖ - 1) :=
        mul_nonneg (by linarith) (by linarith)
      have hstep := norm_square_sub_le κ (orbit κ z n)
      rw [orbit]
      push_cast
      dsimp [δ] at *
      nlinarith
  rintro ⟨R, hR⟩
  obtain ⟨n, hn⟩ := exists_nat_gt ((R - ‖z‖) / δ)
  have hbig : R - ‖z‖ < (n : ℝ) * δ := (div_lt_iff₀ hδ).mp hn
  have hlow := lower n
  have hupp := hR n
  linarith

theorem bounded_tail (κ z : ℂ) (h : Bounded κ z) (m : ℕ) :
    Bounded κ (orbit κ z m) := by
  obtain ⟨R, hR⟩ := h
  refine ⟨R, fun n => ?_⟩
  rw [← orbit_add]
  exact hR (m + n)

/-- The corresponding test for an arbitrary starting point keeps the parameter
norm in the radius. The special radius two belongs to the critical orbit. -/
theorem bounded_iff_no_escape (κ z : ℂ) :
    Bounded κ z ↔ ∀ n : ℕ, ‖orbit κ z n‖ ≤ max 2 ‖κ‖ := by
  constructor
  · intro h n
    by_contra hn
    have ht : max 2 ‖κ‖ < ‖orbit κ z n‖ := lt_of_not_ge hn
    have htwo : 2 < ‖orbit κ z n‖ := (le_max_left _ _).trans_lt ht
    have hparam : ‖κ‖ ≤ ‖orbit κ z n‖ := ((le_max_right _ _).trans_lt ht).le
    exact not_bounded_of_escape κ (orbit κ z n) htwo hparam (bounded_tail κ z h n)
  · intro h
    exact ⟨max 2 ‖κ‖, h⟩

theorem bounded_parameter_le_two (κ : ℂ) (h : Bounded κ 0) : ‖κ‖ ≤ 2 := by
  by_contra hκ
  have hκ2 : 2 < ‖κ‖ := lt_of_not_ge hκ
  have htail := bounded_tail κ 0 h 1
  have hone : orbit κ 0 1 = κ := by simp [orbit]
  rw [hone] at htail
  exact not_bounded_of_escape κ κ hκ2 le_rfl htail

/-- Exact critical-orbit escape criterion. The closed disk is an orbit
test, not a claim that the whole disk is forward invariant. -/
theorem critical_bounded_iff (κ : ℂ) :
    Bounded κ 0 ↔ ∀ n : ℕ, ‖orbit κ 0 n‖ ≤ 2 := by
  constructor
  · intro h n
    have hκ := bounded_parameter_le_two κ h
    by_contra hn
    have hn2 : 2 < ‖orbit κ 0 n‖ := lt_of_not_ge hn
    exact not_bounded_of_escape κ (orbit κ 0 n) hn2
      (by linarith) (bounded_tail κ 0 h n)
  · intro h
    exact ⟨2, h⟩

/-- Boundedness is unchanged by translating every point of a sequence. -/
theorem bounded_sequence_translate_iff (v : ℕ → ℂ) (t : ℂ) :
    (∃ R : ℝ, ∀ n, ‖v n + t‖ ≤ R) ↔
      (∃ R : ℝ, ∀ n, ‖v n‖ ≤ R) := by
  constructor
  · rintro ⟨R, hR⟩
    refine ⟨R + ‖t‖, fun n => ?_⟩
    calc
      ‖v n‖ = ‖(v n + t) - t‖ := by congr 1; ring
      _ ≤ ‖v n + t‖ + ‖t‖ := norm_sub_le _ _
      _ ≤ R + ‖t‖ := add_le_add (hR n) le_rfl
  · rintro ⟨R, hR⟩
    exact ⟨R + ‖t‖, fun n => (norm_add_le _ _).trans (add_le_add (hR n) le_rfl)⟩

/-- A general compact-enclosure interface: any bounded set containing
the radius-two disk gives the same test for a centered critical orbit. -/
theorem critical_bounded_iff_in_enclosure (κ η : ℂ) (K : Set ℂ)
    (hinner : Metric.closedBall η 2 ⊆ K)
    (houter : ∃ R : ℝ, ∀ v ∈ K, ‖v - η‖ ≤ R) :
    Bounded κ 0 ↔ ∀ n : ℕ, η + orbit κ 0 n ∈ K := by
  constructor
  · intro h n
    apply hinner
    rw [Metric.mem_closedBall, dist_eq_norm]
    simpa using (critical_bounded_iff κ).mp h n
  · intro h
    obtain ⟨R, hR⟩ := houter
    refine ⟨R, fun n => ?_⟩
    simpa using hR (η + orbit κ 0 n) (h n)

/-- The Mandelbrot set, with its critical seed explicitly fixed at zero. -/
def mandelbrot : Set ℂ := {κ | Bounded κ 0}

theorem mem_mandelbrot_iff (κ : ℂ) :
    κ ∈ mandelbrot ↔ ∀ n : ℕ, ‖orbit κ 0 n‖ ≤ 2 :=
  critical_bounded_iff κ

theorem continuous_critical_orbit (n : ℕ) : Continuous (fun κ : ℂ => orbit κ 0 n) := by
  induction n with
  | zero => simpa [orbit] using (continuous_const : Continuous (fun _ : ℂ => (0 : ℂ)))
  | succ n ih =>
    change Continuous (fun κ : ℂ => orbit κ 0 n ^ 2 + κ)
    fun_prop

theorem isClosed_mandelbrot : IsClosed mandelbrot := by
  have heq : mandelbrot = ⋂ n : ℕ, {κ : ℂ | ‖orbit κ 0 n‖ ≤ 2} := by
    ext κ
    simp only [Set.mem_iInter, Set.mem_ofPred_eq, mem_mandelbrot_iff]
  rw [heq]
  exact isClosed_iInter fun n => isClosed_le (continuous_critical_orbit n).norm continuous_const

end GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticEscape
