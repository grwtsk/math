import Mathlib.Logic.Equiv.Sum
import Mathlib.SetTheory.Cardinal.Finite
import Lean.Elab.Tactic.Omega

/-!
# The factor-pair involution for OEIS A257008

Local source attribution: grwtsk contributors. For a positive integer n, take
u + v = n and an ordered factorization h * j = u * v + 1. Interchanging the
pairs exchanges the two complementary comparisons. This supplies the integer
pairing step in the divisor-sum formula proposed at https://oeis.org/A257008.
The translation between these tuples and the reduced quadratic forms is a separate
part of the argument.

Status: manually authored source candidate; Lean elaboration, kernel checking
and transitive axiom auditing have not been run on this file.
-/

namespace GRWTSK.NumberTheory.A257008

/-- The two strict comparisons cannot both hold, since the product would be
at least (u + 1)(v + 1). They cannot both fail, since it would be at most uv. -/
theorem first_lt_iff_second_le {u v h j : ℕ}
    (hpos : 0 < u + v) (hprod : h * j = u * v + 1) : u < h ↔ j ≤ v := by
  constructor
  · intro hu
    by_contra hj
    have hlarge : (u + 1) * (v + 1) ≤ h * j :=
      Nat.mul_le_mul (by omega) (by omega)
    rw [hprod] at hlarge
    simp only [Nat.add_mul, Nat.mul_add, Nat.one_mul, Nat.mul_one] at hlarge
    omega
  · intro hj
    by_contra hu
    have hsmall : h * j ≤ u * v := Nat.mul_le_mul (by omega) hj
    omega

/-- Natural-number data with both sum and product held fixed. -/
structure FactorTuple (n : ℕ) where
  u : ℕ
  v : ℕ
  h : ℕ
  j : ℕ
  sum_eq : u + v = n
  product_eq : h * j = u * v + 1

namespace FactorTuple

variable {n : ℕ}

def swap (x : FactorTuple n) : FactorTuple n where
  u := x.v
  v := x.u
  h := x.j
  j := x.h
  sum_eq := (Nat.add_comm _ _).trans x.sum_eq
  product_eq := by simpa only [Nat.mul_comm] using x.product_eq

@[simp] theorem swap_swap (x : FactorTuple n) : x.swap.swap = x := by
  cases x
  rfl

def Selected (x : FactorTuple n) : Prop := x.u < x.h

theorem selected_swap_iff (hn : 0 < n) (x : FactorTuple n) :
    Selected x.swap ↔ ¬ Selected x := by
  have hpos : 0 < x.u + x.v := x.sum_eq.symm ▸ hn
  have hcmp := first_lt_iff_second_le hpos x.product_eq
  change x.v < x.j ↔ ¬ x.u < x.h
  constructor
  · intro hv hu
    exact (Nat.not_lt_of_ge (hcmp.mp hu)) hv
  · intro hu
    exact Nat.lt_of_not_ge (fun hle => hu (hcmp.mpr hle))

/-- Each selected record is paired with exactly one unselected record. -/
def selectedEquivComplement (hn : 0 < n) :
    {x : FactorTuple n // Selected x} ≃ {x : FactorTuple n // ¬ Selected x} where
  toFun x := ⟨x.val.swap, fun hs => ((selected_swap_iff hn x.val).mp hs) x.property⟩
  invFun x := ⟨x.val.swap, (selected_swap_iff hn x.val).mpr x.property⟩
  left_inv x := Subtype.ext (swap_swap x.val)
  right_inv x := Subtype.ext (swap_swap x.val)

/-- The finite tuple count is twice the count with u < h. -/
theorem card_eq_twice_selected [Finite (FactorTuple n)] (hn : 0 < n) :
    Nat.card (FactorTuple n) = 2 * Nat.card {x : FactorTuple n // Selected x} := by
  classical
  have he := Nat.card_congr (selectedEquivComplement hn)
  calc
    Nat.card (FactorTuple n) =
        Nat.card ({x : FactorTuple n // Selected x} ⊕ {x : FactorTuple n // ¬ Selected x}) :=
      (Nat.card_congr (Equiv.sumCompl (Selected (n := n)))).symm
    _ = Nat.card {x : FactorTuple n // Selected x} +
        Nat.card {x : FactorTuple n // ¬ Selected x} := Nat.card_sum
    _ = 2 * Nat.card {x : FactorTuple n // Selected x} := by rw [← he, two_mul]

end FactorTuple
end GRWTSK.NumberTheory.A257008
