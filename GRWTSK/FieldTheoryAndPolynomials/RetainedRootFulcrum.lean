/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootReduction
import GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle
import Mathlib.Analysis.Complex.Polynomial.Basic

/-!
# A retained quintic root as a fixed geometric fulcrum

The rational quintic is transported coefficientwise into the complex plane.
The fundamental theorem of algebra supplies an actual complex root, and the
universal property of `AdjoinRoot` realizes the formal retained root at that
point. The centered quartic identity then holds in every complex direction.

This identifies the retained root with the geometric pivot; it does not
identify Euclidean rotations with Galois automorphisms or assert analytic
smoothing estimates. The exact provenance is in `RetainedRootFulcrum.md`.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum

open Polynomial CenteredQuintic GRWTSK.ConvexAndDiscreteGeometry

/-- F1. The original rational quintic coefficients viewed in the complex plane.
Source: scalar extension through the canonical rational algebra map. -/
def complexCoefficients (a : Coefficients ℚ) : Coefficients ℂ where
  a4 := algebraMap ℚ ℂ a.a4
  a3 := algebraMap ℚ ℂ a.a3
  a2 := algebraMap ℚ ℂ a.a2
  a1 := algebraMap ℚ ℂ a.a1
  a0 := algebraMap ℚ ℂ a.a0

/-- F2. The complex coefficient record is exactly the original polynomial
after scalar extension, not an independently chosen quintic. -/
theorem map_polynomial (a : Coefficients ℚ) :
    (polynomial a).map (algebraMap ℚ ℂ) = polynomial (complexCoefficients a) := by
  simp only [polynomial, complexCoefficients, Polynomial.map_add, Polynomial.map_mul,
    Polynomial.map_pow, Polynomial.map_C, Polynomial.map_X]

/-- F3. The explicit complex scalar formula evaluates the original rational
polynomial, using the coefficient transport in F2. -/
theorem value_complex_eq_aeval (a : Coefficients ℚ) (z : ℂ) :
    value (complexCoefficients a) z = aeval z (polynomial a) := by
  rw [← eval_polynomial, ← map_polynomial, eval_map_algebraMap]

/-- F4. An actual complex root exists by the fundamental theorem of algebra.
The quintic degree, rather than a new root premise, supplies nonconstancy. -/
theorem exists_complex_root (a : Coefficients ℚ) :
    ∃ r : ℂ, aeval r (polynomial a) = 0 := by
  apply IsAlgClosed.exists_aeval_eq_zero ℂ (polynomial a)
  intro h
  have hn := Polynomial.natDegree_eq_of_degree_eq_some h
  simp at hn

/-- F5. Choose one of the existing complex roots without a numerical or
radical formula. This choice does not assume uniqueness of the root. -/
def selectedRoot (a : Coefficients ℚ) : ℂ :=
  Classical.choose (exists_complex_root a)

/-- F6. The selected root equation is a consequence of F4. -/
theorem selectedRoot_is_root (a : Coefficients ℚ) :
    aeval (selectedRoot a) (polynomial a) = 0 :=
  Classical.choose_spec (exists_complex_root a)

/-- F7. A supplied actual root realizes the quotient algebra in the complex
plane. Source: the universal property `AdjoinRoot.liftAlgHom`. -/
def realizationAt (a : Coefficients ℚ) (r : ℂ)
    (hr : aeval r (polynomial a) = 0) :
    RetainedRootReduction.RootAlgebra a →ₐ[ℚ] ℂ :=
  AdjoinRoot.liftAlgHom (polynomial a) (Algebra.ofId ℚ ℂ) r hr

/-- F8. The realization sends the formal retained generator to the actual
root supplied in its construction. -/
theorem realizationAt_root (a : Coefficients ℚ) (r : ℂ)
    (hr : aeval r (polynomial a) = 0) :
    realizationAt a r hr (RetainedRootReduction.retainedRoot a) = r := by
  exact AdjoinRoot.liftAlgHom_root (polynomial a) (Algebra.ofId ℚ ℂ) r hr

/-- F9. For an irreducible quintic, the realization loses no root-field
element: a field homomorphism into the complex numbers is injective. -/
theorem realizationAt_injective (a : Coefficients ℚ) (r : ℂ)
    (hr : aeval r (polynomial a) = 0) (hirr : Irreducible (polynomial a)) :
    Function.Injective (realizationAt a r hr) := by
  let : Fact (Irreducible (polynomial a)) := ⟨hirr⟩
  exact (realizationAt a r hr).toRingHom.injective

/-- F10. Realize the formal quotient at the complex root whose existence was
proved in F4. No root equation is a premise of this selected realization. -/
def realization (a : Coefficients ℚ) :
    RetainedRootReduction.RootAlgebra a →ₐ[ℚ] ℂ :=
  realizationAt a (selectedRoot a) (selectedRoot_is_root a)

/-- F11. The geometric fulcrum is the image of the same retained quotient
generator used in the algebraic construction. -/
def fulcrum (a : Coefficients ℚ) : ℂ :=
  realization a (RetainedRootReduction.retainedRoot a)

/-- F12. The realized generator is the selected actual complex root. -/
theorem fulcrum_eq_selectedRoot (a : Coefficients ℚ) :
    fulcrum a = selectedRoot a :=
  realizationAt_root a (selectedRoot a) (selectedRoot_is_root a)

