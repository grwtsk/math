/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootField
import GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic

/-!
# Quartic reduction at the constructed unknown root

This module connects the quotient construction to the explicit quintic
factorizations. It transports rational coefficients to `AdjoinRoot`, derives
the root equation from the defining quotient relation, and then applies the
synthetic and centered identities. No root equation is introduced as a premise.

Irreducibility is explicit where a field or the degree-four consequences in
that field are asserted. The factorization identities themselves hold in the
quotient algebra without this additional hypothesis. This does not construct
a radical formula over the original rational field.

Exact statement provenance and the observed verification scope are recorded
in `RetainedRootReduction.md`.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.RetainedRootReduction

open Polynomial CenteredQuintic

/-- Retain an unknown root of the actual rational quintic coefficient record.
Source: the user's retained-root clarification; the existing `AdjoinRoot`
construction supplies the algebra instead of assuming an unknown numerical value. -/
abbrev RootAlgebra (a : Coefficients ℚ) := AdjoinRoot (polynomial a)

/-- The retained element is the canonical quotient image of the indeterminate.
Source: `RetainedRootField.root_relation`; no root-selection procedure is used. -/
def retainedRoot (a : Coefficients ℚ) : RootAlgebra a :=
  AdjoinRoot.root (polynomial a)

/-- Transport every rational coefficient into the constructed root algebra.
Source: scalar extension by its canonical rational algebra map. -/
def liftedCoefficients (a : Coefficients ℚ) : Coefficients (RootAlgebra a) where
  a4 := algebraMap ℚ (RootAlgebra a) a.a4
  a3 := algebraMap ℚ (RootAlgebra a) a.a3
  a2 := algebraMap ℚ (RootAlgebra a) a.a2
  a1 := algebraMap ℚ (RootAlgebra a) a.a1
  a0 := algebraMap ℚ (RootAlgebra a) a.a0

/-- The lifted record defines exactly the scalar extension of the original
polynomial. Proof: polynomial mapping preserves constants, sums, and powers. -/
theorem map_polynomial (a : Coefficients ℚ) :
    (polynomial a).map (algebraMap ℚ (RootAlgebra a)) =
      polynomial (liftedCoefficients a) := by
  simp only [polynomial, liftedCoefficients, Polynomial.map_add, Polynomial.map_mul,
    Polynomial.map_pow, Polynomial.map_C, Polynomial.map_X]

/-- The lifted scalar formula is evaluation of the original rational
polynomial in the root algebra. Proof: `map_polynomial` and `eval_map_algebraMap`. -/
theorem value_lifted_eq_aeval (a : Coefficients ℚ) (x : RootAlgebra a) :
    value (liftedCoefficients a) x = aeval x (polynomial a) := by
  rw [← eval_polynomial, ← map_polynomial, eval_map_algebraMap]

/-- The constructed retained root satisfies the lifted quintic equation.
Source: the actual defining quotient relation in `RetainedRootField`; the root
equation is proved here and is never an extra hypothesis of the reduction. -/
theorem retainedRoot_is_root (a : Coefficients ℚ) :
    value (liftedCoefficients a) (retainedRoot a) = 0 := by
  rw [value_lifted_eq_aeval]
  exact RetainedRootField.root_relation (polynomial a)

/-- Exact synthetic quartic reduction of the original rational polynomial
after scalar extension. Proof: supply the derived root equation to
`CenteredQuintic.factor_of_root`, then identify the mapped polynomial. -/
theorem synthetic_factorization (a : Coefficients ℚ) :
    (polynomial a).map (algebraMap ℚ (RootAlgebra a)) =
      (X - C (retainedRoot a)) *
        syntheticQuartic (liftedCoefficients a) (retainedRoot a) := by
  rw [map_polynomial]
  exact factor_of_root (liftedCoefficients a) (retainedRoot a)
    (retainedRoot_is_root a)

/-- Exact displacement factorization at the constructed root. The left side
evaluates the original rational polynomial at `r+t`; proof: transfer evaluation
and apply the centered identity with the derived root equation. -/
theorem centered_factorization (a : Coefficients ℚ) (t : RootAlgebra a) :
    aeval (retainedRoot a + t) (polynomial a) =
      t * (centeredQuartic (liftedCoefficients a) (retainedRoot a)).eval t := by
  rw [← value_lifted_eq_aeval]
  exact centered_factor_of_root (liftedCoefficients a) (retainedRoot a)
    (retainedRoot_is_root a) t

/-- Irreducibility makes this particular constructed root algebra a field.
Source: `RetainedRootField.quotient_isField`; irreducibility is not inferred
from the quintic's degree or from the existence of its quotient generator. -/
theorem rootAlgebra_isField (a : Coefficients ℚ)
    (hirr : Irreducible (polynomial a)) : IsField (RootAlgebra a) :=
  RetainedRootField.quotient_isField (polynomial a) hirr

/-- The exact synthetic quotient remains monic in the constructed algebra.
Source: `CenteredQuintic.syntheticQuartic_monic`, instantiated with the lifted
coefficients and the constructed root. -/
theorem synthetic_quartic_monic (a : Coefficients ℚ) :
    (syntheticQuartic (liftedCoefficients a) (retainedRoot a)).Monic :=
  syntheticQuartic_monic (liftedCoefficients a) (retainedRoot a)

/-- In the irreducible root field, the exact synthetic quotient has degree
four. Proof: irreducibility supplies a nontrivial field, and the existing
monic quartic degree calculation applies in that field. -/
theorem synthetic_quartic_natDegree (a : Coefficients ℚ)
    (hirr : Irreducible (polynomial a)) :
    (syntheticQuartic (liftedCoefficients a) (retainedRoot a)).natDegree = 4 := by
  let : Fact (Irreducible (polynomial a)) := ⟨hirr⟩
  exact syntheticQuartic_natDegree (liftedCoefficients a) (retainedRoot a)

/-- The displacement quotient also has degree four in the irreducible root
field. Source: the same derived field instance and the existing centered
quartic degree theorem; no other roots are assumed to lie in that field. -/
theorem centered_quartic_natDegree (a : Coefficients ℚ)
    (hirr : Irreducible (polynomial a)) :
    (centeredQuartic (liftedCoefficients a) (retainedRoot a)).natDegree = 4 := by
  let : Fact (Irreducible (polynomial a)) := ⟨hirr⟩
  exact centeredQuartic_natDegree (liftedCoefficients a) (retainedRoot a)

end GRWTSK.FieldTheoryAndPolynomials.RetainedRootReduction
