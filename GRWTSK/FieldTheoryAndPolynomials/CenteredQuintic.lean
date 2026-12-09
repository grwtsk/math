/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Algebra.Polynomial.Degree.Operations
import Mathlib.Algebra.Order.Ring.Basic
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.ComputeDegree
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp

/-!
# Exact decomposition of a quintic around a retained root

The source conversation distinguishes an *unknown root retained symbolically* from a
rational coordinate shift, a coefficient, or the average of the roots. This module
proves the exact polynomial identities behind that distinction. No irreducibility
or Galois-group assumption is needed for synthetic division. The quartic reduction
retains the explicit hypothesis that the selected center is a root.

The signed-observation example and the finite-coefficient observation example
exhibit information loss using rational polynomial data alone. They make no
transcendence or arithmetic-cancellation claim. The speaker clarified that
`w` means `with`, and smoothness refers to a Kakeya result. This module does
not assume a Kakeya analytic estimate; its intended application is recorded
separately in the companion.

The companion `CenteredQuintic.md` supplies declaration-level correspondence and
the source-bound evidence state. The primary analytic arguments are polynomial
division, the binomial theorem, coefficient extensionality, and direct identities.
-/

namespace GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic

open Polynomial

/-- The five nonleading coefficients of a monic quintic; the center is not a field
of this record and is supplied separately in each decomposition. -/
structure Coefficients (R : Type*) where
  a4 : R
  a3 : R
  a2 : R
  a1 : R
  a0 : R

section CommRing

variable {R : Type*} [CommRing R]

/-- The monic quintic specified by its five nonleading coefficients. -/
noncomputable def polynomial (a : Coefficients R) : R[X] :=
  X ^ 5 + C a.a4 * X ^ 4 + C a.a3 * X ^ 3 + C a.a2 * X ^ 2 +
    C a.a1 * X + C a.a0

/-- Scalar evaluation of the quintic, written explicitly for ring-identity proofs. -/
def value (a : Coefficients R) (x : R) : R :=
  x ^ 5 + a.a4 * x ^ 4 + a.a3 * x ^ 3 + a.a2 * x ^ 2 + a.a1 * x + a.a0

/-- The scalar formula is the evaluation of the actual polynomial. -/
@[simp] theorem eval_polynomial (a : Coefficients R) (x : R) :
    (polynomial a).eval x = value a x := by
  simp [polynomial, value]

/-- The synthetic quotient by `X - C r`, including its dependence on the retained root. -/
noncomputable def syntheticQuartic (a : Coefficients R) (r : R) : R[X] :=
  X ^ 4 + C (a.a4 + r) * X ^ 3 + C (a.a3 + a.a4 * r + r ^ 2) * X ^ 2 +
    C (a.a2 + a.a3 * r + a.a4 * r ^ 2 + r ^ 3) * X +
    C (a.a1 + a.a2 * r + a.a3 * r ^ 2 + a.a4 * r ^ 3 + r ^ 4)

/-- Synthetic division is valid at every center, with the exact remainder `P(r)`.
Proof: expand the coefficients and cancel adjacent powers. -/
theorem synthetic_division (a : Coefficients R) (r : R) :
    polynomial a = (X - C r) * syntheticQuartic a r + C (value a r) := by
  simp only [polynomial, syntheticQuartic, value, map_add, map_mul, map_pow]
  ring

/-- The remainder vanishes when, and only when supplied here as the hypothesis,
the retained center is a root. -/
theorem factor_of_root (a : Coefficients R) (r : R) (hr : value a r = 0) :
    polynomial a = (X - C r) * syntheticQuartic a r := by
  simpa only [hr, map_zero, add_zero] using synthetic_division a r

/-- Evaluating the factorization retains the same symbolic root in the quartic coefficients. -/
theorem value_factor_of_root (a : Coefficients R) (r : R) (hr : value a r = 0)
    (x : R) :
    value a x = (x - r) * (syntheticQuartic a r).eval x := by
  have h := congrArg (fun p : R[X] => p.eval x) (factor_of_root a r hr)
  simpa using h

/-- The exact quartic in the displacement coordinate `t = x - r`. -/
noncomputable def centeredQuartic (a : Coefficients R) (r : R) : R[X] :=
  X ^ 4 + C (5 * r + a.a4) * X ^ 3 +
    C (10 * r ^ 2 + 4 * a.a4 * r + a.a3) * X ^ 2 +
    C (10 * r ^ 3 + 6 * a.a4 * r ^ 2 + 3 * a.a3 * r + a.a2) * X +
    C (5 * r ^ 4 + 4 * a.a4 * r ^ 3 + 3 * a.a3 * r ^ 2 + 2 * a.a2 * r + a.a1)

