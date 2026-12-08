/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.AlgebraicGeometry.EllipticCurve.Affine.Point
import Mathlib.NumberTheory.LegendreSymbol.QuadraticChar.Basic
import Mathlib.Tactic.Convert
import Mathlib.Tactic.Ring

/-!
# Point counts of odd cubic models over fields of order three modulo four

For an odd right-hand side, the quadratic-character sum changes sign under
negation. Applied to the smooth cubic y² = x³ + a x with a ≠ 0, this computes
the good Euler trace from its actual point set. The point-count identity
also holds for a = 0, when the elliptic interpretation is unavailable.
See the adjacent mathematical argument for the modular form of level 32.
-/

namespace GRWTSK.NumberTheory.InertCMPointCount

open scoped BigOperators

variable {F : Type*} [Field F] [Fintype F] [DecidableEq F]

/-- Count the affine solutions of y² = g(x) and one point at infinity.
For a short Weierstrass cubic this is its projective point count. -/
def pointCount (g : F → F) : ℕ :=
  1 + (Finset.univ.filter fun xy : F × F => xy.2 ^ 2 = g xy.1).card

/-- The fibers over x have size 1 + χ(g(x)), including a singleton over a root. -/
theorem pointCount_eq_character_sum (g : F → F) (h : ringChar F ≠ 2) :
    (pointCount g : ℤ) = 1 + Fintype.card F + ∑ x, quadraticChar F (g x) := by
  classical
  have fiber (x : F) :
      (∑ y : F, if y ^ 2 = g x then (1 : ℤ) else 0) = quadraticChar F (g x) + 1 := by
    convert quadraticChar_card_sqrts h (g x) using 1
    simp only [Set.toFinset_ofPred, Finset.card_filter, Nat.cast_sum, Nat.cast_ite,
      Nat.cast_one, Nat.cast_zero]
  unfold pointCount
  rw [Finset.card_filter, Nat.cast_add, Nat.cast_sum, Fintype.sum_prod_type]
  simp_rw [Nat.cast_ite, Nat.cast_one, Nat.cast_zero, fiber]
  simp [Finset.sum_add_distrib, add_comm, add_left_comm, add_assoc]

/-- When -1 is a nonsquare, negative inputs pair opposite quadratic characters. -/
theorem odd_character_sum_zero (g : F → F) (hg : ∀ x, g (-x) = -g x)
    (hcard : Fintype.card F % 4 = 3) : ∑ x, quadraticChar F (g x) = 0 := by
  have hneg : quadraticChar F (-1) = -1 :=
    quadraticChar_neg_one_iff_not_isSquare.mpr fun hs =>
      (FiniteField.isSquare_neg_one_iff.mp hs) hcard
  have paired (x : F) : quadraticChar F (g (-x)) = -quadraticChar F (g x) := by
    rw [hg, ← neg_one_mul (g x), map_mul, hneg, neg_one_mul]
  have reindex := Equiv.sum_comp (Equiv.neg F) (fun x => quadraticChar F (g x))
  simp only [Equiv.neg_apply, paired, Finset.sum_neg_distrib] at reindex
  omega

/-- For every odd cubic x³ + ax in the stated fields the literal projective
point count is q + 1. In the nonsingular cases the Frobenius trace is zero. -/
theorem cubic_pointCount (a : F) (hcard : Fintype.card F % 4 = 3) :
    pointCount (fun x : F => x ^ 3 + a * x) = Fintype.card F + 1 := by
  have hchar : ringChar F ≠ 2 := fun h =>
    one_ne_zero ((Nat.odd_of_mod_four_eq_three hcard).symm.trans
      (FiniteField.even_card_of_char_two h))
  have oddSum := odd_character_sum_zero (fun x : F => x ^ 3 + a * x) (by intro x; ring) hcard
  have count := pointCount_eq_character_sum (fun x : F => x ^ 3 + a * x) hchar
  rw [oddSum] at count
  omega

/-- The actual Weierstrass curve y² = x³ + ax over the residue field. -/
def shortModel (a : F) : WeierstrassCurve F := ⟨0, 0, 0, a, 0⟩

/-- Return the count to Mathlib's elliptic points, including the identity.
The nonzero discriminant ensures that each affine solution is nonsingular. -/
theorem card_shortModel_points (a : F) (ha : a ≠ 0)
    (hcard : Fintype.card F % 4 = 3) :
    Nat.card (shortModel a).toAffine.Point = Fintype.card F + 1 := by
  classical
  have htwo : (2 : F) ≠ 0 := Ring.two_ne_zero fun h =>
    one_ne_zero ((Nat.odd_of_mod_four_eq_three hcard).symm.trans
      (FiniteField.even_card_of_char_two h))
  have disc : (shortModel a).Δ = -(2 : F) ^ 6 * a ^ 3 := by
    simp [shortModel, WeierstrassCurve.Δ, WeierstrassCurve.b₂, WeierstrassCurve.b₄,
      WeierstrassCurve.b₆, WeierstrassCurve.b₈]
    ring
  have hΔ : (shortModel a).Δ ≠ 0 := disc ▸ mul_ne_zero (neg_ne_zero.mpr (pow_ne_zero 6 htwo))
    (pow_ne_zero 3 ha)
  let W := (shortModel a).toAffine
  have eqn (xy : F × F) : W.Nonsingular xy.1 xy.2 ↔ xy.2 ^ 2 = xy.1 ^ 3 + a * xy.1 := by
    rw [← W.equation_iff_nonsingular_of_Δ_ne_zero hΔ, WeierstrassCurve.Affine.equation_iff]
    simp [W, shortModel]
  let e : W.Point ≃ Option {xy : F × F // xy.2 ^ 2 = xy.1 ^ 3 + a * xy.1} :=
    (WeierstrassCurve.Affine.nonsingularPointEquiv W).trans (Equiv.subtypeEquivRight eqn).optionCongr
  calc
    Nat.card W.Point = _ := Nat.card_congr e
    _ = pointCount (fun x => x ^ 3 + a * x) := by
      simp [Nat.card_eq_fintype_card, Fintype.card_subtype, pointCount, add_comm]
    _ = _ := cubic_pointCount a hcard

end GRWTSK.NumberTheory.InertCMPointCount
