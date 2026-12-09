/-
Copyright (c) 2026 grwtsk contributors. MIT.
Local attribution: grwtsk contributors.
-/
import Mathlib.Algebra.Group.End
import Mathlib.Algebra.Group.Submonoid.Defs
import Mathlib.Tactic.Ring

/-!
# Composition preserving a retained center

The conversation finally identifies the center as one unknown root. Once that
root is retained as a parameter, maps fixing it can be composed exactly. Merely
having the same zero is a different condition and is not composition-closed.

The primary proof is substitution in `c + (x-c) * A (x-c)`. A separate monomial
calculation proves that two fifth-power centered maps compose to exponent 25.
These are function identities; no polynomial degree bound is assumed.

Source correspondence, analytic proofs, and exact evidence are recorded in
`CenteredComposition.md`. The speaker clarified that "w" means "with" and
smoothness refers to a Kakeya result. These composition identities use no
Kakeya analytic estimate.
-/

set_option autoImplicit false

namespace GRWTSK.FieldTheoryAndPolynomials.CenteredComposition

universe u

/-- The maps fixing a specified center form a submonoid of all endomaps.
Source: conversation, retained-center composition; proof: identity fixes the
center, and composition of two fixing maps fixes it. -/
def fixingMaps {α : Type u} (c : α) : Submonoid (Function.End α) where
  carrier := {f | f c = c}
  one_mem' := rfl
  mul_mem' := by
    intro f g hf hg
    change f (g c) = c
    rw [hg, hf]

/-- Membership records an actual fixed point, not only a common zero.
Source: definition of `fixingMaps`; proof by definitional equality. -/
theorem mem_fixingMaps_iff {α : Type u} (c : α) (f : Function.End α) :
    f ∈ fixingMaps c ↔ f c = c := Iff.rfl

section Ring

variable {R : Type u} [CommRing R]

/-- Centered maps with a supplied coefficient function. The center can be an
unevaluated algebraic element of the coefficient ring. -/
def centered (c : R) (A : R → R) (x : R) : R :=
  c + (x - c) * A (x - c)

/-- Every displayed centered map fixes its center.
Source: the displayed centered-map formula; substitute `x=c`. -/
theorem centered_fixes (c : R) (A : R → R) : centered c A c = c := by
  simp [centered]

/-- The displayed maps belong to the actual fixed-point submonoid.
Source: `centered_fixes`; no inverse or polynomial degree claim is made. -/
theorem centered_mem_fixingMaps (c : R) (A : R → R) :
    centered c A ∈ fixingMaps c := centered_fixes c A

/-- Translation exposes the displacement from the retained center.
Source: derived displacement coordinates `t=x-r`; ring cancellation. -/
theorem centered_translate (c t : R) (A : R → R) :
    centered c A (c + t) = c + t * A t := by
  simp [centered]

/-- The constant-one coefficient gives the identity map.
Source: centered-map formula; ring cancellation. -/
theorem centered_one (c : R) : centered c (fun _ => 1) = id := by
  funext x
  simp [centered]

/-- Exact composition law with the same retained center.
Source: conversation's composition requirement; direct substitution and
associativity of multiplication. This statement imposes no degree cap. -/
theorem centered_comp (c : R) (A B : R → R) :
    centered c A ∘ centered c B =
      centered c (fun t => B t * A (t * B t)) := by
  funext x
  simp only [Function.comp_apply, centered]
  have h : c + (x - c) * B (x - c) - c = (x - c) * B (x - c) := by ring
  rw [h]
  ring

/-- A centered monomial map; positive exponents fix the center. -/
def powerMap (c : R) (n : ℕ) (x : R) : R := c + (x - c) ^ n

/-- Positive centered powers fix the center.
Source: substitution and `0^(n+1)=0`; exponent zero is excluded explicitly. -/
theorem powerMap_fixes (c : R) (n : ℕ) : powerMap c (n + 1) c = c := by
  simp [powerMap]

/-- Composition multiplies exponents while retaining the center.
Source: the power law; retaining a center does not truncate composed powers.
This theorem asserts a function identity, not a polynomial degree calculation. -/
theorem powerMap_comp (c : R) (m n : ℕ) :
    powerMap c m ∘ powerMap c n = powerMap c (n * m) := by
  funext x
  simp [powerMap, Function.comp_apply, pow_mul]

/-- Two centered fifth-power maps compose to the centered 25th power.
Source: `powerMap_comp`, specialized without any asymptotic assertion. -/
theorem fifth_power_comp (c : R) :
    powerMap c 5 ∘ powerMap c 5 = powerMap c 25 := by
  simpa using powerMap_comp c 5 5

/-- A concrete quintic used as a derived example, as a function. -/
def selmerFive (x : R) : R := x ^ 5 - x - 1

/-- Sharing a zero does not make maps closed under composition.
Source: exact hostile check `P(P(r))=P(0)=-1` for any retained root of
`P(X)=X^5-X-1`. This has an actual root in the root field formalized separately. -/
theorem selmerFive_comp_at_root (r : R) (hr : selmerFive r = 0) :
    selmerFive (selmerFive r) = -1 := by
  rw [hr]
  simp [selmerFive]

/-- Over a nontrivial coefficient ring the preceding value is not zero.
Source: `selmerFive_comp_at_root`; this distinguishes a zero from a fixed point. -/
theorem selmerFive_comp_not_zero [Nontrivial R] (r : R)
    (hr : selmerFive r = 0) : selmerFive (selmerFive r) ≠ 0 := by
  rw [selmerFive_comp_at_root r hr]
  simp

end Ring

end GRWTSK.FieldTheoryAndPolynomials.CenteredComposition
