/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesWindowDefect
import Mathlib.Topology.Algebra.InfiniteSum.Ring

/-!
# Multi-node Stieltjes compression: a countable variational core

The exact positive atom measure is allowed to be countable. A polynomial
predictor supplies a finite lower approximation through a completed square.
The normal equation and the Gaussian moment conditions below are algebraic
certificates, not assumptions of the desired order or remainder formula.
The actual gamma atoms are those of `WeilStieltjesWindowDefect`.
-/

namespace GRWTSK.WeilStieltjesMultiNode

open GRWTSK.WeilStieltjesWindowDefect
open scoped BigOperators

noncomputable section

variable {ι : Type*}

/-- A raw moment of a discrete positive measure. -/
def moment (w u : ι → ℝ) (k : ℕ) : ℝ := ∑' i, w i * u i ^ k

/-- A polynomial predictor with coefficients of degrees `0,...,m-1`. -/
def evaluate {m : ℕ} (c : Fin m → ℝ) (z : ℝ) : ℝ := ∑ r, c r * z ^ (r : ℕ)

/-- Exact Stieltjes tail in squared angular frequency. -/
def target (w u : ι → ℝ) (x : ℝ) : ℝ := ∑' i, 2 * w i * kernel x (u i)

def linearMoment (w p : ι → ℝ) : ℝ := ∑' i, w i * p i

def quadraticMoment (w u p : ι → ℝ) (x : ℝ) : ℝ :=
  ∑' i, w i * (1 + x * u i) * (p i)^2

/-- The unconstrained variational lower functional. -/
def trial (w u p : ι → ℝ) (x : ℝ) : ℝ :=
  2 * x * (2 * linearMoment w p - quadraticMoment w u p x)

/-- Nonnegative pointwise residual in the completed-square identity. -/
def residual (w u p : ι → ℝ) (x : ℝ) (i : ι) : ℝ :=
  2 * w i * kernel x (u i) * (1 - (1 + x * u i) * p i)^2

theorem atom_variational_identity (w p : ℝ) {x u : ℝ}
    (hx : 0 ≤ x) (hu : 0 ≤ u) :
    2 * w * kernel x u - 2 * x * (2 * w * p - w * (1 + x*u) * p^2) =
      2 * w * kernel x u * (1 - (1 + x*u) * p)^2 := by
  unfold kernel
  field_simp [show 0 < 1 + x*u by positivity]
  all_goals ring

theorem summable_target {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) (hs : Summable w) {x : ℝ} (hx : 0 ≤ x) :
    Summable (fun i => 2 * w i * kernel x (u i)) := by
  apply Summable.of_nonneg_of_le
    (fun i => mul_nonneg (by have := hw i; positivity) (kernel_nonneg hx (hu i)))
    (fun i => mul_le_mul_of_nonneg_left (kernel_le_frequency hx (hu i))
      (by have := hw i; positivity))
    ((hs.mul_left 2).mul_right x)

theorem residual_nonneg {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) {x : ℝ} (hx : 0 ≤ x) (i : ι) :
    0 ≤ residual w u p x i := by
  unfold residual
  exact mul_nonneg (mul_nonneg (by have := hw i; positivity)
    (kernel_nonneg hx (hu i))) (sq_nonneg _)

theorem residual_hasSum {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) (hs : Summable w) {x : ℝ} (hx : 0 ≤ x)
    (hlin : Summable (fun i => w i * p i))
    (hquad : Summable (fun i => w i * (1 + x * u i) * (p i)^2)) :
    HasSum (residual w u p x) (target w u x - trial w u p x) := by
  have h := (summable_target hw hu hs hx).hasSum.sub
    (((hlin.hasSum.mul_left 2).sub hquad.hasSum).mul_left (2*x))
  change HasSum _ (target w u x - trial w u p x) at h
  apply h.congr_fun
  intro i
  simpa only [residual, mul_assoc] using
    (atom_variational_identity (w i) (p i) hx (hu i)).symm

/-- The countable completed-square formula, with convergence proved from the
two polynomial moments and the finite mass of the measure. -/
theorem exact_variational_error {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) (hs : Summable w) {x : ℝ} (hx : 0 ≤ x)
    (hlin : Summable (fun i => w i * p i))
    (hquad : Summable (fun i => w i * (1 + x * u i) * (p i)^2)) :
    target w u x - trial w u p x = ∑' i, residual w u p x i :=
  (residual_hasSum hw hu hs hx hlin hquad).tsum_eq.symm

theorem trial_le_target {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) (hs : Summable w) {x : ℝ} (hx : 0 ≤ x)
    (hlin : Summable (fun i => w i * p i))
    (hquad : Summable (fun i => w i * (1 + x * u i) * (p i)^2)) :
    trial w u p x ≤ target w u x := by
  apply sub_nonneg.mp
  rw [exact_variational_error hw hu hs hx hlin hquad]
  exact tsum_nonneg (residual_nonneg hw hu hx)

/-- A normal-equation solution has the positive linear-moment representation.
The equality premise is supplied by the matrix normal equations. -/
theorem normal_solution_lower {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) (hs : Summable w) {x : ℝ} (hx : 0 ≤ x)
    (hlin : Summable (fun i => w i * p i))
    (hquad : Summable (fun i => w i * (1 + x * u i) * (p i)^2))
    (hnormal : quadraticMoment w u p x = linearMoment w p) :
    2*x*linearMoment w p ≤ target w u x := by
  calc
    _ = trial w u p x := by rw [trial, hnormal]; ring
    _ ≤ _ := trial_le_target hw hu hs hx hlin hquad