/-- The full centered expansion has an explicit constant remainder; it is not an estimate.
Proof: the binomial theorem, normalized by `ring`. -/
theorem centered_expansion (a : Coefficients R) (r t : R) :
    value a (r + t) = t * (centeredQuartic a r).eval t + value a r := by
  simp only [value, centeredQuartic, eval_add, eval_mul, eval_pow, eval_X, eval_C]
  ring

/-- At an unknown root retained as a parameter, the centered quintic is `t` times a quartic. -/
theorem centered_factor_of_root (a : Coefficients R) (r : R)
    (hr : value a r = 0) (t : R) :
    value a (r + t) = t * (centeredQuartic a r).eval t := by
  simpa only [hr, add_zero] using centered_expansion a r t

/-- Translation as an exact operation on polynomials. -/
noncomputable def translate (p : R[X]) (r : R) : R[X] := p.comp (X + C r)

/-- Translation changes the evaluation point by the same displacement. -/
@[simp] theorem eval_translate (p : R[X]) (r t : R) :
    (translate p r).eval t = p.eval (t + r) := by
  simp [translate, Polynomial.eval_comp]

/-- A translated root is a root at the translated point; no new root is inferred. -/
theorem isRoot_translate_iff (p : R[X]) (r t : R) :
    IsRoot (translate p r) t ↔ IsRoot p (t + r) := by
  simp only [Polynomial.IsRoot, eval_translate]

/-- Translating by a center and then by its negative restores every coefficient. -/
@[simp] theorem translate_translate_neg (p : R[X]) (r : R) :
    translate (translate p r) (-r) = p := by
  simp only [translate, Polynomial.comp_assoc]
  have h : (X + C r).comp (X + C (-r)) = (X : R[X]) := by
    simp [Polynomial.add_comp, add_assoc]
  rw [h, Polynomial.comp_X]

/-- Exact translation cannot identify two different polynomials. -/
theorem translate_injective (r : R) : Function.Injective (fun p : R[X] => translate p r) := by
  intro p q h
  have h' := congrArg (fun p : R[X] => translate p (-r)) h
  simpa only [translate_translate_neg] using h'

/-- All six coefficients through degree five determine a polynomial of degree at most five.
Proof: coefficients above the degree bound vanish, and the others are observed. -/
theorem eq_of_coeff_eq_through_five {p q : R[X]} (hp : p.natDegree ≤ 5)
    (hq : q.natDegree ≤ 5) (h : ∀ n : ℕ, n < 6 → p.coeff n = q.coeff n) : p = q := by
  ext n
  by_cases hn : n < 6
  · exact h n hn
  · have h5 : 5 < n := by omega
    rw [coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt hp h5),
      coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt hq h5)]

/-- Complete centered coefficient observations remain injective under the stated degree bounds. -/
theorem eq_of_centered_coeff_eq_through_five {p q : R[X]} (r : R)
    (hp : (translate p r).natDegree ≤ 5) (hq : (translate q r).natDegree ≤ 5)
    (h : ∀ n : ℕ, n < 6 → (translate p r).coeff n = (translate q r).coeff n) : p = q :=
  translate_injective r (eq_of_coeff_eq_through_five hp hq h)

/-- Without the degree bound, a sixth power is invisible to coefficients through degree five. -/
theorem coeff_add_sixth_power (p : R[X]) (n : ℕ) (hn : n < 6) :
    (p + X ^ 6).coeff n = p.coeff n := by
  have hne : n ≠ 6 := ne_of_lt hn
  simp [Polynomial.coeff_X_pow, hne]

section Nontrivial

variable [Nontrivial R]

/-- The monic input has exact degree five, independently of its other coefficients. -/
@[simp] theorem polynomial_natDegree (a : Coefficients R) :
    (polynomial a).natDegree = 5 := by
  unfold polynomial
  compute_degree <;> norm_num

omit [Nontrivial R] in
/-- The leading coefficient of the input polynomial is exactly one. -/
theorem polynomial_monic (a : Coefficients R) : (polynomial a).Monic := by
  unfold polynomial
  monicity <;> norm_num

/-- The synthetic quotient has exact degree four even when some lower coefficients vanish. -/
@[simp] theorem syntheticQuartic_natDegree (a : Coefficients R) (r : R) :
    (syntheticQuartic a r).natDegree = 4 := by
  unfold syntheticQuartic
  compute_degree <;> norm_num

