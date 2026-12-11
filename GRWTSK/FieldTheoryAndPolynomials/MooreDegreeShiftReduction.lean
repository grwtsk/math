import Mathlib.Algebra.BigOperators.Ring.List
import Mathlib.Algebra.CharP.Two
import Mathlib.Tactic.Ring

/-!
# Orbit products on binary combinations

The listed subset sums retain multiplicities when the generators are dependent.
The additive recurrence therefore works before any independence test. In the
companion reduction the ring is a polynomial ring in characteristic two.
-/

namespace GRWTSK.FieldTheoryAndPolynomials.MooreDegreeShiftReduction

variable {R : Type*} [CommSemiring R] [CharP R 2]

/-- One listed value for each binary choice of generators, including the empty choice. -/
def subsetSums : List R → List R
  | [] => [0]
  | a :: w => subsetSums w ++ (subsetSums w).map (a + ·)

/-- Values of all choices using at least one generator. -/
def nonemptySums : List R → List R
  | [] => []
  | a :: w => nonemptySums w ++ (subsetSums w).map (a + ·)

/-- Evaluation of the additive subspace polynomial by its quadratic recurrence. -/
def orbitEval : List R → R → R
  | [], x => x
  | a :: w, x => orbitEval w x ^ 2 + orbitEval w a * orbitEval w x

theorem orbitEval_add (w : List R) (x y : R) :
    orbitEval w (x + y) = orbitEval w x + orbitEval w y := by
  induction w with
  | nil => rfl
  | cons a w ih =>
    simp only [orbitEval, ih, CharTwo.add_sq, mul_add]
    ac_rfl

/-- The recurrence computes exactly the product over all binary translates. -/
theorem orbitEval_eq_prod (w : List R) (x : R) :
    orbitEval w x = ((subsetSums w).map (x + ·)).prod := by
  induction w generalizing x with
  | nil => simp [orbitEval, subsetSums]
  | cons a w ih =>
    simp only [subsetSums, List.map_append, List.prod_append, List.map_map]
    have heq : (fun z : R => x + z) ∘ (fun z => a + z) = ((x + a) + ·) := by
      funext z
      exact (add_assoc x a z).symm
    rw [heq, ← ih, ← ih, orbitEval_add]
    simp only [orbitEval]
    ring

/-- Product of successive pivots of the subspace-polynomial recurrence. -/
def pivotProduct : List R → R
  | [] => 1
  | a :: w => pivotProduct w * orbitEval w a

theorem pivotProduct_eq_prod (w : List R) :
    pivotProduct w = (nonemptySums w).prod := by
  induction w with
  | nil => rfl
  | cons a w ih => simp only [pivotProduct, nonemptySums, ih, orbitEval_eq_prod, List.prod_append]

/-- Over a domain the pivots detect any vanishing nonempty binary combination. -/
theorem pivotProduct_eq_zero_iff [Nontrivial R] [NoZeroDivisors R] (w : List R) :
    pivotProduct w = 0 ↔ (0 : R) ∈ nonemptySums w := by
  rw [pivotProduct_eq_prod, List.prod_eq_zero_iff]

end GRWTSK.FieldTheoryAndPolynomials.MooreDegreeShiftReduction