/-- F13. The original polynomial vanishes at the fulcrum by transporting
the defining quotient relation through the algebra homomorphism. -/
theorem fulcrum_is_root (a : Coefficients ℚ) :
    aeval (fulcrum a) (polynomial a) = 0 := by
  rw [fulcrum, Polynomial.aeval_algHom_apply]
  change realization a (aeval (AdjoinRoot.root (polynomial a)) (polynomial a)) = 0
  rw [RetainedRootField.root_relation, map_zero]

/-- F14. Irreducibility makes the selected complex realization faithful.
The result is conditional on irreducibility; existence of a root is not. -/
theorem realization_injective (a : Coefficients ℚ)
    (hirr : Irreducible (polynomial a)) : Function.Injective (realization a) :=
  realizationAt_injective a (selectedRoot a) (selectedRoot_is_root a) hirr

/-- F15. Centering the original rational polynomial at the actual geometric
fulcrum gives an exact quartic for every complex displacement. The root
equation is supplied by F13, not by a new hypothesis. -/
theorem centered_factorization (a : Coefficients ℚ) (z : ℂ) :
    aeval (fulcrum a + z) (polynomial a) =
      z * (centeredQuartic (complexCoefficients a) (fulcrum a)).eval z := by
  rw [← value_complex_eq_aeval]
  apply centered_factor_of_root
  rw [value_complex_eq_aeval]
  exact fulcrum_is_root a

/-- F16. The displacement polynomial has exact degree four, including after
the formal root has been realized as the complex fulcrum. -/
theorem centered_quartic_natDegree (a : Coefficients ℚ) :
    (centeredQuartic (complexCoefficients a) (fulcrum a)).natDegree = 4 :=
  centeredQuartic_natDegree (complexCoefficients a) (fulcrum a)

/-- F17. The actual needle parameterization evaluates the original quintic
as signed displacement times the same centered quartic. This identity holds
for every direction; unit norm is needed only for geometric length statements. -/
theorem directional_factorization (a : Coefficients ℚ) (u : ℂ) (t : ℝ) :
    aeval (FixedFulcrumNeedle.point (fulcrum a) u t) (polynomial a) =
      ((t : ℂ) * u) *
        (centeredQuartic (complexCoefficients a) (fulcrum a)).eval ((t : ℂ) * u) :=
  centered_factorization a ((t : ℂ) * u)

/-- F18. In a unit direction, a point on the needle is a quintic root exactly
when it is the fulcrum or its displacement solves the centered quartic.
Source: F17 and the absence of zero divisors in the complex field. -/
theorem directional_zero_iff (a : Coefficients ℚ) (u : ℂ) (hu : ‖u‖ = 1) (t : ℝ) :
    aeval (FixedFulcrumNeedle.point (fulcrum a) u t) (polynomial a) = 0 ↔
      t = 0 ∨
        (centeredQuartic (complexCoefficients a) (fulcrum a)).eval ((t : ℂ) * u) = 0 := by
  have hu0 : u ≠ 0 := by
    intro h
    simp [h] at hu
  rw [directional_factorization, mul_eq_zero]
  simp [mul_eq_zero, hu0]

/-- F19. Parameter zero is the realized retained root in every direction.
Source: the fixed-fulcrum geometric definition, specialized to F11. -/
theorem fulcrum_point_zero (a : Coefficients ℚ) (u : ℂ) :
    FixedFulcrumNeedle.point (fulcrum a) u 0 = fulcrum a :=
  FixedFulcrumNeedle.point_zero (fulcrum a) u

/-- F20. The original rational polynomial vanishes at parameter zero on
every such needle; this uses the transported quotient relation from F13. -/
theorem polynomial_at_parameter_zero (a : Coefficients ℚ) (u : ℂ) :
    aeval (FixedFulcrumNeedle.point (fulcrum a) u 0) (polynomial a) = 0 := by
  rw [fulcrum_point_zero]
  exact fulcrum_is_root a

/-- F21. When its relative position is in `[0,1]`, the retained root lies on
the needle itself. Source: the geometric parameter-zero membership theorem. -/
theorem fulcrum_on_needle (a : Coefficients ℚ) (u : ℂ) (b : ℝ)
    (hb0 : 0 ≤ b) (hb1 : b ≤ 1) :
    fulcrum a ∈ FixedFulcrumNeedle.needle (fulcrum a) u b :=
  FixedFulcrumNeedle.fulcrum_mem_needle (fulcrum a) u b hb0 hb1

/-- F22. Sweeping all unit directions about the actual retained root gives
the precise closed disk. This is a fixed-pivot geometric consequence; it
does not identify rotations with the root-field automorphisms. -/
theorem root_sweep_eq_closedBall (a : Coefficients ℚ) (b : ℝ)
    (hb0 : 0 ≤ b) (hb1 : b ≤ 1) :
    FixedFulcrumNeedle.sweep (fulcrum a) b =
      Metric.closedBall (fulcrum a) (max b (1-b)) :=
  FixedFulcrumNeedle.sweep_eq_closedBall (fulcrum a) b hb0 hb1

end GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum
