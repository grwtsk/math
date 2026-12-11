/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Algebra.QuadraticAlgebra.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Tactic.Ring

/-!
# Scalar powers in a split quadratic algebra

Evaluation of `x + y√d` at a root `c` of `d` is an algebra homomorphism.
If `2*c` is a unit, equality at the roots `c` and `-c` detects `y = 0`,
including over residue rings with zero divisors. When an element evaluates
to `a` and `a⁻¹`, its scalar exponents are precisely the multiples of the
multiplicative order of `a²`.
-/

namespace GRWTSK.QuantumComputation.PellOrderSpecialization

variable {R : Type*} [CommRing R] {d c : R}

/-- Reducing the coordinates, for example from `ℤ` modulo an integer, commutes with every power. -/
theorem map_pow_coordinates {S : Type*} [CommRing S] (f : R →+* S)
    (z : QuadraticAlgebra R d 0) (j : ℕ) :
    let w : QuadraticAlgebra S (f d) 0 := ⟨f z.re, f z.im⟩
    f (z ^ j).re = (w ^ j).re ∧ f (z ^ j).im = (w ^ j).im := by
  intro w
  induction j with
  | zero => simp [QuadraticAlgebra.re_one, QuadraticAlgebra.im_one]
  | succ j ih => simp [pow_succ, ih.1, ih.2, w]

/-- Substitute a square root of `d` for the quadratic generator. -/
def evalRoot (c : R) (hc : c * c = d) : QuadraticAlgebra R d 0 →ₐ[R] R :=
  QuadraticAlgebra.lift ⟨c, by simpa using hc⟩

theorem evalRoot_apply (hc : c * c = d) (z : QuadraticAlgebra R d 0) :
    evalRoot c hc z = z.re + z.im * c := by
  change z.re * 1 + z.im * c = _
  rw [mul_one]

theorem evalRoot_eq_iff_im_zero (hc : c * c = d) (hsep : IsUnit (2 * c))
    (z : QuadraticAlgebra R d 0) :
    evalRoot c hc z = evalRoot (-c) (by simpa using hc) z ↔ z.im = 0 := by
  simp only [evalRoot_apply]
  constructor
  · intro h
    apply hsep.mul_left_cancel
    calc
      2 * c * z.im = (z.re + z.im * c) - (z.re + z.im * (-c)) := by ring
      _ = 2 * c * 0 := by rw [h, sub_self, mul_zero]
  · intro h
    simp [h]

/-- Both evaluations follow the entire quadratic power recurrence. -/
theorem evalRoot_pow_pair (hc : c * c = d) (z : QuadraticAlgebra R d 0) (a : Rˣ)
    (hp : z.re + z.im * c = (a : R)) (hm : z.re + z.im * (-c) = (↑a⁻¹ : R)) (j : ℕ) :
    (evalRoot c hc (z ^ j), evalRoot (-c) (by simpa using hc) (z ^ j)) =
      ((↑(a ^ j) : R), (↑((a⁻¹) ^ j) : R)) := by
  simp only [map_pow, evalRoot_apply, hp, hm, Units.val_pow_eq_pow_val]

theorem im_pow_eq_zero_iff_square_pow (hc : c * c = d) (hsep : IsUnit (2 * c))
    (z : QuadraticAlgebra R d 0) (a : Rˣ)
    (hp : z.re + z.im * c = (a : R)) (hm : z.re + z.im * (-c) = (↑a⁻¹ : R)) (j : ℕ) :
    (z ^ j).im = 0 ↔ (a ^ 2) ^ j = 1 := by
  rw [← evalRoot_eq_iff_im_zero hc hsep]
  obtain ⟨hpj, hmj⟩ := Prod.mk.inj (evalRoot_pow_pair hc z a hp hm j)
  rw [hpj, hmj]
  rw [Units.val_inj, inv_pow, eq_inv_iff_mul_eq_one, ← sq, pow_right_comm]

/-- This includes infinite order, for which only exponent zero is scalar. -/
theorem im_pow_eq_zero_iff_orderOf_dvd (hc : c * c = d) (hsep : IsUnit (2 * c))
    (z : QuadraticAlgebra R d 0) (a : Rˣ)
    (hp : z.re + z.im * c = (a : R)) (hm : z.re + z.im * (-c) = (↑a⁻¹ : R)) (j : ℕ) :
    (z ^ j).im = 0 ↔ orderOf (a ^ 2) ∣ j :=
  (im_pow_eq_zero_iff_square_pow hc hsep z a hp hm j).trans orderOf_dvd_iff_pow_eq_one.symm

/-- Only the square of the chosen unit needs finite order for a least positive exponent. -/
theorem least_positive_scalar_power (hc : c * c = d) (hsep : IsUnit (2 * c))
    (z : QuadraticAlgebra R d 0) (a : Rˣ)
    (hp : z.re + z.im * c = (a : R)) (hm : z.re + z.im * (-c) = (↑a⁻¹ : R))
    (hf : IsOfFinOrder (a ^ 2)) :
    IsLeast {j : ℕ | 0 < j ∧ (z ^ j).im = 0} (orderOf (a ^ 2)) := by
  have h := im_pow_eq_zero_iff_orderOf_dvd hc hsep z a hp hm
  exact ⟨⟨orderOf_pos_iff.mpr hf, (h _).mpr dvd_rfl⟩, fun j hj ↦ Nat.le_of_dvd hj.1 ((h j).mp hj.2)⟩

/-- For `b = (a+a⁻¹)/2` the Pell generator `b + √(b²-1)` specializes to the order problem. -/
theorem pell_generator_scalar_iff (a : Rˣ) (half : R) (hhalf : 2 * half = 1)
    (hsep : IsUnit ((a : R) - (↑a⁻¹ : R))) (j : ℕ) :
    let b := ((a : R) + (↑a⁻¹ : R)) * half
    ((⟨b, 1⟩ : QuadraticAlgebra R (b ^ 2 - 1) 0) ^ j).im = 0 ↔ orderOf (a ^ 2) ∣ j := by
  intro b
  let c := ((a : R) - (↑a⁻¹ : R)) * half
  have hplus : b + c = (a : R) := calc
    _ = (a : R) * (2 * half) := by dsimp [b, c]; ring
    _ = _ := by rw [hhalf, mul_one]
  have hminus : b - c = (↑a⁻¹ : R) := calc
    _ = (↑a⁻¹ : R) * (2 * half) := by dsimp [b, c]; ring
    _ = _ := by rw [hhalf, mul_one]
  have hc : c * c = b ^ 2 - 1 := calc
    _ = b ^ 2 - (b + c) * (b - c) := by ring
    _ = _ := by rw [hplus, hminus, a.mul_inv]
  have hroot : 2 * c = (a : R) - (↑a⁻¹ : R) := calc
    _ = ((a : R) - (↑a⁻¹ : R)) * (2 * half) := by dsimp [c]; ring
    _ = _ := by rw [hhalf, mul_one]
  apply im_pow_eq_zero_iff_orderOf_dvd hc (hroot ▸ hsep)
  · simpa using hplus
  · simpa [sub_eq_add_neg] using hminus

end GRWTSK.QuantumComputation.PellOrderSpecialization