theorem normal_solution_nonneg {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) {x : ℝ} (hx : 0 ≤ x)
    (hnormal : quadraticMoment w u p x = linearMoment w p) :
    0 ≤ 2*x*linearMoment w p := by
  rw [← hnormal]
  apply mul_nonneg (by positivity)
  exact tsum_nonneg fun i => by have := hw i; have := hu i; positivity

theorem exact_error_of_normal {w u p : ι → ℝ} (hw : ∀ i, 0 ≤ w i)
    (hu : ∀ i, 0 ≤ u i) (hs : Summable w) {x : ℝ} (hx : 0 ≤ x)
    (hlin : Summable (fun i => w i * p i))
    (hquad : Summable (fun i => w i * (1 + x * u i) * (p i)^2))
    (hnormal : quadraticMoment w u p x = linearMoment w p) :
    target w u x - 2*x*linearMoment w p = ∑' i, residual w u p x i := by
  have he : trial w u p x = 2*x*linearMoment w p := by rw [trial, hnormal]; ring
  rw [← he]
  exact exact_variational_error hw hu hs hx hlin hquad

/-- Finite polynomial evaluation commutes with the countable weighted sum. -/
theorem hasSum_evaluate {m : ℕ} (w u : ι → ℝ) (c : Fin m → ℝ)
    (hs : ∀ r : Fin m, Summable (fun i => w i * u i ^ (r : ℕ))) :
    HasSum (fun i => w i * evaluate c (u i))
      (∑ r : Fin m, c r * moment w u (r : ℕ)) := by
  have h : HasSum (fun i => ∑ r : Fin m, c r * (w i * u i ^ (r : ℕ)))
      (∑ r : Fin m, c r * moment w u (r : ℕ)) :=
    hasSum_sum fun r _ => (hs r).hasSum.mul_left (c r)
  apply h.congr_fun
  intro i
  simp only [evaluate, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  ring

theorem linearMoment_evaluate {m : ℕ} (w u : ι → ℝ) (c : Fin m → ℝ)
    (hs : ∀ r : Fin m, Summable (fun i => w i * u i ^ (r : ℕ))) :
    linearMoment w (fun i => evaluate c (u i)) =
      ∑ r : Fin m, c r * moment w u (r : ℕ) :=
  (hasSum_evaluate w u c hs).tsum_eq

theorem evaluate_weighted_square {m : ℕ} (c : Fin m → ℝ) (w u x : ℝ) :
    w * (1 + x*u) * (evaluate c u)^2 =
      ∑ r : Fin m, ∑ s : Fin m, c r * c s *
        (w * u^((r : ℕ) + (s : ℕ)) + x * (w * u^((r : ℕ) + (s : ℕ) + 1))) := by
  simp only [evaluate, pow_two, Finset.sum_mul, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  apply Finset.sum_congr rfl
  intro s _
  rw [pow_succ, pow_add]
  ring

/-- Only raw moments of degrees below `2m` are needed for the quadratic
normal-equation functional of a predictor with `m` coefficients. -/
theorem hasSum_quadratic {m : ℕ} (w u : ι → ℝ) (c : Fin m → ℝ) (x : ℝ)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k)) :
    HasSum (fun i => w i * (1 + x*u i) * (evaluate c (u i))^2)
      (∑ r : Fin m, ∑ s : Fin m, c r * c s *
        (moment w u ((r : ℕ) + (s : ℕ)) +
          x * moment w u ((r : ℕ) + (s : ℕ) + 1))) := by
  have h : HasSum
      (fun i => ∑ r : Fin m, ∑ s : Fin m, c r * c s *
        (w i * u i ^ ((r : ℕ) + (s : ℕ)) +
          x * (w i * u i ^ ((r : ℕ) + (s : ℕ) + 1))))
      (∑ r : Fin m, ∑ s : Fin m, c r * c s *
        (moment w u ((r : ℕ) + (s : ℕ)) +
          x * moment w u ((r : ℕ) + (s : ℕ) + 1))) := by
    apply hasSum_sum
    intro r _
    apply hasSum_sum
    intro s _
    have h0 : (r : ℕ) + (s : ℕ) < 2*m := by omega
    have h1 : (r : ℕ) + (s : ℕ) + 1 < 2*m := by omega
    exact ((hs _ h0).hasSum.add ((hs _ h1).hasSum.mul_left x)).mul_left (c r*c s)
  exact h.congr_fun fun i => evaluate_weighted_square c (w i) (u i) x

theorem quadraticMoment_evaluate {m : ℕ} (w u : ι → ℝ) (c : Fin m → ℝ) (x : ℝ)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k)) :
    quadraticMoment w u (fun i => evaluate c (u i)) x =
      ∑ r : Fin m, ∑ s : Fin m, c r * c s *
        (moment w u ((r : ℕ) + (s : ℕ)) +
          x * moment w u ((r : ℕ) + (s : ℕ) + 1)) :=
  (hasSum_quadratic w u c x hs).tsum_eq

end

end GRWTSK.WeilStieltjesMultiNode
