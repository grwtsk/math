/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.TypedPolynomialDecomposition
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Data.Multiset.Sort
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Order.Basic

/-!
# Root-height profiles and a radial height preorder

The complete sorted profile retains every root-height occurrence, including
multiplicity. A separate real scalar is the maximum distance of an actual root
from a specified fulcrum, with value zero for the empty finite root multiset.
The scalar is a chosen ordering observable, not a complete polynomial code.
Its pullback order is a preorder: distinct polynomials can have the same height.

The scalar supplies the genuine root-height potential used by the external-port
forest network. Forest topology and allowed inter-forest passages are separate
structures. See `PolynomialRootHeight.md` for exact scope and provenance.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.PolynomialRootHeight

open Polynomial
open scoped NNReal

/-- H1. Sort the actual root heights without discarding multiplicities. -/
def profile (h : ℂ → ℝ) (f : ℂ[X]) : List ℝ := by
  classical
  exact (f.roots.map h).sort (· ≤ ·)

/-- H2. Forgetting the sorted order recovers the complete root-height multiset. -/
theorem profile_multiset (h : ℂ → ℝ) (f : ℂ[X]) :
    (profile h f : Multiset ℝ) = f.roots.map h := by
  classical
  exact Multiset.sort_eq _ _

/-- H3. The profile is ordered by nondecreasing height. -/
theorem profile_sorted (h : ℂ → ℝ) (f : ℂ[X]) :
    (profile h f).Pairwise (· ≤ ·) := by
  classical
  exact Multiset.pairwise_sort _ _

/-- H4. Each root occurrence contributes one profile entry. -/
theorem profile_length (h : ℂ → ℝ) (f : ℂ[X]) :
    (profile h f).length = f.natDegree := by
  classical
  simp only [profile, Multiset.length_sort, Multiset.card_map,
    IsAlgClosed.card_roots_eq_natDegree]

/-- H5. A height occurs exactly when it is the height of an actual root occurrence. -/
theorem mem_profile (h : ℂ → ℝ) (f : ℂ[X]) (y : ℝ) :
    y ∈ profile h f ↔ ∃ z ∈ f.roots, h z = y := by
  classical
  simp [profile, Multiset.mem_map]

/-- H6. The finite-profile convention for the zero polynomial is explicit. -/
@[simp] theorem profile_zero (h : ℂ → ℝ) : profile h 0 = [] := by
  simp [profile]

/-- H7. Constant polynomials have empty finite root-height profiles. -/
@[simp] theorem profile_constant (h : ℂ → ℝ) (a : ℂ) :
    profile h (C a) = [] := by
  simp [profile]

/-- H8. A linear factor has exactly its root's height as its profile. -/
@[simp] theorem profile_linear (h : ℂ → ℝ) (z : ℂ) :
    profile h (X - C z) = [h z] := by
  simp [profile]

/-- H9. A nonzero scalar preserves the whole root-height profile. -/
theorem profile_C_mul (h : ℂ → ℝ) (a : ℂ) (ha : a ≠ 0) (f : ℂ[X]) :
    profile h (C a * f) = profile h f := by
  simp only [profile, roots_C_mul _ ha]

/-- H10. The profile reads the actual roots of the preceding typed polynomial decoder. -/
theorem profile_typed {A : Type} (h : ℂ → ℝ) (e : A ≃ ℂ)
    (a : TypedPolynomialDecomposition.NonzeroCoefficient ℂ) (M : Multiset A) :
    profile h (TypedPolynomialDecomposition.typedEquiv e (some (a, M))) =
      (M.map (fun k => h (e k))).sort (· ≤ ·) := by
  classical
  simp only [profile, TypedPolynomialDecomposition.typedEquiv_roots,
    Multiset.map_map, Function.comp_def]

/-- H11. The full radial profile relative to a chosen fulcrum. -/
def radialProfile (c : ℂ) (f : ℂ[X]) : List ℝ := profile (fun z => ‖z - c‖) f

/-- H12. Nonnegative maximum actual root radius, with empty supremum zero. -/
def heightNN (c : ℂ) (f : ℂ[X]) : ℝ≥0 := by
  classical
  exact f.roots.toFinset.sup (fun z => ‖z - c‖₊)

/-- H13. The real root-height potential used by strictly increasing traversal. -/
def height (c : ℂ) (f : ℂ[X]) : ℝ := heightNN c f

/-- H14. Root height is nonnegative for every polynomial, including zero. -/
theorem height_nonneg (c : ℂ) (f : ℂ[X]) : 0 ≤ height c f :=
  (heightNN c f).property

/-- H15. The zero polynomial receives the explicit empty-profile height zero. -/
@[simp] theorem height_zero (c : ℂ) : height c 0 = 0 := by
  simp [height, heightNN]

/-- H16. Every constant polynomial has the empty-profile height zero. -/
@[simp] theorem height_constant (c a : ℂ) : height c (C a) = 0 := by
  simp [height, heightNN]

/-- H17. Degree-zero polynomials have the empty-profile height zero. -/
theorem height_natDegree_zero (c : ℂ) (f : ℂ[X]) (hf : f.natDegree = 0) :
    height c f = 0 := by
  have hr : f.roots = 0 := by
    apply Multiset.card_eq_zero.mp
    rw [IsAlgClosed.card_roots_eq_natDegree, hf]
  simp [height, heightNN, hr]

/-- H18. A single linear factor has its root's exact distance as height. -/
@[simp] theorem height_linear (c z : ℂ) : height c (X - C z) = ‖z - c‖ := by
  simp [height, heightNN]

