/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import GRWTSK.QuantumTheory.QuantumComputation.SplitReadoutBudget

/-!
# Walsh sampling and collisions of arbitrary labels

Given a label function on a binary cube of size `N`, a Fourier sample has weight
`N⁻²` times the sum of squared Walsh amplitudes of its label fibers. Its expected
character in any direction equals the fraction of points whose labels agree after
translation by that direction. The proof includes the zero direction and permits
arbitrary fiber sizes.
-/

namespace GRWTSK.QuantumComputation.FormalShiftSpectrum

open Finset
open SplitReadoutBudget (walsh walsh_vector_energy)

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Translation by a binary direction, in the same coordinates as the Walsh matrix. -/
def shift (t x : ι → Bool) : ι → Bool := fun i ↦ x i ^^ t i

omit [Fintype ι] [DecidableEq ι] in
private theorem shift_twice (t x : ι → Bool) : shift t (shift t x) = x := by
  funext i
  simp [shift]

omit [Fintype ι] [DecidableEq ι] in
private def shiftEquiv (t : ι → Bool) : (ι → Bool) ≃ (ι → Bool) :=
  ⟨shift t, shift t, shift_twice t, shift_twice t⟩

omit [DecidableEq ι] in
private theorem walsh_shift (y t x : ι → Bool) :
    walsh y (shift t x) = walsh y t * walsh y x := by
  unfold walsh
  rw [← prod_mul_distrib]
  apply prod_congr rfl
  intro i _
  cases hy : y i <;> cases ht : t i <;> cases hx : x i <;> norm_num [shift, hy, ht, hx]

/-- The real, unnormalized Walsh transform. -/
def transform (f : (ι → Bool) → ℝ) (y : ι → Bool) : ℝ :=
  ∑ x, walsh y x * f x

private theorem scalar_energy (f : (ι → Bool) → ℝ) :
    (∑ y, (transform f y) ^ 2) =
      2 ^ Fintype.card ι * ∑ x, (f x) ^ 2 := by
  simpa [transform, Real.norm_eq_abs, sq_abs, smul_eq_mul] using
    walsh_vector_energy (Finset.univ : Finset (ι → Bool)) f

private theorem pairing (f g : (ι → Bool) → ℝ) :
    (∑ y, transform f y * transform g y) =
      2 ^ Fintype.card ι * ∑ x, f x * g x := by
  have hsum (y) : transform (fun x ↦ f x + g x) y = transform f y + transform g y := by
    simp [transform, mul_add, sum_add_distrib]
  have h := scalar_energy (fun x ↦ f x + g x)
  simp_rw [hsum, add_sq, mul_assoc, sum_add_distrib, ← mul_sum, scalar_energy] at h
  linarith only [h]

private theorem transform_shift (f : (ι → Bool) → ℝ) (t y : ι → Bool) :
    transform (fun x ↦ f (shift t x)) y = walsh y t * transform f y := by
  unfold transform
  calc
    _ = ∑ x, walsh y (shift t x) * f x := by
      simpa only [shiftEquiv, Equiv.coe_fn_mk, shift_twice] using
        (shiftEquiv t).sum_comp (fun x ↦ walsh y (shift t x) * f x)
    _ = _ := by simp_rw [walsh_shift, mul_assoc, mul_sum]

/-- The signed Walsh energy of a real signal equals its translation autocorrelation
times the cardinality of the cube. -/
theorem autocorrelation (f : (ι → Bool) → ℝ) (t : ι → Bool) :
    (∑ y, walsh y t * (transform f y) ^ 2) =
      2 ^ Fintype.card ι * ∑ x, f x * f (shift t x) := by
  calc
    _ = ∑ y, transform f y * transform (fun x ↦ f (shift t x)) y := by
      apply sum_congr rfl
      intro y _
      rw [transform_shift]
      ring
    _ = _ := pairing f _

variable {A : Type*} [Fintype A] [DecidableEq A]

/-- The indicator of one label fiber. -/
def fiber (label : (ι → Bool) → A) (a : A) (x : ι → Bool) : ℝ :=
  if label x = a then 1 else 0

/-- Fourier outcome probability after computing the label in a separate register. -/
noncomputable def probability (label : (ι → Bool) → A) (y : ι → Bool) : ℝ :=
  (∑ a : A, (transform (fiber label a) y) ^ 2) / ((2 : ℝ) ^ Fintype.card ι) ^ 2

/-- Uniform fraction of input points that collide with their translate. -/
noncomputable def collision (label : (ι → Bool) → A) (t : ι → Bool) : ℝ :=
  (∑ x, if label x = label (shift t x) then (1 : ℝ) else 0) / 2 ^ Fintype.card ι

theorem probability_nonneg (label : (ι → Bool) → A) (y : ι → Bool) :
    0 ≤ probability label y := by
  unfold probability
  positivity

