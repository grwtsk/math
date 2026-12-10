/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.StereographicCircle

/-!
# A lossless typed decomposition of the circle

The two open error arcs carry their complete signed real parameters. Two
separate boundary constructors retain the vanishing-error point `1` and the
point `-1` omitted by the finite stereographic chart. Explicit encoding and
decoding are inverse, yielding a type equivalence with the actual circle.

The branch tag alone is not a point encoding. No topology is put on the sum
type here, and its disjoint-sum topology is not asserted to be homeomorphic
to the circle. Exact reflection negates the full error parameter; it does
not identify adjacent continued-fraction errors of unequal magnitudes.
See `TypedCircleDecomposition.md` for the argument and provenance.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.TypedCircleDecomposition

open StereographicCircle
open scoped ComplexConjugate

/-- T1. The two boundary points are retained as distinct constructors. -/
inductive BoundaryPoint where
  | vanishing
  | antipode

/-- T2. The two open-arc branch labels; boundaries have no such label. -/
inductive Branch where
  | upper
  | lower

/-- T3. A point code retains the signed parameter on either open arc, or
the identity of its boundary point. Source: disjoint sign decomposition. -/
abbrev Code := ({e : ℝ // 0 < e} ⊕ {e : ℝ // e < 0}) ⊕ BoundaryPoint

/-- T4. The two-valued branch classifier returns `none` at boundaries. -/
def branch : Code → Option Branch
  | .inl (.inl _) => some .upper
  | .inl (.inr _) => some .lower
  | .inr _ => none

/-- T5. Finite real errors are classified with their full value retained. -/
def finiteCode (e : ℝ) : Code := by
  classical
  exact if hp : 0 < e then .inl (.inl ⟨e, hp⟩)
    else if hn : e < 0 then .inl (.inr ⟨e, hn⟩)
    else .inr .vanishing

/-- T6. Decoding each typed piece gives an actual unit-circle point. -/
def decode : Code → Circle
  | .inl (.inl e) =>
    ⟨direction e, mem_sphere_zero_iff_norm.mpr (direction_norm e)⟩
  | .inl (.inr e) =>
    ⟨direction e, mem_sphere_zero_iff_norm.mpr (direction_norm e)⟩
  | .inr .vanishing => 1
  | .inr .antipode => -1

/-- T7. Encoding uses the inverse chart after separately retaining its
omitted point. The inverse chart is used only in the other branch. -/
def encode (z : Circle) : Code := by
  classical
  exact if (z : ℂ) = -1 then .inr .antipode
    else finiteCode ((z : ℂ).im / (1 + (z : ℂ).re))

/-- T8. A positive error has the upper typed constructor. -/
theorem finiteCode_of_pos (e : ℝ) (he : 0 < e) :
    finiteCode e = .inl (.inl ⟨e, he⟩) := by
  simp [finiteCode, he]

/-- T9. A negative error has the lower typed constructor. -/
theorem finiteCode_of_neg (e : ℝ) (he : e < 0) :
    finiteCode e = .inl (.inr ⟨e, he⟩) := by
  simp [finiteCode, he, not_lt_of_ge (le_of_lt he)]

/-- T10. Zero error is the vanishing boundary, not an open-arc code. -/
@[simp] theorem finiteCode_zero : finiteCode 0 = .inr .vanishing := by
  simp [finiteCode]

/-- T11. Decoding a finite code recovers its exact stereographic point. -/
theorem decode_finiteCode (e : ℝ) :
    (decode (finiteCode e) : ℂ) = direction e := by
  rcases lt_trichotomy 0 e with hp | hz | hn
  · rw [finiteCode_of_pos e hp]
    rfl
  · subst e
    simp [decode]
  · rw [finiteCode_of_neg e hn]
    rfl

/-- T12. The upper branch tag characterizes strictly positive errors. -/
theorem branch_finiteCode_upper_iff (e : ℝ) :
    branch (finiteCode e) = some .upper ↔ 0 < e := by
  rcases lt_trichotomy 0 e with hp | hz | hn
  · simp [finiteCode_of_pos e hp, branch, hp]
  · subst e
    simp [branch]
  · simp [finiteCode_of_neg e hn, branch, not_lt_of_ge (le_of_lt hn)]

/-- T13. The lower branch tag characterizes strictly negative errors. -/
theorem branch_finiteCode_lower_iff (e : ℝ) :
    branch (finiteCode e) = some .lower ↔ e < 0 := by
  rcases lt_trichotomy 0 e with hp | hz | hn
  · simp [finiteCode_of_pos e hp, branch, not_lt_of_ge (le_of_lt hp)]
  · subst e
    simp [branch]
  · simp [finiteCode_of_neg e hn, branch, hn]

/-- T14. A finite error has no open-arc tag exactly when it is zero. -/
theorem branch_finiteCode_none_iff (e : ℝ) :
    branch (finiteCode e) = none ↔ e = 0 := by
  rcases lt_trichotomy 0 e with hp | hz | hn
  · simp [finiteCode_of_pos e hp, branch, ne_of_gt hp]
  · subst e
    simp [branch]
  · simp [finiteCode_of_neg e hn, branch, ne_of_lt hn]

/-- T15. The upper constructor decodes into the upper open semicircle. -/
theorem decode_upper_im_pos (e : {e : ℝ // 0 < e}) :
    0 < (decode (.inl (.inl e)) : ℂ).im :=
  (direction_im_pos_iff e).mpr e.property

/-- T16. The lower constructor decodes into the lower open semicircle. -/
theorem decode_lower_im_neg (e : {e : ℝ // e < 0}) :
    (decode (.inl (.inr e)) : ℂ).im < 0 :=
  (direction_im_neg_iff e).mpr e.property

/-- T17. The vanishing constructor retains exactly the circle point `1`. -/
@[simp] theorem decode_vanishing : decode (.inr .vanishing) = 1 := rfl

/-- T18. The antipode constructor retains exactly the circle point `-1`. -/
@[simp] theorem decode_antipode : decode (.inr .antipode) = -1 := rfl

/-- T19. Decoding and re-encoding preserves every constructor and parameter. -/
@[simp] theorem encode_decode (q : Code) : encode (decode q) = q := by
  rcases q with (e | e) | b
  · simp only [decode, encode, direction_ne_neg_one, ↓reduceIte, recover_parameter]
    exact finiteCode_of_pos e e.property
  · simp only [decode, encode, direction_ne_neg_one, ↓reduceIte, recover_parameter]
    exact finiteCode_of_neg e e.property
  · cases b <;> norm_num [decode, encode]

/-- T20. Encoding and decoding recovers every actual circle point. -/
@[simp] theorem decode_encode (z : Circle) : decode (encode z) = z := by
  classical
  apply Circle.ext
  by_cases hz : (z : ℂ) = -1
  · simp [encode, hz, decode]
  · simp only [encode, hz, ↓reduceIte, decode_finiteCode]
    exact direction_inverseChart z z.norm_coe hz

/-- T21. The typed decomposition is a genuine equivalence with the circle. -/
def equiv : Code ≃ Circle where
  toFun := decode
  invFun := encode
  left_inv := encode_decode
  right_inv := decode_encode

/-- T22. Decoding loses neither a branch, a boundary, nor a parameter. -/
theorem decode_injective : Function.Injective decode := equiv.injective

/-- T23. Every circle point has a typed code. -/
theorem decode_surjective : Function.Surjective decode := equiv.surjective

/-- T24. Exact sign reflection swaps open arcs and fixes both boundaries. -/
def reflect : Code → Code
  | .inl (.inl e) => .inl (.inr ⟨-e, neg_neg_of_pos e.property⟩)
  | .inl (.inr e) => .inl (.inl ⟨-e, neg_pos.mpr e.property⟩)
  | .inr b => .inr b

/-- T25. The exact reflection is an involution on the complete code. -/
theorem reflect_involutive : Function.Involutive reflect := by
  rintro ((e | e) | b) <;> simp [reflect]

/-- T26. Reflection decodes to complex conjugation, including boundaries. -/
theorem decode_reflect (q : Code) :
    (decode (reflect q) : ℂ) = conj (decode q : ℂ) := by
  rcases q with (e | e) | b
  · exact direction_neg_conj e
  · exact direction_neg_conj e
  · cases b <;> simp [reflect, decode]

end GRWTSK.ConvexAndDiscreteGeometry.TypedCircleDecomposition