omit [Nontrivial R] in
/-- The synthetic quotient remains monic. -/
theorem syntheticQuartic_monic (a : Coefficients R) (r : R) :
    (syntheticQuartic a r).Monic := by
  unfold syntheticQuartic
  monicity <;> norm_num

/-- The centered quotient has exact degree four. -/
@[simp] theorem centeredQuartic_natDegree (a : Coefficients R) (r : R) :
    (centeredQuartic a r).natDegree = 4 := by
  unfold centeredQuartic
  compute_degree <;> norm_num

/-- A sixth-power perturbation is a genuine change, although the first six coefficients agree. -/
theorem add_sixth_power_ne (p : R[X]) : p + X ^ 6 ≠ p := by
  intro h
  have hc := congrArg (fun q : R[X] => q.coeff 6) h
  simp at hc

end Nontrivial

section NoZeroDivisors

variable [NoZeroDivisors R]

/-- Root classification after retaining the selected root: either that root or a quartic root. -/
theorem root_iff_center_or_quartic (a : Coefficients R) (r : R)
    (hr : value a r = 0) (x : R) :
    value a x = 0 ↔ x = r ∨ (syntheticQuartic a r).eval x = 0 := by
  rw [value_factor_of_root a r hr x, mul_eq_zero, sub_eq_zero]

/-- Centered root classification separates the zero displacement from the four-root equation. -/
theorem centered_root_iff (a : Coefficients R) (r : R) (hr : value a r = 0)
    (t : R) :
    value a (r + t) = 0 ↔ t = 0 ∨ (centeredQuartic a r).eval t = 0 := by
  rw [centered_factor_of_root a r hr t, mul_eq_zero]

end NoZeroDivisors

/-- A concrete rational-coefficient family used as a derived worked example. -/
def selmerCoefficients : Coefficients R := ⟨0, 0, 0, -1, -1⟩

/-- The selected coefficient record evaluates to `x^5 - x - 1`. -/
theorem selmer_value (x : R) : value selmerCoefficients x = x ^ 5 - x - 1 := by
  simp only [value, selmerCoefficients]
  ring

/-- Explicit synthetic factorization with the root retained symbolically. -/
theorem selmer_factor (r x : R) (hr : r ^ 5 - r - 1 = 0) :
    x ^ 5 - x - 1 =
      (x - r) * (x ^ 4 + r * x ^ 3 + r ^ 2 * x ^ 2 + r ^ 3 * x + r ^ 4 - 1) := by
  calc
    x ^ 5 - x - 1 =
        (x - r) * (x ^ 4 + r * x ^ 3 + r ^ 2 * x ^ 2 + r ^ 3 * x + r ^ 4 - 1) +
          (r ^ 5 - r - 1) := by ring
    _ = _ := by rw [hr, add_zero]

/-- Explicit displacement factorization for the same retained root. -/
theorem selmer_centered_factor (r t : R) (hr : r ^ 5 - r - 1 = 0) :
    (r + t) ^ 5 - (r + t) - 1 =
      t * (t ^ 4 + 5 * r * t ^ 3 + 10 * r ^ 2 * t ^ 2 +
        10 * r ^ 3 * t + 5 * r ^ 4 - 1) := by
  calc
    (r + t) ^ 5 - (r + t) - 1 =
        t * (t ^ 4 + 5 * r * t ^ 3 + 10 * r ^ 2 * t ^ 2 +
          10 * r ^ 3 * t + 5 * r ^ 4 - 1) + (r ^ 5 - r - 1) := by ring
    _ = _ := by rw [hr, add_zero]

end CommRing

/-- Removing the fourth-degree coefficient does not make the coordinate origin a root. -/
theorem depressed_quintic_origin_not_root :
    (selmerCoefficients : Coefficients ℚ).a4 = 0 ∧
      value (selmerCoefficients : Coefficients ℚ) 0 ≠ 0 := by
  norm_num [selmerCoefficients, value]

/-- Sharing a vanishing root does not make ordinary polynomial composition preserve that root. -/
theorem selmer_composition_not_root {R : Type*} [CommRing R] [Nontrivial R]
    (r : R) (hr : r ^ 5 - r - 1 = 0) :
    (r ^ 5 - r - 1) ^ 5 - (r ^ 5 - r - 1) - 1 ≠ 0 := by
  norm_num [hr]

section SignedObservation

variable {R : Type*} [Field R] [CharZero R]

/-- Even observation about a center, with both reflected values retained before averaging. -/
def evenPart (f : R → R) (r t : R) : R := (f (r + t) + f (r - t)) / 2

/-- Odd observation about a center; by itself it discards even information. -/
def oddPart (f : R → R) (r t : R) : R := (f (r + t) - f (r - t)) / 2