/-- The expectation of the sampled character equals the exact collision probability. -/
theorem collision_identity (label : (ι → Bool) → A) (t : ι → Bool) :
    (∑ y, walsh y t * probability label y) = collision label t := by
  have hsum :
      (∑ y, walsh y t * ∑ a, (transform (fiber label a) y) ^ 2) =
        2 ^ Fintype.card ι *
          ∑ x, if label x = label (shift t x) then (1 : ℝ) else 0 := by
    simp_rw [mul_sum]
    rw [sum_comm]
    simp_rw [autocorrelation]
    rw [← mul_sum, sum_comm, mul_sum]
    apply sum_congr rfl
    intro x _
    simp [fiber]
  unfold probability collision
  simp_rw [← mul_div_assoc, ← sum_div, hsum]
  have hpos : 0 < (2 : ℝ) ^ Fintype.card ι := by positivity
  field_simp

theorem probability_sum (label : (ι → Bool) → A) : ∑ y, probability label y = 1 := by
  have hzero (x : ι → Bool) : shift (fun _ ↦ false) x = x := by funext i; simp [shift]
  have h := collision_identity label (fun _ ↦ false)
  simpa [walsh, collision, hzero] using h

omit [DecidableEq ι] in
private theorem walsh_sign (y t : ι → Bool) : walsh y t = 1 ∨ walsh y t = -1 := by
  have h := walsh_shift y t t
  have hzero : shift t t = fun _ ↦ false := by funext i; simp [shift]
  rw [hzero] at h
  have hs : 1 = walsh y t * walsh y t := by simpa [walsh] using h
  exact mul_self_eq_one_iff.mp hs.symm

/-- A candidate direction survives a sample precisely when the sampled character is
positive. Its survival probability is half of one plus its collision probability. -/
theorem survival_probability (label : (ι → Bool) → A) (t : ι → Bool) :
    (∑ y, if walsh y t = 1 then probability label y else 0) =
      (1 + collision label t) / 2 := by
  have hpoint (y : ι → Bool) :
      2 * (if walsh y t = 1 then probability label y else 0) =
        probability label y + walsh y t * probability label y := by
    rcases walsh_sign y t with h | h
    · rw [h]
      simp
      ring
    · norm_num [h]
  apply (eq_div_iff (by norm_num : (2 : ℝ) ≠ 0)).2
  rw [mul_comm, mul_sum]
  simp_rw [hpoint, sum_add_distrib, probability_sum, collision_identity]

/-- Every Fourier sample preserves every genuine label period with probability one. -/
theorem period_survives (label : (ι → Bool) → A) (t : ι → Bool)
    (h : ∀ x, label x = label (shift t x)) :
    (∑ y, if walsh y t = 1 then probability label y else 0) = 1 := by
  have hc (x) : (if label x = label (shift t x) then (1 : ℝ) else 0) = 1 := by
    split
    · rfl
    · rename_i hn
      exact (hn (h x)).elim
  rw [survival_probability]
  norm_num [collision, hc]

variable {S : Type*} [Fintype S] [Nonempty S]

/-- A shot draws one uniform seed shared by all terms of its label function. -/
noncomputable def seededProbability (label : S → (ι → Bool) → A) (y : ι → Bool) : ℝ :=
  (∑ s, probability (label s) y) / Fintype.card S

/-- Survival for a uniform seed depends on the mean collision probability over seeds. -/
theorem seeded_survival (label : S → (ι → Bool) → A) (t : ι → Bool) :
    (∑ y, if walsh y t = 1 then seededProbability label y else 0) =
      (1 + (∑ s, collision (label s) t) / Fintype.card S) / 2 := by
  have hrow (y : ι → Bool) :
      (if walsh y t = 1 then seededProbability label y else 0) =
        (∑ s, if walsh y t = 1 then probability (label s) y else 0) / Fintype.card S := by
    by_cases h : walsh y t = 1 <;> simp [h, seededProbability]
  simp_rw [hrow, ← sum_div]
  rw [sum_comm]
  simp_rw [survival_probability, ← sum_div, sum_add_distrib]
  have hcard : (Fintype.card S : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  simp only [sum_const, card_univ, nsmul_eq_mul, mul_one]
  field_simp

/-- The exact probability a direction survives all independent repetitions with fresh
uniform seeds. A zero-length transcript survives with probability one. -/
theorem fresh_trials_survival (label : S → (ι → Bool) → A) (t : ι → Bool) (k : ℕ) :
    (∑ ys : Fin k → ι → Bool,
        ∏ j, if walsh (ys j) t = 1 then seededProbability label (ys j) else 0) =
      ((1 + (∑ s, collision (label s) t) / Fintype.card S) / 2) ^ k := by
  calc
    _ = ∏ _j : Fin k, ∑ y, if walsh y t = 1 then seededProbability label y else 0 := by
      simpa only [Fintype.piFinset_univ] using
        (sum_prod_piFinset (s := (univ : Finset (ι → Bool)))
          (g := fun (_j : Fin k) y ↦ if walsh y t = 1 then seededProbability label y else 0))
    _ = _ := by simp [seeded_survival, div_pow]

end GRWTSK.QuantumComputation.FormalShiftSpectrum