/-- H19. Every actual root lies within the maximum root-height radius. -/
theorem root_le_height (c : ℂ) (f : ℂ[X]) (z : ℂ) (hz : z ∈ f.roots) :
    ‖z - c‖ ≤ height c f := by
  classical
  have h : ‖z - c‖₊ ≤ heightNN c f :=
    Finset.le_sup (f := fun z => ‖z - c‖₊) (Multiset.mem_toFinset.mpr hz)
  exact_mod_cast h

/-- H20. A proposed nonnegative radius bounds height exactly when it bounds every root. -/
theorem height_le_iff (c : ℂ) (f : ℂ[X]) (R : ℝ) (hR : 0 ≤ R) :
    height c f ≤ R ↔ ∀ z ∈ f.roots, ‖z - c‖ ≤ R := by
  constructor
  · intro h z hz
    exact (root_le_height c f z hz).trans h
  · intro h
    have hs : heightNN c f ≤ (⟨R, hR⟩ : ℝ≥0) := by
      classical
      apply Finset.sup_le
      intro z hz
      exact_mod_cast h z (Multiset.mem_toFinset.mp hz)
    exact_mod_cast hs

/-- H21. Every positive-degree polynomial attains its maximum at an actual root. -/
theorem exists_root_at_height (c : ℂ) (f : ℂ[X]) (hf : 0 < f.natDegree) :
    ∃ z ∈ f.roots, ‖z - c‖ = height c f := by
  classical
  have hn : f.roots.toFinset.Nonempty := by
    rw [Multiset.toFinset_nonempty]
    exact Multiset.card_pos.mp (by rwa [IsAlgClosed.card_roots_eq_natDegree])
  obtain ⟨z, hz, heq⟩ := Finset.exists_mem_eq_sup f.roots.toFinset hn
    (fun z => ‖z - c‖₊)
  refine ⟨z, Multiset.mem_toFinset.mp hz, ?_⟩
  exact congrArg (fun x : ℝ≥0 => (x : ℝ)) heq.symm

/-- H22. Multiplication by a nonzero scalar preserves the actual maximum root height. -/
theorem height_C_mul (c a : ℂ) (ha : a ≠ 0) (f : ℂ[X]) :
    height c (C a * f) = height c f := by
  simp only [height, heightNN, roots_C_mul _ ha]

/-- H23. Nonzero polynomial multiplication takes the larger of the two root heights. -/
theorem height_mul (c : ℂ) (f g : ℂ[X]) (hf : f ≠ 0) (hg : g ≠ 0) :
    height c (f * g) = max (height c f) (height c g) := by
  classical
  simp [height, heightNN, roots_mul (mul_ne_zero hf hg), Finset.sup_union]

/-- H24. Root-height comparison is a relation on the retained polynomials. -/
def HeightLE (c : ℂ) (f g : ℂ[X]) : Prop := height c f ≤ height c g

/-- H25. Strict root-height comparison uses the actual real-valued potential. -/
def HeightLT (c : ℂ) (f g : ℂ[X]) : Prop := height c f < height c g

/-- H26. Pull back the real order to a preorder without claiming antisymmetry. -/
abbrev heightPreorder (c : ℂ) : Preorder ℂ[X] := Preorder.lift (height c)

/-- H27. Root-height comparison is reflexive. -/
theorem heightLE_refl (c : ℂ) (f : ℂ[X]) : HeightLE c f f := le_rfl

/-- H28. Root-height comparison is transitive. -/
theorem heightLE_trans (c : ℂ) (f g k : ℂ[X])
    (hfg : HeightLE c f g) (hgk : HeightLE c g k) : HeightLE c f k :=
  hfg.trans hgk

/-- H29. Any two polynomials have comparable scalar root heights. -/
theorem heightLE_total (c : ℂ) (f g : ℂ[X]) : HeightLE c f g ∨ HeightLE c g f :=
  le_total (height c f) (height c g)

/-- H30. Comparison in both directions determines the height, not the polynomial. -/
theorem heightLE_antisymm_iff (c : ℂ) (f g : ℂ[X]) :
    HeightLE c f g ∧ HeightLE c g f ↔ height c f = height c g := by
  constructor
  · rintro ⟨hfg, hgf⟩
    exact le_antisymm hfg hgf
  · intro h
    exact ⟨h.le, h.ge⟩

/-- H31. Strict root-height comparison is irreflexive. -/
theorem heightLT_irrefl (c : ℂ) (f : ℂ[X]) : ¬HeightLT c f f := lt_irrefl _

/-- H32. Strict root-height comparison is transitive. -/
theorem heightLT_trans (c : ℂ) (f g k : ℂ[X])
    (hfg : HeightLT c f g) (hgk : HeightLT c g k) : HeightLT c f k :=
  hfg.trans hgk

/-- H33. Strict root-height ascent cannot be immediately reversed. -/
theorem heightLT_not_reverse (c : ℂ) (f g : ℂ[X]) (hfg : HeightLT c f g) :
    ¬HeightLT c g f := not_lt_of_ge hfg.le

/-- H34. Distinct constant polynomials demonstrate the genuine height ties. -/
theorem distinct_polynomials_same_height (c : ℂ) :
    ∃ f g : ℂ[X], f ≠ g ∧ height c f = height c g := by
  refine ⟨C 1, C 2, ?_, by simp only [height_constant]⟩
  intro h
  have h' := Polynomial.C_injective h
  norm_num at h'

end GRWTSK.FieldTheoryAndPolynomials.PolynomialRootHeight