/-- Retaining both signed parts reconstructs the original value exactly. -/
theorem even_add_odd (f : R → R) (r t : R) :
    evenPart f r t + oddPart f r t = f (r + t) := by
  dsimp [evenPart, oddPart]
  ring

/-- The first rational-coefficient quintic in the information-loss witness. -/
def oddExample (t : R) : R := t ^ 5 + t

/-- The second witness changes only the rational constant term. -/
def shiftedOddExample (t : R) : R := t ^ 5 + t + 2

omit [CharZero R] in
/-- The two observation witnesses are evaluations of actual polynomials of exact degree five. -/
theorem odd_examples_are_quintics :
    ∃ p q : R[X], p.natDegree = 5 ∧ q.natDegree = 5 ∧
      (∀ t : R, p.eval t = oddExample t) ∧
      (∀ t : R, q.eval t = shiftedOddExample t) := by
  refine ⟨polynomial ⟨0, 0, 0, 1, 0⟩, polynomial ⟨0, 0, 0, 1, 2⟩,
    polynomial_natDegree _, polynomial_natDegree _, ?_, ?_⟩
  · intro t
    simp [value, oddExample]
  · intro t
    simp [value, shiftedOddExample]

/-- The two quintics have identical odd observations at every displacement. -/
theorem odd_examples_same_observation (t : R) :
    oddPart oddExample 0 t = oddPart shiftedOddExample 0 t := by
  dsimp [oddPart, oddExample, shiftedOddExample]
  ring

/-- The observation equality holds as an equality of the complete observed functions. -/
theorem odd_examples_same_profile :
    oddPart (oddExample : R → R) 0 = oddPart shiftedOddExample 0 := by
  funext t
  exact odd_examples_same_observation t

/-- The first quintic has zero as a root and the second does not. -/
theorem odd_examples_different_zero_roots :
    (oddExample (0 : R) = 0) ∧ shiftedOddExample (0 : R) ≠ 0 := by
  norm_num [oddExample, shiftedOddExample]

/-- The second quintic has `-1` as a root and the first does not. -/
theorem odd_examples_different_neg_one_roots :
    shiftedOddExample (-1 : R) = 0 ∧ oddExample (-1 : R) ≠ 0 := by
  norm_num [oddExample, shiftedOddExample]

/-- No decoder of the odd profile alone can decide the zero-root predicate even on this pair.
Proof: identical inputs would have to give opposite truth values. -/
theorem no_odd_profile_zero_root_decoder :
    ¬ ∃ D : (R → R) → Prop,
      (D (oddPart oddExample 0) ↔ oddExample (0 : R) = 0) ∧
      (D (oddPart shiftedOddExample 0) ↔ shiftedOddExample (0 : R) = 0) := by
  rintro ⟨D, h₀, h₂⟩
  have hd : D (oddPart (oddExample : R → R) 0) :=
    h₀.mpr odd_examples_different_zero_roots.1
  rw [odd_examples_same_profile] at hd
  exact odd_examples_different_zero_roots.2 (h₂.mp hd)

end SignedObservation

/-- The first witness is strictly increasing on the real line. -/
theorem oddExample_strictMono : StrictMono (oddExample : ℝ → ℝ) := by
  intro x y hxy
  exact add_lt_add ((show Odd (5 : ℕ) by decide).strictMono_pow hxy) hxy

/-- Adding the retained constant preserves strict increase of the second witness. -/
theorem shiftedOddExample_strictMono : StrictMono (shiftedOddExample : ℝ → ℝ) := by
  intro x y hxy
  simpa [shiftedOddExample, oddExample, add_comm] using
    add_lt_add_right (oddExample_strictMono hxy) 2

/-- The first example has exactly one real root, namely zero. -/
theorem oddExample_real_root_iff (t : ℝ) : oddExample t = 0 ↔ t = 0 := by
  have hzero : oddExample (0 : ℝ) = 0 := by norm_num [oddExample]
  constructor
  · intro h
    exact oddExample_strictMono.injective (h.trans hzero.symm)
  · rintro rfl
    exact hzero

/-- The second example has exactly one real root, namely `-1`. -/
theorem shiftedOddExample_real_root_iff (t : ℝ) :
    shiftedOddExample t = 0 ↔ t = -1 := by
  have hneg : shiftedOddExample (-1 : ℝ) = 0 := by norm_num [shiftedOddExample]
  constructor
  · intro h
    exact shiftedOddExample_strictMono.injective (h.trans hneg.symm)
  · rintro rfl
    exact hneg

end GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic
